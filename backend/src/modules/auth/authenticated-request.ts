import type { Request } from 'express';

/** Use after RequireUserGuard has verified and attached the identity. */
export type AuthenticatedRequest = Request & { user: { id: string } };
