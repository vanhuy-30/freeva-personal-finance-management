import type { AccountExport } from './account-export';

export const ACCOUNT_REPOSITORY = Symbol('ACCOUNT_REPOSITORY');

export interface AccountRepository {
  exportForUser(userId: string): Promise<AccountExport | null>;
  deleteAccount(userId: string): Promise<boolean>;
  /** Email of the account a live deletion token belongs to, or null. Spends nothing (BE-P2-102). */
  findDeletionEmail(tokenHash: string): Promise<string | null>;
  /** Spends a live deletion token and deletes its account in one transaction. False if the token is not live. */
  deleteAccountByToken(tokenHash: string): Promise<boolean>;
}
