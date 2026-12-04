export type UserAccountSummary = {
  id: string;
  email: string;
  locale: string;
  timezone: string;
  defaultCurrencyCode: string;
  fiscalMonthStartDay: number;
  createdAt: Date;
  /** WA-P7-E01: null until the person confirms their email. */
  emailVerifiedAt: Date | null;
  /** WA-P7-E01: set while staff keep the account locked. */
  lockedAt: Date | null;
};
