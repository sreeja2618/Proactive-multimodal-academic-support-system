import { GoogleGenerativeAI } from '@google/generative-ai';
import dotenv from 'dotenv';
import path from 'path';

// The .env is in the backend root. 
// src/services/aiService.ts -> ../../.env
const envPath = path.resolve(__dirname, '../../.env');
dotenv.config({ path: envPath });

const apiKey = process.env.GEMINI_API_KEY;
if (!apiKey) {
    console.warn(`⚠️  GEMINI_API_KEY missing. Looked in: ${envPath}`);
    console.warn(`Current CWD: ${process.cwd()}`);
} else {
    console.log(`✅ Gemini API Key found (ends in ...${apiKey.substring(apiKey.length - 4)})`);
}

const genAI = new GoogleGenerativeAI(apiKey || "");

export const generateText = async (prompt: string, context?: string) => {
    try {
        console.log("🤖 Generating text with gemini-2.5-flash...");
        const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });
        const fullPrompt = context ? `Context: ${context}\n\nQuestion: ${prompt}` : prompt;
        const result = await model.generateContent(fullPrompt);
        return result.response.text();
    } catch (error) {
        console.error("Gemini Text Error:", error);
        throw error;
    }
};

export const generateFromImage = async (prompt: string, imageBuffer: Buffer, mimeType: string) => {
    try {
        console.log("👁️ Generating vision response with gemini-2.5-flash...");
        const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });

        // Convert buffer to base64
        const imagePart = {
            inlineData: {
                data: imageBuffer.toString('base64'),
                mimeType
            }
        };

        const result = await model.generateContent([prompt, imagePart]);
        return result.response.text();
    } catch (error) {
        console.error("Gemini Vision Error:", error);
        throw error;
    }
};

export const getEmbedding = async (text: string) => {
    try {
        console.log("🧬 Generating embedding with text-embedding-004...");
        const model = genAI.getGenerativeModel({ model: "text-embedding-004" });
        const result = await model.embedContent(text);
        return result.embedding.values;
    } catch (error) {
        console.error("Gemini Embedding Error:", error);
        throw error;
    }
}
