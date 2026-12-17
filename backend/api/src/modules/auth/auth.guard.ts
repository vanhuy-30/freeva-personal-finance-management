import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { ALLOW_WHEN_PAUSED } from './allow-when-paused';
import type { Session } from './domain/auth.repository';
import { AuthService, unauthorized } from './auth.service';

export type AuthRequest = Request & { session: Session };

/** BE-P6-005: core consent withdrawn. Data is kept, but nothing uses it until the person allows it again. */
export const consentWithdrawn = () =>
  new ForbiddenException({
    error: {
      code: 'CONSENT_WITHDRAWN',
      message: 'Data processing is paused for this account',
      details: [],
    },
  });

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly auth: AuthService,
    private readonly reflector: Reflector,
  ) {}
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthRequest>();
    const match = /^Bearer ([a-f0-9]{64})$/i.exec(
      request.headers.authorization ?? '',
    );
    if (!match) throw unauthorized();
    request.session = await this.auth.authenticate(match[1]);
    if (request.session.dataPaused) {
      const allowed = this.reflector.getAllAndOverride<boolean | undefined>(
        ALLOW_WHEN_PAUSED,
        [context.getHandler(), context.getClass()],
      );
      if (!allowed) throw consentWithdrawn();
    }
    return true;
  }
}
