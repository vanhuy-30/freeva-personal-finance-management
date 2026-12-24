import { NEW_USER_CURRENCY_CODE } from '../../../core/money/currency';
import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import { localizeDefaultCategories } from '../../categories/infrastructure/localize-default-categories';
import { bandFromColumns, type DeclaredIncomeBand } from '../domain/declared-income';
import {
  declaredIncomeView, type OnboardingAnswers, type Profile, type ProfileRepository, type ProfileUpdate,
} from '../domain/profile.repository';

const select = {
  displayName: true,
  locale: true,
  defaultCurrencyCode: true,
  timezone: true,
  fiscalMonthStartDay: true,
  version: true,
  onboardingGoals: true,
  declaredIncomeMinMinor: true,
  declaredIncomeMaxMinor: true,
  declaredIncomeCurrencyCode: true,
  displayCurrencyCode: true,
  autoSuggestEnabled: true,
  emailVerifiedAt: true,
  avatar: { select: { updatedAt: true } },
};

type Row = Omit<Profile, 'goals' | 'declaredIncome' | 'avatarUpdatedAt' | 'emailVerifiedAt'> & {
  emailVerifiedAt: Date | null;
  onboardingGoals: string[]; declaredIncomeMinMinor: bigint | null; declaredIncomeMaxMinor: bigint | null;
  declaredIncomeCurrencyCode: string | null;
  avatar: { updatedAt: Date } | null;
};

function toProfile(row: Row | null): Profile | null {
  if (!row) return null;
  const { onboardingGoals, declaredIncomeMinMinor, declaredIncomeMaxMinor, declaredIncomeCurrencyCode, avatar, emailVerifiedAt, ...rest } = row;
  return {
    ...rest,
    goals: onboardingGoals,
    avatarUpdatedAt: avatar?.updatedAt.toISOString() ?? null,
    emailVerifiedAt: emailVerifiedAt?.toISOString() ?? null,
    declaredIncome: declaredIncomeView(bandFromColumns(declaredIncomeMinMinor, declaredIncomeMaxMinor), declaredIncomeCurrencyCode),
  };
}

/**
 * SET items for a band and its currency (DB check: both set or both null). Null [currencyCode] means the default
 * currency the row has when the UPDATE writes it.
 */
function bandSet(band: DeclaredIncomeBand, currencyCode: string | null): Prisma.Sql[] {
  return [
    Prisma.sql`"declaredIncomeMinMinor" = ${band.minMinor}`,
    Prisma.sql`"declaredIncomeMaxMinor" = ${band.maxMinor}`,
    currencyCode
      ? Prisma.sql`"declaredIncomeCurrencyCode" = ${currencyCode}`
      : Prisma.sql`"declaredIncomeCurrencyCode" = "defaultCurrencyCode"`,
  ];
}

@Injectable()
export class PrismaProfileRepository implements ProfileRepository {
  constructor(private readonly prisma: PrismaService) {}

  async find(userId: string) {
    return toProfile(await this.prisma.user.findUnique({ where: { id: userId }, select }));
  }

  async currencies() {
    const rows = await this.prisma.currency.findMany({
      select: { code: true, minorDigits: true, symbol: true },
      orderBy: [{ sortOrder: 'asc' }, { code: 'asc' }],
    });
    return rows.map((row) => ({ ...row, isDefault: row.code === NEW_USER_CURRENCY_CODE }));
  }

  /**
   * BE-P6-003: a new currency becomes the default (and bumps the version, so a stale PUT /profile cannot put the old
   * one back); the same currency again changes nothing. A band is stored in the currency sent with it, else in the
   * stored default. One UPDATE, so it reads the row as it is when it writes (a currency change or a delete committing
   * meanwhile is seen, never overwritten or turned into an error).
   */
  async saveOnboarding(userId: string, answers: OnboardingAnswers): Promise<boolean> {
    const code = answers.currencyCode ?? null;
    const set: Prisma.Sql[] = [];
    if (code) {
      set.push(Prisma.sql`"version" = CASE WHEN "defaultCurrencyCode" = ${code} THEN "version" ELSE "version" + 1 END`);
      set.push(Prisma.sql`"defaultCurrencyCode" = ${code}`);
    }
    if (answers.goals) set.push(Prisma.sql`"onboardingGoals" = ${answers.goals}::text[]`);
    if (answers.declaredIncome) set.push(...bandSet(answers.declaredIncome, code));
    return (await this.updateRow(userId, set)) === 1;
  }

  /** The band is in the current default currency (Cá nhân shows that currency's bands). */
  async saveDeclaredIncome(userId: string, band: DeclaredIncomeBand | null): Promise<boolean> {
    return (await this.updateRow(userId, band ? bandSet(band, null) : [
      Prisma.sql`"declaredIncomeMinMinor" = NULL`,
      Prisma.sql`"declaredIncomeMaxMinor" = NULL`,
      Prisma.sql`"declaredIncomeCurrencyCode" = NULL`,
    ])) === 1;
  }

  /** Rows changed (0 when the account is gone). */
  private updateRow(userId: string, set: Prisma.Sql[]): Promise<number> {
    return this.prisma.$executeRaw`
      UPDATE "User" SET ${Prisma.join([...set, Prisma.sql`"updatedAt" = now()`], ', ')}
      WHERE "id" = ${userId}::uuid`;
  }

  async saveDisplayCurrency(userId: string, code: string | null): Promise<boolean> {
    const changed = await this.prisma.user.updateMany({ where: { id: userId }, data: { displayCurrencyCode: code } });
    return changed.count === 1;
  }

  async saveAutoSuggest(userId: string, enabled: boolean): Promise<boolean> {
    const changed = await this.prisma.user.updateMany({ where: { id: userId }, data: { autoSuggestEnabled: enabled } });
    return changed.count === 1;
  }

  async saveAvatar(userId: string, image: Buffer): Promise<boolean> {
    if (!(await this.prisma.user.findUnique({ where: { id: userId }, select: { id: true } }))) return false;
    const bytes = new Uint8Array(image);
    await this.prisma.userAvatar.upsert({
      where: { userId },
      create: { userId, image: bytes },
      update: { image: bytes },
    });
    return true;
  }

  async readAvatar(userId: string) {
    const row = await this.prisma.userAvatar.findUnique({ where: { userId } });
    return row ? { image: Buffer.from(row.image), updatedAt: row.updatedAt } : null;
  }

  async deleteAvatar(userId: string): Promise<void> {
    await this.prisma.userAvatar.deleteMany({ where: { userId } });
  }

  async update(userId: string, profile: ProfileUpdate): Promise<Profile | null> {
    const { version, ...fields } = profile;
    return this.prisma.$transaction(async (tx) => {
      const changed = await tx.user.updateMany({
        where: { id: userId, version },
        data: { ...fields, version: { increment: 1 } },
      });
      if (changed.count !== 1) return null;
      const owner = await tx.user.findUniqueOrThrow({
        where: { id: userId }, select: { locale: true, categoryIconsRefreshedAt: true },
      });
      // Before their one-time upgrades, defaults must keep the Vietnamese names; bootstrap translates them afterwards.
      if (owner.categoryIconsRefreshedAt) await localizeDefaultCategories(tx, userId, owner.locale);
      return toProfile(await tx.user.findUnique({ where: { id: userId }, select }));
    });
  }
}
