import { createHash } from 'node:crypto';
import { ExecutionContext, UnauthorizedException } from '@nestjs/common';
import type { Request } from 'express';
import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { StaffAuthGuard } from './staff-auth.guard';
import type { StaffRequest } from './staff-principal';

const token = 'a'.repeat(64);
const staffId = '11111111-1111-4111-8111-111111111111';
const sessionId = '22222222-2222-4222-8222-222222222222';
const live = { id: sessionId, staffId, expiresAt: new Date(Date.now() + 3_600_000) };

describe('StaffAuthGuard', () => {
  it('attaches the signed-in account and looks up only the token hash', async () => {
    const { guard, findUnique } = guardWith(live);
    const request = requestWith(`Bearer ${token}`);

    await expect(guard.canActivate(contextFor(request))).resolves.toBe(true);
    expect((request as StaffRequest).staff).toEqual({ id: staffId, sessionId });
    expect(findUnique).toHaveBeenCalledWith(
      expect.objectContaining({ where: { tokenHash: createHash('sha256').update(token).digest('hex') } }),
    );
  });

  it.each([
    ['no header', undefined, live],
    ['not a session token', 'Bearer not-a-token', live],
    ['unknown or signed-out session', `Bearer ${token}`, null],
    ['expired session', `Bearer ${token}`, { ...live, expiresAt: new Date(Date.now() - 1) }],
  ])('rejects %s with 401', async (_name, header, session) => {
    await expect(guardWith(session).guard.canActivate(contextFor(requestWith(header))))
      .rejects.toBeInstanceOf(UnauthorizedException);
  });
});

function guardWith(session: typeof live | null) {
  const findUnique = jest.fn().mockResolvedValue(session);
  const prisma = { staffSession: { findUnique } } as unknown as PrismaService;
  return { guard: new StaffAuthGuard(prisma), findUnique };
}

function requestWith(authorization: string | undefined): Request {
  return { headers: authorization ? { authorization } : {} } as Request;
}

function contextFor(request: Request): ExecutionContext {
  return { switchToHttp: () => ({ getRequest: () => request }) } as unknown as ExecutionContext;
}
