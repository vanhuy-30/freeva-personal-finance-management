import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import { toAccountExport } from '../domain/account-export';
import { AccountPrivacyError } from '../domain/account-privacy';
import type { AccountRepository, PausedAccount } from '../domain/account.repository';
import type { StoredProviderToken } from '../../auth/domain/oauth';

const order = [{ createdAt: 'asc' as const }, { id: 'asc' as const }];
const options = { timeout: 15_000 };
const audit = (userId: string, action: 'user.data_export' | 'user.account_delete') => ({
  actorType: 'user' as const,
  actorId: userId,
  action,
  targetType: 'user',
  targetId: userId,
  outcome: 'success' as const,
});

async function lockUser(tx: Prisma.TransactionClient, userId: string): Promise<boolean> {
  const rows = await tx.$queryRaw<Array<{ id: string }>>`
    SELECT id FROM "User" WHERE id = ${userId}::uuid FOR UPDATE
  `;
  return rows.length > 0;
}

function rateText(rate: { toFixed(digits: number): string }): string {
  return rate.toFixed(8);
}

@Injectable()
export class PrismaAccountRepository implements AccountRepository {
  constructor(private readonly prisma: PrismaService) {}

  exportForUser(userId: string) {
    return this.prisma.$transaction(tx => this.readExport(tx, userId), options);
  }

  deleteAccount(userId: string) {
    return this.prisma.$transaction(tx => this.removeAccount(tx, userId), options);
  }

  async findPausedToWarn(pausedBefore: Date, limit: number): Promise<PausedAccount[]> {
    const rows = await this.prisma.user.findMany({
      where: { consentPausedAt: { lt: pausedBefore }, pausedWarnedAt: null },
      orderBy: { consentPausedAt: 'asc' },
      select: { id: true, email: true, locale: true, consentPausedAt: true },
      take: limit,
    });
    return rows.map(row => ({ id: row.id, email: row.email, locale: row.locale, pausedAt: row.consentPausedAt! }));
  }

  async markPausedWarned(userId: string, at: Date): Promise<void> {
    // Only while still paused: someone who allowed again in the meantime keeps no stale notice.
    await this.prisma.user.updateMany({ where: { id: userId, consentPausedAt: { not: null } }, data: { pausedWarnedAt: at } });
  }

  async findPausedToPurge(pausedBefore: Date, warnedBefore: Date, limit: number): Promise<string[]> {
    const rows = await this.prisma.user.findMany({
      where: { consentPausedAt: { lt: pausedBefore }, pausedWarnedAt: { lt: warnedBefore } },
      orderBy: { consentPausedAt: 'asc' },
      select: { id: true },
      take: limit,
    });
    return rows.map(row => row.id);
  }

  async findDeletionEmail(tokenHash: string): Promise<string | null> {
    const token = await this.prisma.authToken.findFirst({
      where: { tokenHash, purpose: 'delete_account', expiresAt: { gt: new Date() } },
      select: { user: { select: { email: true } } },
    });
    return token?.user.email ?? null;
  }

  deleteAccountByToken(tokenHash: string) {
    return this.prisma.$transaction(async tx => {
      const token = await tx.authToken.findUnique({ where: { tokenHash } });
      if (!token || token.purpose !== 'delete_account') return null;
      if (!(await lockUser(tx, token.userId))) return null;
      // Re-checked under the user lock so two taps cannot both pass.
      const spent = await tx.authToken.deleteMany({
        where: { id: token.id, tokenHash, purpose: 'delete_account', expiresAt: { gt: new Date() } },
      });
      if (spent.count !== 1) return null;
      return this.removeAccount(tx, token.userId);
    }, options);
  }

