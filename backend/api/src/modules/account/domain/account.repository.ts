import type { StoredProviderToken } from '../../auth/domain/oauth';
import type { AccountExport } from './account-export';

export interface PausedAccount {
  id: string;
  email: string;
  locale: string;
  pausedAt: Date;
}

export const ACCOUNT_REPOSITORY = Symbol('ACCOUNT_REPOSITORY');

export interface AccountRepository {
  exportForUser(userId: string): Promise<AccountExport | null>;
  /** Null when there is no such user; else the provider tokens to revoke now that it is gone (BE-P6-004). */
  deleteAccount(userId: string): Promise<StoredProviderToken[] | null>;
  /** BE-P6-005: paused since before [pausedBefore] and not yet warned. */
  findPausedToWarn(pausedBefore: Date, limit: number): Promise<PausedAccount[]>;
  markPausedWarned(userId: string, at: Date): Promise<void>;
  /** BE-P6-005: paused since before [pausedBefore] and warned before [warnedBefore]. Oldest first. */
  findPausedToPurge(pausedBefore: Date, warnedBefore: Date, limit: number): Promise<string[]>;
  /** Email of the account a live deletion token belongs to, or null. Spends nothing (BE-P2-102). */
  findDeletionEmail(tokenHash: string): Promise<string | null>;
  /** Spends a live deletion token and deletes its account in one transaction. Null if the token is not live. */
  deleteAccountByToken(tokenHash: string): Promise<StoredProviderToken[] | null>;
}
