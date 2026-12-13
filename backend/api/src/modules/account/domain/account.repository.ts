import type { StoredProviderToken } from '../../auth/domain/oauth';
import type { AccountExport } from './account-export';

export const ACCOUNT_REPOSITORY = Symbol('ACCOUNT_REPOSITORY');

export interface AccountRepository {
  exportForUser(userId: string): Promise<AccountExport | null>;
  /** Null when there is no such user; else the provider tokens to revoke now that it is gone (BE-P6-004). */
  deleteAccount(userId: string): Promise<StoredProviderToken[] | null>;
  /** Email of the account a live deletion token belongs to, or null. Spends nothing (BE-P2-102). */
  findDeletionEmail(tokenHash: string): Promise<string | null>;
  /** Spends a live deletion token and deletes its account in one transaction. Null if the token is not live. */
  deleteAccountByToken(tokenHash: string): Promise<StoredProviderToken[] | null>;
}
