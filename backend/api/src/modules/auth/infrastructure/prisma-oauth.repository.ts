import { NEW_USER_CURRENCY_CODE } from '../../../core/money/currency';
import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import type {
  OAuthIdentity,
  OAuthLoginOptions,
  OAuthLoginResult,
  OAuthProvider,
  OAuthRepository,
} from '../domain/oauth';

@Injectable()
export class PrismaOAuthRepository implements OAuthRepository {
  constructor(private readonly prisma: PrismaService) {}

  async createChallenge(
    provider: OAuthProvider,
    tokenHash: string,
    expiresAt: Date,
  ): Promise<void> {
    await this.prisma.oAuthChallenge.create({
      data: { provider, tokenHash, expiresAt },
    });
  }

  async hasChallenge(
    provider: OAuthProvider,
    tokenHash: string,
  ): Promise<boolean> {
    return !!(await this.prisma.oAuthChallenge.findFirst({
      where: { provider, tokenHash, expiresAt: { gt: new Date() } },
    }));
  }

  async login(
    identity: OAuthIdentity,
    challengeHash: string,
    tokenHash: string,
    expiresAt: Date,
    options: OAuthLoginOptions = {},
  ): Promise<OAuthLoginResult> {
    const { device, terms, locale } = options;
    // Retry unique collisions from concurrent first sign-ins; never merge by email.
    for (let attempt = 0; attempt < 2; attempt++) {
      try {
        return await this.prisma.$transaction(async (tx) => {
          const consumed = await tx.oAuthChallenge.deleteMany({
            where: {
              tokenHash: challengeHash,
              provider: identity.provider,
              expiresAt: { gt: new Date() },
            },
          });
          if (consumed.count !== 1) return null;
          const key = {
            provider: identity.provider,
            subject: identity.subject,
          };
          const existing = await tx.oAuthIdentity.findUnique({
            where: { provider_subject: key },
          });
          let userId = existing?.userId;
          const created = !userId;
          if (!userId) {
            if (!identity.email) return null;
            if (
              await tx.user.findUnique({
                where: { email: identity.email },
                select: { id: true },
              })
            )
              return 'emailInUse' as const;
            // The challenge stays spent: the next try is a new provider sheet.
            if (!terms) return 'termsRequired' as const;
            const user = await tx.user.create({
              data: {
                email: identity.email,
                emailVerifiedAt: new Date(),
                termsAcceptedAt: terms.acceptedAt,
                termsVersion: terms.version,
                ...(locale ? { locale } : {}),
                defaultCurrencyCode: NEW_USER_CURRENCY_CODE,
                oauthIdentities: { create: key },
              },
            });
            userId = user.id;
            await tx.auditEvent.create({
              data: {
                actorType: 'user',
                actorId: userId,
                action: 'auth.oauth_register',
                targetType: 'user',
                targetId: userId,
                outcome: 'success',
              },
            });
          }
          // Same row lock as password reset and revoke: serialize session creation.
          const [row] = await tx.$queryRaw<{ lockedAt: Date | null }[]>`
            SELECT "lockedAt" FROM "User" WHERE "id" = ${userId}::uuid FOR UPDATE`;
          if (row?.lockedAt) return 'locked' as const;
          // One session per device, as with the password sign-in.
          if (device)
            await tx.authSession.deleteMany({
              where: { userId, deviceId: device.id },
            });
          const session = await tx.authSession.create({
            data: {
              userId,
              tokenHash,
              expiresAt,
              deviceId: device?.id,
              deviceName: device?.name,
              platform: device?.platform,
              osVersion: device?.osVersion,
            },
            select: {
              id: true,
              userId: true,
              createdAt: true,
              expiresAt: true,
              lastUsedAt: true,
            },
          });
          await tx.auditEvent.create({
            data: {
              actorType: 'user',
              actorId: userId,
              action: 'auth.oauth_login',
              targetType: 'session',
              targetId: session.id,
              outcome: 'success',
            },
          });
          return { session, created };
        });
      } catch (error) {
        if (
          attempt === 0 &&
          error instanceof Prisma.PrismaClientKnownRequestError &&
          error.code === 'P2002'
        )
          continue;
        throw error;
      }
    }
    return null;
  }

  async saveRefreshToken(
    identity: Pick<OAuthIdentity, 'provider' | 'subject'>,
    clientId: string,
    refreshTokenEncrypted: string,
  ): Promise<void> {
    await this.prisma.oAuthIdentity.updateMany({
      where: { provider: identity.provider, subject: identity.subject },
      data: { clientId, refreshTokenEncrypted },
    });
  }
}
