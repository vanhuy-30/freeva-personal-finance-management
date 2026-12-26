import { AppConfigReader } from '../app-config/app-config.reader';
import { Inject, Injectable, Logger, Optional } from '@nestjs/common';
import { PUSH_DISPATCHER, type PushDispatcher } from '../push/domain/push-sender';
import {
  assertKindWritable,
  billDueDedupeKey,
  budgetDedupeKey,
  CARD_DUE_WINDOW_DAYS,
  cardDueDedupeKey,
  cardUsageDedupeKey,
  cardUsageThresholds,
  creditOutstanding,
  dailyLogDedupeKey,
  daysBetween,
  debtDueDedupeKey,
  isDailyLogDue,
  isInQuietHours,
  kindToggles,
  nextDueDateIso,
  NotificationError,
  parseHm,
  recurringDedupeKey,
  validateQuietWindow,
  type NotificationPreferenceRecord,
  type NotificationRecord,
} from './domain/notification';
import {
  NOTIFICATION_REPOSITORY,
  type NotificationRepository,
} from './domain/notification.repository';
import type { PutNotificationPreferencesDto } from './notification.dto';

function preferenceResponse(prefs: NotificationPreferenceRecord) {
  return {
    kinds: kindToggles(prefs),
    dailyLogTime: prefs.dailyLogTime,
    quietHoursEnabled: prefs.quietHoursEnabled,
    quietStart: prefs.quietStart,
    quietEnd: prefs.quietEnd,
    version: prefs.version,
    updatedAt: prefs.updatedAt.toISOString(),
  };
}

function notificationResponse(row: NotificationRecord) {
  return {
    id: row.id,
    kind: row.kind,
    titleKey: row.titleKey,
    bodyKey: row.bodyKey,
    params: row.params,
    createdAt: row.createdAt.toISOString(),
    readAt: row.readAt ? row.readAt.toISOString() : null,
  };
}

@Injectable()
export class NotificationService {
  private readonly logger = new Logger(NotificationService.name);

  constructor(
    @Inject(NOTIFICATION_REPOSITORY) private readonly repository: NotificationRepository,
    private readonly config: AppConfigReader,
    @Optional() @Inject(PUSH_DISPATCHER) private readonly push?: PushDispatcher,
  ) {}

  async getPreferences(userId: string) {
    return preferenceResponse(await this.repository.getPreferences(userId));
  }

  async putPreferences(userId: string, dto: PutNotificationPreferencesDto) {
    if (dto.budgetEnabled !== undefined) assertKindWritable('budget', dto.budgetEnabled);
    if (dto.goalEnabled !== undefined) assertKindWritable('goal', dto.goalEnabled);
    if (dto.debtEnabled !== undefined) assertKindWritable('debt', dto.debtEnabled);
    if (dto.cardEnabled !== undefined) assertKindWritable('card', dto.cardEnabled);
    if (dto.recurringEnabled !== undefined) assertKindWritable('recurring', dto.recurringEnabled);
    if (dto.monthReviewEnabled !== undefined) {
      assertKindWritable('month_review', dto.monthReviewEnabled);
    }
    if (dto.insightEnabled !== undefined) assertKindWritable('insight', dto.insightEnabled);
    if (dto.dailyLogEnabled !== undefined) assertKindWritable('daily_log', dto.dailyLogEnabled);
    if (dto.dailyLogTime !== undefined) parseHm(dto.dailyLogTime);

    const quietStart = dto.quietStart;
    const quietEnd = dto.quietEnd;
    if (quietStart !== undefined || quietEnd !== undefined || dto.quietHoursEnabled === true) {
      const current = await this.repository.getPreferences(userId);
      validateQuietWindow(quietStart ?? current.quietStart, quietEnd ?? current.quietEnd);
    }

    const prefs = await this.repository.putPreferences(userId, {
      budgetEnabled: dto.budgetEnabled,
      goalEnabled: dto.goalEnabled,
      debtEnabled: dto.debtEnabled,
      cardEnabled: dto.cardEnabled,
      recurringEnabled: dto.recurringEnabled,
      monthReviewEnabled: dto.monthReviewEnabled,
      insightEnabled: dto.insightEnabled,
      dailyLogEnabled: dto.dailyLogEnabled,
      dailyLogTime: dto.dailyLogTime,
      quietHoursEnabled: dto.quietHoursEnabled,
      quietStart: dto.quietStart,
      quietEnd: dto.quietEnd,
      version: dto.version,
    });
    return preferenceResponse(prefs);
  }

  async list(userId: string) {
    const items = await this.repository.list(userId);
    return { items: items.map(notificationResponse) };
  }

  async markRead(userId: string, id: string) {
    return notificationResponse(await this.repository.markRead(userId, id));
  }

  async markAllRead(userId: string) {
    const updated = await this.repository.markAllRead(userId);
    return { updated };
  }

  async evaluate(userId: string | null, now = new Date()): Promise<{ created: number }> {
    const users =
      userId === null
        ? await this.repository.listUsersForEvaluate()
        : [{ userId, timezone: '' }];
    let created = 0;
    for (const user of users) {
      created += await this.evaluateOne(user.userId, now);
    }
    await this.drainPush(userId, now);
    return { created };
  }