  private async readExport(tx: Prisma.TransactionClient, userId: string) {
    if (!(await lockUser(tx, userId))) return null;
    const schema = await tx.schemaMeta.findUnique({ where: { id: 1 } });
    if (!schema) throw new AccountPrivacyError('ACCOUNT_UNAVAILABLE');
    const user = await tx.user.findUnique({
      where: { id: userId },
      select: {
        id: true, email: true, displayName: true, locale: true, timezone: true, defaultCurrencyCode: true,
        fiscalMonthStartDay: true, onboardingGoals: true,
        declaredIncomeMinMinor: true, declaredIncomeMaxMinor: true, declaredIncomeCurrencyCode: true, displayCurrencyCode: true, emailVerifiedAt: true, categoriesInitializedAt: true, categoriesSupplementedAt: true, autoSuggestEnabled: true,
        createdAt: true, updatedAt: true, oauthIdentities: { select: { provider: true } },
      },
    });
    if (!user) return null;
    const financialAccounts = await tx.financialAccount.findMany({ where: { userId }, orderBy: order });
    const categoryGroups = await tx.categoryGroup.findMany({ where: { userId }, orderBy: order });
    const categories = await tx.category.findMany({ where: { userId }, orderBy: order });
    const tags = await tx.tag.findMany({ where: { userId }, orderBy: order });
    const fxQuotes = await tx.fxQuote.findMany({ where: { userId }, orderBy: order });
    const fxRates = await tx.userFxRate.findMany({ where: { userId }, orderBy: [{ fromCode: 'asc' }, { toCode: 'asc' }] });
    const recurringRules = await tx.recurringRule.findMany({ where: { userId }, orderBy: order });
    const budget = await tx.budget.findUnique({
      where: { userId },
      include: { categories: { orderBy: [{ categoryId: 'asc' as const }] } },
    });
    const budgetMonths = await tx.budgetMonth.findMany({
      where: { userId },
      orderBy: [{ periodFrom: 'asc' }, { id: 'asc' }],
      include: { categories: { orderBy: [{ categoryId: 'asc' as const }] } },
    });
    const goals = await tx.goal.findMany({ where: { userId }, orderBy: order });
    const goalEntries = await tx.goalEntry.findMany({ where: { userId }, orderBy: order });
    const loans = await tx.loan.findMany({ where: { userId }, orderBy: order });
    const loanPayments = await tx.loanPayment.findMany({ where: { userId }, orderBy: order });
    const personalDebts = await tx.personalDebt.findMany({ where: { userId }, orderBy: order });
    const personalDebtPayments = await tx.personalDebtPayment.findMany({ where: { userId }, orderBy: order });
    const investments = await tx.investment.findMany({ where: { userId }, orderBy: order });
    const investmentTrades = await tx.investmentTrade.findMany({ where: { userId }, orderBy: order });
    const investmentPrices = await tx.investmentPrice.findMany({ where: { userId }, orderBy: order });
    const cardInstallmentPlans = await tx.cardInstallmentPlan.findMany({ where: { userId }, orderBy: order });
    const importBatches = await tx.importBatch.findMany({ where: { userId }, orderBy: order });
    const categorySuggestionMappings = await tx.categorySuggestionMapping.findMany({
      where: { userId }, orderBy: order, select: { id: true, merchant: true, categoryId: true, createdAt: true, updatedAt: true },
    });
    const consentRows = await tx.userConsent.findMany({
      where: { userId }, orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
      select: { purpose: true, granted: true, version: true, source: true, createdAt: true },
    });
    const notificationPreferences = await tx.notificationPreference.findUnique({ where: { userId } });
    const notifications = await tx.inAppNotification.findMany({
      where: { userId },
      orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
    });
    const transactions = await tx.transaction.findMany({
      where: { userId }, orderBy: order, include: { tags: { select: { tagId: true } } },
    });
    const exportedAt = new Date();
    await tx.auditEvent.create({ data: audit(userId, 'user.data_export') });
    const { oauthIdentities, ...profile } = user;
    return toAccountExport({
      schemaVersion: schema.version,
      exportedAt,
      user: profile,
      oauthProviders: oauthIdentities.map(row => row.provider),
      financialAccounts,
      categoryGroups,
      categories,
      tags,
      fxQuotes: fxQuotes.map(row => ({ ...row, rate: rateText(row.rate) })),
      fxRates: fxRates.map(row => ({ ...row, rate: rateText(row.rate) })),
      recurringRules: recurringRules.map(row => ({
        ...row,
        currencyCode: row.currencyCode,
        counterCurrencyCode: row.counterCurrencyCode,
        fxRate: row.fxRate ? rateText(row.fxRate) : null,
      })),
      budget: budget === null ? null : {
        id: budget.id,
        currencyCode: budget.currencyCode,
        limitMinor: budget.limitMinor,
        alertThresholds: budget.alertThresholds,
        version: budget.version,
        createdAt: budget.createdAt,
        updatedAt: budget.updatedAt,
        categories: budget.categories.map(line => ({
          categoryId: line.categoryId,
          limitMinor: line.limitMinor,
        })),
      },
      goals,
      goalEntries,
      loans,
      loanPayments,
      personalDebts,
      personalDebtPayments,
      investments,
      investmentTrades,
      investmentPrices,
      cardInstallmentPlans,
      importBatches,
      categorySuggestionMappings,
      consents: consentRows,
      budgetMonths: budgetMonths.map(row => ({
        id: row.id,
        currencyCode: row.currencyCode,
        limitMinor: row.limitMinor,
        alertThresholds: row.alertThresholds,
        version: row.version,
        periodFrom: row.periodFrom,
        periodTo: row.periodTo,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        categories: row.categories.map(line => ({
          categoryId: line.categoryId,
          limitMinor: line.limitMinor,
        })),
      })),
      notificationPreferences: notificationPreferences === null ? null : {
        budgetEnabled: notificationPreferences.budgetEnabled,
        goalEnabled: notificationPreferences.goalEnabled,
        debtEnabled: notificationPreferences.debtEnabled,
        cardEnabled: notificationPreferences.cardEnabled,
        recurringEnabled: notificationPreferences.recurringEnabled,
        monthReviewEnabled: notificationPreferences.monthReviewEnabled,
        insightEnabled: notificationPreferences.insightEnabled,
        dailyLogEnabled: notificationPreferences.dailyLogEnabled,
        dailyLogTime: notificationPreferences.dailyLogTime,
        quietHoursEnabled: notificationPreferences.quietHoursEnabled,
        quietStart: notificationPreferences.quietStart,
        quietEnd: notificationPreferences.quietEnd,
        version: notificationPreferences.version,
        createdAt: notificationPreferences.createdAt,
        updatedAt: notificationPreferences.updatedAt,
      },
      notifications: notifications.map(row => ({
        id: row.id,
        kind: row.kind,
        dedupeKey: row.dedupeKey,
        titleKey: row.titleKey,
        bodyKey: row.bodyKey,
        params: (row.params !== null && typeof row.params === 'object' && !Array.isArray(row.params)
          ? Object.fromEntries(
              Object.entries(row.params).filter(([, value]) => typeof value === 'string' || typeof value === 'number'),
            )
          : {}) as Record<string, string | number>,
        createdAt: row.createdAt,
        readAt: row.readAt,
      })),
      transactions: transactions.map(row => ({ ...row, tagIds: row.tags.map(tag => tag.tagId) })),
    });
  }

