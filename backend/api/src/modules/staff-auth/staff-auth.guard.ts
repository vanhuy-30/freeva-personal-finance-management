import { createHash } from 'node:crypto';
import { CanActivate, ExecutionContext, Injectable, UnauthorizedException } from '@nestjs/common';
import type { Request } from 'express';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { StaffPrincipal, StaffRequest } from './staff-principal';

export const staffAuthInvalid = () =>
  new UnauthorizedException({
    error: { code: 'STAFF_AUTH_INVALID', message: 'Staff authentication failed' },
  });

/**
 * BE-P7-E03: every admin endpoint. The Bearer token is a session from POST /admin/sessions
 * (email + password); only its SHA-256 is looked up. Unknown, expired or signed-out → 401.
 * The audit log gets the account's id as the actor.
 */
@Injectable()
export class StaffAuthGuard implements CanActivate {
  constructor(private readonly prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<Request>();
    (request as StaffRequest).staff = await this.authenticate(request);
    return true;
  }

  private async authenticate(request: Request): Promise<StaffPrincipal> {
    const match = /^Bearer ([a-f0-9]{64})$/.exec(request.headers.authorization ?? '');
    if (!match) throw staffAuthInvalid();

    const session = await this.prisma.staffSession.findUnique({
      where: { tokenHash: createHash('sha256').update(match[1]).digest('hex') },
      select: { id: true, staffId: true, expiresAt: true },
    });
    if (!session || session.expiresAt.getTime() <= Date.now()) throw staffAuthInvalid();
    return { id: session.staffId, sessionId: session.id };
  }
}
