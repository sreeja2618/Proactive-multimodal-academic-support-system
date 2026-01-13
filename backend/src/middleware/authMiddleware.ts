import { ClerkExpressRequireAuth } from '@clerk/clerk-sdk-node';
import { Request, Response, NextFunction } from 'express';

// Middleware to strictly require authentication
const clerkAuth = ClerkExpressRequireAuth();

export const requireAuth = (req: Request, res: Response, next: NextFunction) => {
    const authHeader = req.headers.authorization;

    // ALLOW MOCK TOKENS FOR EASY DEVELOPMENT
    if (authHeader?.startsWith('Bearer mock_token_')) {
        const mockSuffix = authHeader.replace('Bearer mock_token_', '');
        // Populate a fake auth object for controllers to use
        (req as any).auth = {
            userId: `user_mock_${mockSuffix}`,
            sessionId: `sess_mock_${mockSuffix}`
        };
        return next();
    }

    // Default to real Clerk check
    return clerkAuth(req, res, next);
};

// Optional: Helper to log or debug auth
export const debugAuth = (req: Request, res: Response, next: NextFunction) => {
    console.log("Auth Status:", (req as any).auth);
    next();
};
