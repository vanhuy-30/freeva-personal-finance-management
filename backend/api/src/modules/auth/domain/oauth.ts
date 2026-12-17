import type { Session, SessionDevice } from './auth.repository';

export type OAuthProvider = 'google' | 'apple';
export interface OAuthIdentity {
  provider: OAuthProvider;
  subject: string;
  email?: string;
  /** The token's audience: the client ID it was issued to (BE-P6-004). */
  clientId?: string;
}
/** BE-P6-004: a provider refresh token kept to revoke when the account goes. */
export interface StoredProviderToken {
  provider: OAuthProvider;
  clientId: string;
  refreshTokenEncrypted: string;
}
export const OAUTH_VERIFIER = Symbol('OAUTH_VERIFIER');
export interface OAuthVerifier {
  assertEnabled(provider: OAuthProvider): void;
  verify(
    provider: OAuthProvider,
    idToken: string,
    nonce: string,
  ): Promise<OAuthIdentity>;
}
export const OAUTH_REPOSITORY = Symbol('OAUTH_REPOSITORY');
export interface OAuthRepository {
  createChallenge(
    provider: OAuthProvider,
    tokenHash: string,
    expiresAt: Date,
  ): Promise<void>;
  hasChallenge(provider: OAuthProvider, tokenHash: string): Promise<boolean>;
  login(
    identity: OAuthIdentity,
    challengeHash: string,
    sessionHash: string,
    expiresAt: Date,
    options?: OAuthLoginOptions,
  ): Promise<OAuthLoginResult>;
  /** Keeps the newest refresh token for this identity (encrypted by the caller). */
  saveRefreshToken(
    identity: Pick<OAuthIdentity, 'provider' | 'subject'>,
    clientId: string,
    refreshTokenEncrypted: string,
  ): Promise<void>;
}

export interface OAuthLoginOptions {
  device?: SessionDevice;
  /** Language of a new account; missing keeps the default. */
  locale?: 'vi' | 'en';
  /** Recorded on the account only when this sign-in creates it. */
  terms?: { acceptedAt: Date; version: string };
}
/**
 * `emailInUse`: the provider's email already has a Freeva account (never
 * merged). `termsRequired`: a new account, but the terms were not accepted.
 */
export type OAuthLoginResult =
  | { session: Session; created: boolean }
  | 'locked'
  | 'emailInUse'
  | 'termsRequired'
  | null;
