import { AppConfigReader } from '../../app-config/app-config.reader';
import { loadCardStatements } from '../../financial-accounts/infrastructure/card-statements';
import { periodSpendRows } from '../../budgets/infrastructure/period-spend-rows';
import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import { crossedThresholds, totalSpent, type BudgetRecord } from '../../budgets/domain/budget';
import { resolvePeriod, todayInTimeZone } from '../../reports/domain/report';
import {
  dayBefore,
  daysBetween,
  DEBT_REMIND_DAYS,
  defaultPreference,
  NotificationError,
  type NotificationKind,
  type NotificationPreferenceRecord,
  type NotificationRecord,
} from '../domain/notification';
import type {
  CreateNotificationInput,
  EvaluateUserContext,
  NotificationRepository,
  PreferencePatch,
} from '../domain/notification.repository';

function asParams(value: Prisma.JsonValue): Record<string, string | number> {
  if (value === null || typeof value !== 'object' || Array.isArray(value)) return {};
  const out: Record<string, string | number> = {};
  for (const [key, entry] of Object.entries(value)) {
    if (typeof entry === 'string' || typeof entry === 'number') out[key] = entry;
  }
  return out;
}

function mapPrefs(row: {
  budgetEnabled: boolean;
  goalEnabled: boolean;
  debtEnabled: boolean;
  cardEnabled: boolean;
  recurringEnabled: boolean;
  monthReviewEnabled: boolean;
  insightEnabled: boolean;
  dailyLogEnabled: boolean;
  dailyLogTime: string;
  quietHoursEnabled: boolean;
  quietStart: string;
  quietEnd: string;
  version: number;
  createdAt: Date;
  updatedAt: Date;
}): NotificationPreferenceRecord {
  return {
    budgetEnabled: row.budgetEnabled,
    goalEnabled: row.goalEnabled,
    debtEnabled: row.debtEnabled,
    cardEnabled: row.cardEnabled,
    recurringEnabled: row.recurringEnabled,
    monthReviewEnabled: row.monthReviewEnabled,
    insightEnabled: row.insightEnabled,
    dailyLogEnabled: row.dailyLogEnabled,
    dailyLogTime: row.dailyLogTime,
    quietHoursEnabled: row.quietHoursEnabled,
    quietStart: row.quietStart,
    quietEnd: row.quietEnd,
    version: row.version,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  };
}

function mapNotification(row: {
  id: string;
  kind: NotificationKind;
  dedupeKey: string;
  titleKey: string;
  bodyKey: string;
  params: Prisma.JsonValue;
  createdAt: Date;
  readAt: Date | null;
}): NotificationRecord {
  return {
    id: row.id,
    kind: row.kind,
    dedupeKey: row.dedupeKey,
    titleKey: row.titleKey,
    bodyKey: row.bodyKey,
    params: asParams(row.params),
    createdAt: row.createdAt,
    readAt: row.readAt,
  };
}

function dayIso(value: Date): string {
  return value.toISOString().slice(0, 10);
}