  private async removeAccount(
    tx: Prisma.TransactionClient,
    userId: string,
  ): Promise<StoredProviderToken[] | null> {
    if (!(await lockUser(tx, userId))) return null;
    // Read before the cascade removes them; revoked after commit (BE-P6-004).
    const identities = await tx.oAuthIdentity.findMany({
      where: { userId, refreshTokenEncrypted: { not: null }, clientId: { not: null } },
      select: { provider: true, clientId: true, refreshTokenEncrypted: true },
    });
    await tx.pushToken.deleteMany({ where: { userId } });
    await tx.inAppNotification.deleteMany({ where: { userId } });
    await tx.notificationPreference.deleteMany({ where: { userId } });
    await tx.cardInstallmentPlan.deleteMany({ where: { userId } });
    await tx.importBatch.deleteMany({ where: { userId } });
    await tx.categorySuggestionMapping.deleteMany({ where: { userId } });
    await tx.investmentPrice.deleteMany({ where: { userId } });
    await tx.investmentTrade.deleteMany({ where: { userId } });
    await tx.investment.deleteMany({ where: { userId } });
    await tx.personalDebtPayment.deleteMany({ where: { userId } });
    await tx.personalDebt.deleteMany({ where: { userId } });
    await tx.loanPayment.deleteMany({ where: { userId } });
    await tx.loan.deleteMany({ where: { userId } });
    await tx.goalEntry.deleteMany({ where: { userId } });
    await tx.goal.deleteMany({ where: { userId } });
    await tx.recurringOccurrence.deleteMany({ where: { rule: { userId } } });
    await tx.recurringRule.deleteMany({ where: { userId } });
    await tx.budgetMonth.deleteMany({ where: { userId } });
    await tx.budget.deleteMany({ where: { userId } });
    await tx.transactionTag.deleteMany({ where: { transaction: { userId } } });
    await tx.transaction.deleteMany({ where: { userId } });
    await tx.category.updateMany({ where: { userId }, data: { parentId: null, groupId: null } });
    await tx.category.deleteMany({ where: { userId } });
    await tx.categoryGroup.deleteMany({ where: { userId } });
    await tx.tag.deleteMany({ where: { userId } });
    await tx.financialAccount.deleteMany({ where: { userId } });
    await tx.fxQuote.deleteMany({ where: { userId } });
    await tx.userFxRate.deleteMany({ where: { userId } });
    // BE-P5-E08: drop the user from flag allow-lists; bump version so a stale admin save conflicts.
    await tx.$executeRaw`UPDATE "FeatureFlag" SET "userIds" = array_remove("userIds", ${userId}::uuid), "version" = "version" + 1, "updatedAt" = CURRENT_TIMESTAMP WHERE ${userId}::uuid = ANY("userIds")`;
    await tx.auditEvent.create({ data: audit(userId, 'user.account_delete') });
    await tx.user.delete({ where: { id: userId } });
    return identities.flatMap(({ provider, clientId, refreshTokenEncrypted }) =>
      clientId && refreshTokenEncrypted ? [{ provider, clientId, refreshTokenEncrypted }] : [],
    );
  }
}
