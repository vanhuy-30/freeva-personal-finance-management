import type { UserAccountSummary } from './user-account-summary';

export const USER_LOOKUP_REPOSITORY = Symbol('USER_LOOKUP_REPOSITORY');

export interface UserLookupRepository {
  findById(userId: string): Promise<UserAccountSummary | null>;
  findByEmail(email: string): Promise<UserAccountSummary | null>;
  /**
   * WA-P7-E01: ends every session of the user and records it, in one transaction.
   * False when the user does not exist.
   */
  signOutEverywhere(staffActorId: string, userId: string): Promise<boolean>;
  /**
   * WA-P7-E01: locks (ending every session) or unlocks the account and records it,
   * in one transaction. Null when the user does not exist. Locking a locked account
   * keeps the first lock time.
   */
  setLocked(
    staffActorId: string,
    userId: string,
    locked: boolean,
  ): Promise<UserAccountSummary | null>;
}