  /** FCM push (BE-P2-015). A push failure must never fail the inbox evaluation. */
  private async drainPush(userId: string | null, now: Date): Promise<void> {
    if (!this.push) return;
    try {
      await this.push.drain(userId, now);
    } catch (error) {
      const code = error instanceof Error ? error.name : 'unknown';
      this.logger.warn({ code }, 'push.drain.failed');
    }
  }

  private async evaluateOne(userId: string, now: Date): Promise<number> {
    const context = await this.repository.loadEvaluateContext(userId, now);
    if (isInQuietHours(context.prefs, context.timezone, now)) return 0;

    let created = 0;
    if (context.prefs.budgetEnabled && context.periodFrom !== null) {
      // BE-P5-001: every threshold the user picked is notified (no 80% floor).
      for (const threshold of context.crossedThresholds) {
        const ok = await this.repository.createIfAbsent({
          userId,
          kind: 'budget',
          dedupeKey: budgetDedupeKey(context.periodFrom, threshold),
          titleKey: 'budget_threshold',
          bodyKey: 'budget_threshold_body',
          params: { threshold, periodFrom: context.periodFrom },
        });
        if (ok) created += 1;
      }
    }

    if (context.prefs.recurringEnabled) {
      for (const rule of context.recurringSoon) {
        const ok = await this.repository.createIfAbsent({
          userId,
          kind: 'recurring',
          dedupeKey: recurringDedupeKey(rule.id, rule.nextExecutionDate),
          titleKey: 'recurring_soon',
          bodyKey: 'recurring_soon_body',
          params: { ruleId: rule.id, executionDate: rule.nextExecutionDate },
        });
        if (ok) created += 1;
      }
    }

    if (context.prefs.recurringEnabled) {
      for (const bill of context.billsDue) {
        const overdue = bill.daysLeft < 0;
        const ok = await this.repository.createIfAbsent({
          userId,
          kind: 'recurring',
          dedupeKey: billDueDedupeKey(bill.id, bill.dueDate, overdue),
          titleKey: overdue ? 'bill_overdue' : 'bill_due',
          bodyKey: overdue ? 'bill_overdue_body' : 'bill_due_body',
          params: { ruleId: bill.id, dueDate: bill.dueDate, days: Math.abs(bill.daysLeft) },
        });
        if (ok) created += 1;
      }
    }

    if (context.prefs.debtEnabled) {
      for (const debt of context.debtsDue) {
        const overdue = debt.daysLeft < 0;
        const ok = await this.repository.createIfAbsent({
          userId,
          kind: 'debt',
          dedupeKey: debtDueDedupeKey(debt.id, debt.dueDate, overdue),
          titleKey: overdue ? 'debt_overdue' : 'debt_due',
          bodyKey: overdue ? 'debt_overdue_body' : 'debt_due_body',
          params: { debtId: debt.id, direction: debt.direction, dueDate: debt.dueDate, days: Math.abs(debt.daysLeft) },
        });
        if (ok) created += 1;
      }
    }

    if (context.prefs.cardEnabled) {
      for (const card of context.creditCards) {
        const used = creditOutstanding(card.balanceMinor);
        // A paid statement has no reminder until the next one closes.
        const due = card.statement
          ? card.statement.remainingMinor > 0n ? card.statement.dueOn : null
          : nextDueDateIso(card.paymentDueDay, context.today);
        if (due !== null && used > 0n) {
          const days = daysBetween(context.today, due);
          if (days >= 0 && days <= CARD_DUE_WINDOW_DAYS) {
            const ok = await this.repository.createIfAbsent({
              userId,
              kind: 'card',
              dedupeKey: cardDueDedupeKey(card.id, due),
              titleKey: 'card_due',
              bodyKey: 'card_due_body',
              params: { days, accountId: card.id },
            });
            if (ok) created += 1;
          }
        }
        if (context.periodFrom !== null) {
          const levels = {
            high: await this.config.value('creditCard.highUsagePercent'),
            critical: await this.config.value('creditCard.criticalUsagePercent'),
          };
          for (const threshold of cardUsageThresholds(used, card.creditLimitMinor, levels)) {
            const near = threshold >= levels.critical;
            const ok = await this.repository.createIfAbsent({
              userId,
              kind: 'card',
              dedupeKey: cardUsageDedupeKey(card.id, context.periodFrom, threshold),
              titleKey: near ? 'card_near_limit' : 'card_high_debt',
              bodyKey: near ? 'card_near_limit_body' : 'card_high_debt_body',
              params: { threshold, accountId: card.id },
            });
            if (ok) created += 1;
          }
        }
      }
    }

    if (
      context.prefs.dailyLogEnabled &&
      !context.hasTransactionToday &&
      isDailyLogDue(context.prefs.dailyLogTime, context.timezone, now)
    ) {
      const ok = await this.repository.createIfAbsent({
        userId,
        kind: 'daily_log',
        dedupeKey: dailyLogDedupeKey(context.today),
        titleKey: 'daily_log',
        bodyKey: 'daily_log_body',
        params: {},
      });
      if (ok) created += 1;
    }

    return created;
  }
}

export { NotificationError };
