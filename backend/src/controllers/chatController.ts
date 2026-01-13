import { Request, Response } from 'express';
import { generateText, generateFromImage } from '../services/aiService';
import { supabase } from '../services/supabaseClient';

import { getEmbedding } from '../services/aiService';

import { WithAuthProp } from '@clerk/clerk-sdk-node';

export const handleTextChat = async (req: Request, res: Response): Promise<void> => {
    try {
        const userId = (req as WithAuthProp<Request>).auth.userId;
        let { message, conversationId } = req.body;

        // 1. Ensure Conversation Exists
        if (!conversationId || conversationId === 'default') {
            const { data: conv, error: convErr } = await supabase
                .from('conversations')
                .insert([{ user_id: userId, title: message.substring(0, 40) + '...' }])
                .select()
                .single();
            if (convErr) throw convErr;
            conversationId = conv.id;
        }

        // 2. Save User Message
        await supabase.from('messages').insert([{
            conversation_id: conversationId,
            sender_type: 'user',
            content: message,
            role: 'user'
        }]);

        // 3. Fetch User Context (Parallel)
        const [timetableRes, remindersRes, eventsRes, historyRes] = await Promise.all([
            supabase.from('timetables').select('*').eq('user_id', userId),
            supabase.from('reminders').select('*').eq('user_id', userId).eq('is_completed', false),
            supabase.from('events_notices').select('*').order('created_at', { ascending: false }).limit(5),
            supabase.from('messages')
                .select('role, content')
                .eq('conversation_id', conversationId)
                .order('created_at', { ascending: false })
                .limit(10)
        ]);

        const timetables = timetableRes.data || [];
        const reminders = remindersRes.data || [];
        const events = eventsRes.data || [];
        const history = (historyRes.data || []).reverse();

        // 4. Fetch Knowledge Base Context
        const embedding = await getEmbedding(message);
        const { data: kbData } = await supabase.rpc('match_kb_articles', {
            query_embedding: embedding,
            match_threshold: 0.5,
            match_count: 3
        });

        // 5. Construct System Prompt
        const systemContext = `
You are the Campus Assistant AI. You have access to the user's personal schedule and campus data.
Answer the user's question based on the following context and conversation history.

--- CONVERSATION HISTORY (Last 10 messages) ---
${history.map(m => `${m.role.toUpperCase()}: ${m.content}`).join('\n')}

--- USER CONTEXT ---
TIMETABLE:
${timetables.length ? timetables.map((t: any) => `- ${t.day_of_week}: ${t.course_name} at ${t.start_time}`).join('\n') : "No classes scheduled."}

PENDING REMINDERS:
${reminders.length ? reminders.map((r: any) => `- ${r.title} (Due: ${r.due_at})`).join('\n') : "No pending reminders."}

--- CAMPUS CONTEXT ---
RECENT NOTICES:
${events.length ? events.map((e: any) => `- ${e.title}: ${e.description}`).join('\n') : "No recent notices."}

KNOWLEDGE BASE:
${kbData && kbData.length > 0 ? kbData.map((d: any) => `- ${d.title}: ${d.content}`).join('\n') : "No specific KB articles found."}
--------------------
`;

        const responseText = await generateText(message, systemContext);

        // 6. Save Assistant Response
        await supabase.from('messages').insert([{
            conversation_id: conversationId,
            sender_type: 'assistant',
            content: responseText,
            role: 'model'
        }]);

        // 7. Update Conversation updated_at
        await supabase.from('conversations').update({ updated_at: new Date().toISOString() }).eq('id', conversationId);

        res.json({
            response: responseText,
            conversationId: conversationId
        });
    } catch (error: any) {
        console.error(error);
        res.status(500).json({ error: error.message || 'Failed to generate response' });
    }
};

export const handleImageChat = async (req: Request, res: Response): Promise<void> => {
    try {
        const userId = (req as WithAuthProp<Request>).auth.userId;
        const { prompt, conversationId: reqConvId } = req.body;
        let conversationId = reqConvId;

        if (!req.files || Object.keys(req.files).length === 0) {
            res.status(400).json({ error: 'No files were uploaded.' });
            return;
        }

        // 1. Ensure Conversation
        if (!conversationId || conversationId === 'default') {
            const { data: conv, error: convErr } = await supabase
                .from('conversations')
                .insert([{ user_id: userId, title: 'Image Analysis: ' + (prompt?.substring(0, 20) || 'Untitled') }])
                .select()
                .single();
            if (convErr) throw convErr;
            conversationId = conv.id;
        }

        const imageFile = req.files.image as any;
        const imageBuffer = imageFile.data;
        const mimeType = imageFile.mimetype;

        // 2. Save User Message (Placeholder if image handling is separate, but usually we save the prompt)
        await supabase.from('messages').insert([{
            conversation_id: conversationId,
            sender_type: 'user',
            content: prompt || 'Image Analysis',
            role: 'user'
        }]);

        const responseText = await generateFromImage(prompt || 'Describe this image', imageBuffer, mimeType);

        // 3. Save Assistant Response
        await supabase.from('messages').insert([{
            conversation_id: conversationId,
            sender_type: 'assistant',
            content: responseText,
            role: 'model'
        }]);

        res.json({
            response: responseText,
            conversationId: conversationId
        });
    } catch (error: any) {
        console.error(error);
        res.status(500).json({ error: error.message || 'Failed to process image' });
    }
};

export const getChatHistory = async (req: Request, res: Response): Promise<void> => {
    try {
        const { conversationId } = req.params;
        const { data, error } = await supabase
            .from('messages')
            .select('*')
            .eq('conversation_id', conversationId)
            .order('created_at', { ascending: true });

        if (error) throw error;
        res.json(data);
    } catch (error: any) {
        res.status(500).json({ error: error.message });
    }
};

export const getConversations = async (req: Request, res: Response): Promise<void> => {
    try {
        const userId = (req as WithAuthProp<Request>).auth.userId;
        const { data, error } = await supabase
            .from('conversations')
            .select('*')
            .eq('user_id', userId)
            .order('updated_at', { ascending: false });

        if (error) throw error;
        res.json(data);
    } catch (error: any) {
        res.status(500).json({ error: error.message });
    }
};
