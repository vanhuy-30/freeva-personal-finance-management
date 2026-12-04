import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import type { UserAccountSummary } from '../domain/user-account-summary';
import type { UserLookupRepository } from '../domain/user-lookup.repository';

const userAccountSummarySelect = {
  id: true,
  email: true,
  locale: true,
  timezone: true,
  defaultCurrencyCode: true,
  fiscalMonthStartDay: true,
  createdAt: true,
  emailVerifiedAt: true,
  lockedAt: true,
} as const;

@Injectable()
export class PrismaUserLookupRepository implements UserLookupRepository {
  constructor(private readonly prisma: PrismaService) {}

  findById(userId: string): Promise<UserAccountSummary | null> {
    return this.prisma.user.findUnique({
      where: { id: userId },
      select: userAccountSummarySelect,
    });
  }

  findByEmail(email: string): Promise<UserAccountSummary | null> {
    return this.prisma.user.findUnique({
      where: { email },
      select: userAccountSummarySelect,
    });
  }

  async signOutEverywhere(
    staffActorId: string,
    userId: string,
  ): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      if (!(await lockUserRow(tx, userId))) return false;
      await tx.authSession.deleteMany({ where: { userId } });
      await record(tx, staffActorId, 'staff.user_sign_out_all', userId);
      return true;
    });
  }

  async setLocked(
    staffActorId: string,
    userId: string,
    locked: boolean,
  ): Promise<UserAccountSummary | null> {
    return this.prisma.$transaction(async (tx) => {
      if (!(await lockUserRow(tx, userId))) return null;
      if (locked) {
        // Same row lock as sign-in: no session can be created between these two writes.
        await tx.user.updateMany({
          where: { id: userId, lockedAt: null },
          data: { lockedAt: new Date() },
        });
        await tx.authSession.deleteMany({ where: { userId } });
      } else {
        await tx.user.update({ where: { id: userId }, data: { lockedAt: null } });
      }
      await record(
        tx,
        staffActorId,
        locked ? 'staff.user_lock' : 'staff.user_unlock',
        userId,
      );
      return tx.user.findUniqueOrThrow({
        where: { id: userId },
        select: userAccountSummarySelect,
      });
    });
  }
}

/** Row lock shared with sign-in, password reset and revoke. False when the user is gone. */
async function lockUserRow(
  tx: Prisma.TransactionClient,
  userId: string,
): Promise<boolean> {
  const rows = await tx.$queryRaw<{ id: string }[]>`
    SELECT "id" FROM "User" WHERE "id" = ${userId}::uuid FOR UPDATE`;
  return rows.length > 0;
}

function record(
  tx: Prisma.TransactionClient,
  staffActorId: string,
  action: string,
  userId: string,
) {
  return tx.auditEvent.create({
    data: {
      actorType: 'staff',
      actorId: staffActorId,
      action,
      targetType: 'user',
      targetId: userId,
      outcome: 'success',
    },
  });
}
