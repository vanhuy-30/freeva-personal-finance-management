import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import {
  CONSENT_PURPOSES, CONSENT_VERSION, consentStatus,
  type ConsentPurpose, type ConsentRecord, type ConsentRepository, type ConsentSource, type OptionalPurpose,
} from '../domain/consent';

type Tx = Prisma.TransactionClient;
const lock = async (tx: Tx, userId: string): Promise<boolean> =>
  (await tx.$queryRaw<Array<{ id: string }>>`SELECT "id" FROM "User" WHERE "id" = ${userId}::uuid FOR UPDATE`).length === 1;

async function latestOf(tx: Tx, userId: string): Promise<Partial<Record<ConsentPurpose, ConsentRecord>>> {
  const out: Partial<Record<ConsentPurpose, ConsentRecord>> = {};
  for (const purpose of CONSENT_PURPOSES) {
    const row = await tx.userConsent.findFirst({
      where: { userId, purpose },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    });
    if (row) out[purpose] = row;
  }
  return out;
}

@Injectable()
export class PrismaConsentRepository implements ConsentRepository {
  constructor(private readonly prisma: PrismaService) {}

  async latest(userId: string) {
    const user = await this.prisma.user.findUnique({ where: { id: userId }, select: { id: true } });
    return user ? latestOf(this.prisma, userId) : null;
  }

  async grant(userId: string, input: { autoSuggest: boolean; diagnostics: boolean }): Promise<void> {
    await this.prisma.$transaction(async tx => {
      if (!(await lock(tx, userId))) return;
      const current = await latestOf(tx, userId);
      const source: ConsentSource = current.core ? 'reconsent' : 'first';
      const base = { userId, version: CONSENT_VERSION, source };
      await tx.userConsent.createMany({
        data: [
          { ...base, purpose: 'core', granted: true },
          { ...base, purpose: 'auto_suggest', granted: input.autoSuggest },
          { ...base, purpose: 'diagnostics', granted: input.diagnostics },
        ],
      });
      await tx.user.update({
        where: { id: userId },
        data: { consentPausedAt: null, pausedWarnedAt: null, autoSuggestEnabled: input.autoSuggest },
      });
    });
  }

  async setOptional(userId: string, purpose: OptionalPurpose, granted: boolean) {
    return this.prisma.$transaction(async tx => {
      if (!(await lock(tx, userId))) return 'required' as const;
      const current = await latestOf(tx, userId);
      const status = consentStatus(current.core);
      if (status !== 'active') return status;
      if ((current[purpose]?.granted ?? false) !== granted) {
        await tx.userConsent.create({
          data: { userId, purpose, granted, version: CONSENT_VERSION, source: 'settings' },
        });
      }
      if (purpose === 'auto_suggest') {
        await tx.user.update({ where: { id: userId }, data: { autoSuggestEnabled: granted } });
      }
      return 'ok' as const;
    });
  }

  async withdraw(userId: string): Promise<void> {
    await this.prisma.$transaction(async tx => {
      if (!(await lock(tx, userId))) return;
      const current = await latestOf(tx, userId);
      if (current.core?.granted === false) return;
      const base = { userId, version: CONSENT_VERSION, source: 'settings' as const, granted: false };
      const rows: Prisma.UserConsentCreateManyInput[] = [{ ...base, purpose: 'core' }];
      for (const purpose of ['auto_suggest', 'diagnostics'] as const) {
        if (current[purpose]?.granted) rows.push({ ...base, purpose });
      }
      await tx.userConsent.createMany({ data: rows });
      await tx.user.update({ where: { id: userId }, data: { consentPausedAt: new Date(), autoSuggestEnabled: false } });
      await tx.pushToken.deleteMany({ where: { userId } });
    });
  }
}