@Injectable()
export class PrismaNotificationRepository implements NotificationRepository {
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: AppConfigReader,
  ) {}

  /** BE-P5-001: defaults for a user with no saved preferences come from app config. */
  private async defaults() {
    return defaultPreference({
      dailyLogTime: await this.config.value('notification.dailyLogDefaultTime'),
      quietStart: await this.config.value('notification.quietStartDefault'),
      quietEnd: await this.config.value('notification.quietEndDefault'),
    });
  }

  async getPreferences(userId: string): Promise<NotificationPreferenceRecord> {
    const row = await this.prisma.notificationPreference.findUnique({ where: { userId } });
    if (row) return mapPrefs(row);
    const now = new Date();
    return { ...(await this.defaults()), createdAt: now, updatedAt: now };
  }

  async putPreferences(userId: string, patch: PreferencePatch): Promise<NotificationPreferenceRecord> {
    const current = await this.getPreferences(userId);
    if (patch.version !== undefined && patch.version !== current.version) {
      throw new NotificationError('NOTIFICATION_CONFLICT');
    }
    const data = {
      budgetEnabled: patch.budgetEnabled ?? current.budgetEnabled,
      goalEnabled: patch.goalEnabled ?? current.goalEnabled,
      debtEnabled: patch.debtEnabled ?? current.debtEnabled,
      cardEnabled: patch.cardEnabled ?? current.cardEnabled,
      recurringEnabled: patch.recurringEnabled ?? current.recurringEnabled,
      monthReviewEnabled: patch.monthReviewEnabled ?? current.monthReviewEnabled,
      insightEnabled: patch.insightEnabled ?? current.insightEnabled,
      dailyLogEnabled: patch.dailyLogEnabled ?? current.dailyLogEnabled,
      dailyLogTime: patch.dailyLogTime ?? current.dailyLogTime,
      quietHoursEnabled: patch.quietHoursEnabled ?? current.quietHoursEnabled,
      quietStart: patch.quietStart ?? current.quietStart,
      quietEnd: patch.quietEnd ?? current.quietEnd,
      version: current.version + 1,
    };
    const existing = await this.prisma.notificationPreference.findUnique({ where: { userId } });
    if (!existing) {
      const created = await this.prisma.notificationPreference.create({
        data: { userId, ...data, version: 1 },
      });
      return mapPrefs(created);
    }
    const updated = await this.prisma.notificationPreference.update({
      where: { userId },
      data,
    });
    return mapPrefs(updated);
  }

  async list(userId: string): Promise<NotificationRecord[]> {
    const rows = await this.prisma.inAppNotification.findMany({
      where: { userId },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: 100,
    });
    return rows.map(row => mapNotification({ ...row, kind: row.kind as NotificationKind }));
  }

  async markRead(userId: string, id: string): Promise<NotificationRecord> {
    const row = await this.prisma.inAppNotification.findFirst({ where: { id, userId } });
    if (!row) throw new NotificationError('NOTIFICATION_NOT_FOUND');
    if (row.readAt) return mapNotification({ ...row, kind: row.kind as NotificationKind });
    const updated = await this.prisma.inAppNotification.update({
      where: { id },
      data: { readAt: new Date() },
    });
    return mapNotification({ ...updated, kind: updated.kind as NotificationKind });
  }

  async markAllRead(userId: string): Promise<number> {
    const result = await this.prisma.inAppNotification.updateMany({
      where: { userId, readAt: null },
      data: { readAt: new Date() },
    });
    return result.count;
  }

  async createIfAbsent(input: CreateNotificationInput): Promise<boolean> {
    try {
      await this.prisma.inAppNotification.create({
        data: {
          userId: input.userId,
          kind: input.kind,
          dedupeKey: input.dedupeKey,
          titleKey: input.titleKey,
          bodyKey: input.bodyKey,
          params: input.params as Prisma.InputJsonValue,
        },
      });
      return true;
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        return false;
      }
      throw error;
    }
  }

  async listUsersForEvaluate(): Promise<Array<{ userId: string; timezone: string }>> {
    const users = await this.prisma.user.findMany({
      where: { consentPausedAt: null },
      select: { id: true, timezone: true },
      orderBy: { id: 'asc' },
    });
    return users.map(user => ({ userId: user.id, timezone: user.timezone }));
  }

  async loadEvaluateContext(userId: string, now: Date): Promise<EvaluateUserContext> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, timezone: true, fiscalMonthStartDay: true },
    });
    if (!user) {
      return {
        userId,
        timezone: 'UTC',
        today: todayInTimeZone('UTC', now),
        prefs: { ...(await this.defaults()), createdAt: now, updatedAt: now },
        periodFrom: null,
        crossedThresholds: [],
        recurringSoon: [],
        billsDue: [],
        debtsDue: [],
        creditCards: [],
        hasTransactionToday: false,
      };
    }
    const prefs = await this.getPreferences(userId);
    const period = resolvePeriod(
      { period: 'month' },
      { timezone: user.timezone, fiscalMonthStartDay: user.fiscalMonthStartDay },
      now,
    );
    const periodFrom = period.from;
    const periodFromDate = new Date(`${periodFrom}T00:00:00.000Z`);
    const periodToDate = new Date(`${period.to}T00:00:00.000Z`);

    const monthBudget = await this.prisma.budgetMonth.findUnique({
      where: { userId_periodFrom: { userId, periodFrom: periodFromDate } },
      include: { categories: true },
    });
    const defaultBudget = monthBudget
      ? null
      : await this.prisma.budget.findUnique({
          where: { userId },
          include: { categories: true },
        });
    const budgetRow = monthBudget ?? defaultBudget;

    let crossed: number[] = [];
    if (budgetRow) {
      const expenses = await periodSpendRows(this.prisma, userId, periodFromDate, periodToDate);
      const record: BudgetRecord = {
        id: budgetRow.id,
        currencyCode: budgetRow.currencyCode,
        limitMinor: budgetRow.limitMinor,
        alertThresholds: budgetRow.alertThresholds,
        version: budgetRow.version,
        createdAt: budgetRow.createdAt,
        updatedAt: budgetRow.updatedAt,
        categories: budgetRow.categories.map(line => ({
          categoryId: line.categoryId,
          limitMinor: line.limitMinor,
        })),
        applyTo: monthBudget ? 'month' : 'default',
        isOverride: Boolean(monthBudget),
      };
      const spent = totalSpent(expenses, record.currencyCode);
      crossed = crossedThresholds(spent, record.limitMinor, record.alertThresholds);
    }

    const today = todayInTimeZone(user.timezone, now);
    const rules = await this.prisma.recurringRule.findMany({
      where: { userId, active: true },
      select: { id: true, nextExecutionDate: true, mode: true, remindDaysBefore: true },
    });
    const billsDue = rules
      .filter(rule => rule.mode === 'remind')
      .map(rule => {
        const dueDate = dayIso(rule.nextExecutionDate);
        return { id: rule.id, dueDate, daysLeft: daysBetween(today, dueDate), lead: rule.remindDaysBefore };
      })
      .filter(rule => rule.daysLeft <= rule.lead)
      .map(({ id, dueDate, daysLeft }) => ({ id, dueDate, daysLeft }));
    const debtRows = prefs.debtEnabled
      ? await this.prisma.personalDebt.findMany({
          where: { userId, archivedAt: null, outstandingMinor: { gt: 0 }, dueDate: { not: null } },
          select: { id: true, direction: true, dueDate: true },
          orderBy: { id: 'asc' },
        })
      : [];
    const debtsDue = debtRows
      .map(row => {
        const dueDate = dayIso(row.dueDate!);
        return { id: row.id, direction: row.direction, dueDate, daysLeft: daysBetween(today, dueDate) };
      })
      .filter(row => row.daysLeft <= DEBT_REMIND_DAYS);
    const recurringSoon = rules
      .filter(rule => rule.mode === 'auto')
      .map(rule => ({ id: rule.id, nextExecutionDate: dayIso(rule.nextExecutionDate) }))
      .filter(rule => dayBefore(rule.nextExecutionDate) === today);

    const creditRows = await this.prisma.financialAccount.findMany({
      where: { userId, type: 'credit', archivedAt: null },
      select: {
        id: true,
        paymentDueDay: true,
        creditLimitMinor: true,
        initialBalanceMinor: true,
        openedOn: true,
        statementCloseDay: true,
        statementDueMinor: true,
      },
      orderBy: { id: 'asc' },
    });
    let creditCards: EvaluateUserContext['creditCards'] = [];
    if (creditRows.length > 0) {
      const totals = await this.prisma.$queryRaw<{ accountId: string; total: string }[]>(Prisma.sql`
        SELECT t."accountId", COALESCE(SUM(t."amountMinor") FILTER (
          WHERE t."deletedAt" IS NULL AND t."occurredOn" >= a."openedOn"), 0)::text AS total
        FROM "Transaction" t JOIN "FinancialAccount" a ON a.id = t."accountId"
        WHERE t."userId" = ${userId}::uuid
          AND t."accountId" IN (${Prisma.join(creditRows.map(row => Prisma.sql`${row.id}::uuid`))})
        GROUP BY t."accountId"
      `);
      const byId = new Map(totals.map(total => [total.accountId, BigInt(total.total)]));
      const statements = await loadCardStatements(this.prisma, userId, creditRows, today);
      creditCards = creditRows.map(row => ({
        id: row.id,
        statement: statements.get(row.id) ?? null,
        paymentDueDay: row.paymentDueDay,
        creditLimitMinor: row.creditLimitMinor,
        balanceMinor: row.initialBalanceMinor + (byId.get(row.id) ?? 0n),
      }));
    }

    // Only checked when the reminder is on and due is decided in the service; cheap indexed lookup.
    const hasTransactionToday = prefs.dailyLogEnabled
      ? (await this.prisma.transaction.count({
          where: {
            userId,
            deletedAt: null,
            type: { in: ['income', 'expense', 'transfer'] },
            occurredOn: new Date(`${today}T00:00:00.000Z`),
          },
          take: 1,
        })) > 0
      : false;

    return {
      userId: user.id,
      timezone: user.timezone,
      today,
      prefs,
      // Fiscal month start for card usage dedupe; budget alerts still need crossed thresholds.
      periodFrom,
      crossedThresholds: crossed,
      recurringSoon,
      billsDue,
      debtsDue,
      creditCards,
      hasTransactionToday,
    };
  }
}
