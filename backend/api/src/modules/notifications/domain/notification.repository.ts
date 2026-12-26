import type { CardStatement } from '../../financial-accounts/domain/card-statement';
import type {
  NotificationKind,
  NotificationPreferenceRecord,
  NotificationRecord,
} from './notification';

export const NOTIFICATION_REPOSITORY = Symbol('NOTIFICATION_REPOSITORY');

export type PreferencePatch = {
  budgetEnabled?: boolean;
  goalEnabled?: boolean;
  debtEnabled?: boolean;
  cardEnabled?: boolean;
  recurringEnabled?: boolean;
  monthReviewEnabled?: boolean;
  insightEnabled?: boolean;
  dailyLogEnabled?: boolean;
  dailyLogTime?: string;
  quietHoursEnabled?: boolean;
  quietStart?: string;
  quietEnd?: string;
  version?: number;
};

export type CreateNotificationInput = {
  userId: string;
  kind: NotificationKind;
  dedupeKey: string;
  titleKey: string;
  bodyKey: string;
  params: Record<string, string | number>;
};

export type RecurringSoonRow = {
  id: string;
  nextExecutionDate: string;
};

/** Pending bill (remind rule): within its lead window, or already past due (daysLeft < 0). */
export type BillDueRow = {
  id: string;
  dueDate: string;
  daysLeft: number;
};

/** Open lend/borrow debt within its reminder window or past due (daysLeft < 0). */
export type DebtDueRow = {
  id: string;
  direction: 'lent' | 'borrowed';
  dueDate: string;
  daysLeft: number;
};

/** Active credit wallet for card alerts (BE-P2-E07). Balance includes initial + undeleted legs. */
export type CreditCardRow = {
  id: string;
  paymentDueDay: number | null;
  creditLimitMinor: bigint | null;
  balanceMinor: bigint;
  /** Known only with both a close and a due day. */
  statement?: CardStatement | null;
};

export type EvaluateUserContext = {
  userId: string;
  timezone: string;
  /** Local calendar day in the profile timezone (YYYY-MM-DD). */
  today: string;
  prefs: NotificationPreferenceRecord;
  /** Fiscal month start (YYYY-MM-DD) for budget and card usage dedupe. */
  periodFrom: string | null;
  crossedThresholds: number[];
  recurringSoon: RecurringSoonRow[];
  billsDue: BillDueRow[];
  debtsDue: DebtDueRow[];
  creditCards: CreditCardRow[];
  /** Any income/expense/transfer dated `today` (profile timezone), not deleted. Adjustments do not count. */
  hasTransactionToday: boolean;
};

export interface NotificationRepository {
  getPreferences(userId: string): Promise<NotificationPreferenceRecord>;
  putPreferences(userId: string, patch: PreferencePatch): Promise<NotificationPreferenceRecord>;
  list(userId: string): Promise<NotificationRecord[]>;
  markRead(userId: string, id: string): Promise<NotificationRecord>;
  markAllRead(userId: string): Promise<number>;
  /** Insert if dedupeKey is new; returns whether a row was created. */
  createIfAbsent(input: CreateNotificationInput): Promise<boolean>;
  /** Users with prefs or defaults that may need evaluation. */
  listUsersForEvaluate(): Promise<Array<{ userId: string; timezone: string }>>;
  loadEvaluateContext(userId: string, now: Date): Promise<EvaluateUserContext>;
}
