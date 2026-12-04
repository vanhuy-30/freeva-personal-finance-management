import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { AuthCrypto } from '../auth/infrastructure/auth-crypto';
import { staffAuthInvalid } from './staff-auth.guard';

/** One working shift. Not extended by use: after 8 hours, sign in again. */
export const STAFF_SESSION_SECONDS = 8 * 60 * 60;

/**
 * BE-P7-E03: sign in to and out of web admin. Every attempt and every sign-out is written to the
 * audit log; a session and its audit row are written together, so a sign-in that cannot be
 * audited does not happen. Passwords and tokens are never stored or logged: only the argon2id
 * hash and the token's SHA-256.
 */
@Injectable()
export class StaffSessionService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly crypto: AuthCrypto,
  ) {}

  async signIn(email: string, password: string) {
    const account = await this.prisma.staffAccount.findUnique({ where: { email } });
    // Unknown email still runs argon2 (dummy hash), so timing does not tell whether it exists.
    const valid = await this.crypto.verifyPassword(account?.passwordHash ?? null, password);
    if (!account || !valid) {
      await this.audit(null, 'staff.sign_in', 'failure');
      throw staffAuthInvalid();
    }

    const token = this.crypto.token();
    const expiresAt = new Date(Date.now() + STAFF_SESSION_SECONDS * 1000);
    await this.prisma.$transaction([
      this.prisma.staffSession.create({
        data: { staffId: account.id, tokenHash: this.crypto.digest(token), expiresAt },
      }),
      this.audit(account.id, 'staff.sign_in', 'success'),
    ]);
    return { token, expiresAt: expiresAt.toISOString(), email: account.email };
  }

  async current(sessionId: string) {
    const session = await this.prisma.staffSession.findUnique({
      where: { id: sessionId },
      select: { expiresAt: true, staff: { select: { email: true } } },
    });
    if (!session) throw staffAuthInvalid();
    return { expiresAt: session.expiresAt.toISOString(), email: session.staff.email };
  }

  async signOut(staffId: string, sessionId: string): Promise<void> {
    await this.prisma.$transaction([
      this.prisma.staffSession.deleteMany({ where: { id: sessionId } }),
      this.audit(staffId, 'staff.sign_out', 'success'),
    ]);
  }

  /** A failed attempt has no proven actor, so it is recorded as `system` (the audit table requires it). */
  private audit(staffId: string | null, action: string, outcome: 'success' | 'failure') {
    return this.prisma.auditEvent.create({
      data: {
        actorType: staffId ? 'staff' : 'system',
        actorId: staffId,
        action,
        targetType: 'staff',
        targetId: staffId,
        outcome,
      },
    });
  }
}
