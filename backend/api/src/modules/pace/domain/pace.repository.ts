import type { CardRow, LoanRow, RuleRow } from './dues';

export const PACE_REPOSITORY = Symbol('PACE_REPOSITORY');

export interface PaceProfile { timezone: string; fiscalMonthStartDay: number; defaultCurrencyCode: string; minorDigits: number }

export interface LedgerRow {
  id: string;
  /** Positive for spending, negative for a refund. */
  amountMinor: bigint;
  categoryId: string | null;
  /** A refund of an expense in the range carries the expense's date, as the budget does. */
  date: string;
  counts: boolean;
  recurring: boolean;
  /** Merchant or note, to name an excluded expense. */
  label: string | null;
}

export interface PaceSources {
  ledger: LedgerRow[];
  categories: { id: string; name: string; parentId: string | null }[];
  /** Null without a wallet in the currency. */
  walletMinor: bigint | null;
  rules: RuleRow[];
  loans: LoanRow[];
  cards: CardRow[];
}

export interface PaceRepository {
  profile(userId: string): Promise<PaceProfile | null>;
  /** Everything in `currencyCode` the pace needs, with spending dated from `historyFrom` to `today`. */
  sources(userId: string, currencyCode: string, historyFrom: string, today: string): Promise<PaceSources>;
}
