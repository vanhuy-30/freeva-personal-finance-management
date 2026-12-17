import { ConflictException, Inject, Injectable, Logger } from '@nestjs/common';
import type { SessionDevice } from './domain/auth.repository';
import {
  OAUTH_REPOSITORY,
  OAUTH_VERIFIER,
  type OAuthIdentity,
  type OAuthProvider,
  type OAuthRepository,
  type OAuthVerifier,
  type StoredProviderToken,
} from './domain/oauth';
import { AppleTokens } from './infrastructure/apple-tokens';
import { GoogleTokens } from './infrastructure/google-tokens';
import { AuthCrypto } from './infrastructure/auth-crypto';
import { TERMS_VERSION, accountLocked, unauthorized } from './auth.service';

const conflict = (code: string, message: string) =>
  new ConflictException({ error: { code, message } });

@Injectable()
export class OAuthService {
  private readonly logger = new Logger(OAuthService.name);

  constructor(
    @Inject(OAUTH_REPOSITORY) private readonly repository: OAuthRepository,
    @Inject(OAUTH_VERIFIER) private readonly verifier: OAuthVerifier,
    private readonly crypto: AuthCrypto,
    private readonly apple: AppleTokens,
    private readonly google: GoogleTokens,
  ) {}

  async challenge(provider: OAuthProvider) {
    this.verifier.assertEnabled(provider);
    const challengeToken = this.crypto.token();
    const nonce = this.crypto.digest(challengeToken);
    const expiresAt = new Date(Date.now() + 5 * 60_000);
    await this.repository.createChallenge(provider, nonce, expiresAt);
    return { challengeToken, nonce, expiresAt };
  }

  async login(
    provider: OAuthProvider,
    idToken: string,
    challengeToken: string,
    options: {
      termsAccepted?: boolean;
      locale?: 'vi' | 'en';
      device?: SessionDevice;
      /** The provider's one-time code, traded for the refresh token deletion revokes. */
      authorizationCode?: string;
    } = {},
  ) {
    this.verifier.assertEnabled(provider);
    const nonce = this.crypto.digest(challengeToken);
    if (!(await this.repository.hasChallenge(provider, nonce)))
      throw unauthorized();
    const identity = await this.verifier.verify(provider, idToken, nonce);
    const accessToken = this.crypto.token();
    const result = await this.repository.login(
      identity,
      nonce,
      this.crypto.digest(accessToken),
      new Date(Date.now() + 7 * 24 * 60 * 60_000),
      {
        device: options.device,
        locale: options.locale,
        terms: options.termsAccepted
          ? { acceptedAt: new Date(), version: TERMS_VERSION }
          : undefined,
      },
    );
    if (result === 'locked') throw accountLocked();
    // Said only after the provider proved the email belongs to the caller.
    if (result === 'emailInUse')
      throw conflict(
        'OAUTH_EMAIL_IN_USE',
        'This email already has an account; sign in with the password',
      );
    if (result === 'termsRequired')
      throw conflict('OAUTH_TERMS_REQUIRED', 'Accept the terms to sign up');
    if (!result) throw unauthorized();
    if (options.authorizationCode) {
      if (provider === 'apple' && identity.clientId)
        await this.keepToken(identity, identity.clientId, () =>
          this.apple.exchange(identity.clientId!, options.authorizationCode!),
        );
      if (provider === 'google' && this.google.enabled)
        await this.keepToken(identity, this.google.clientId, () =>
          this.google.exchange(options.authorizationCode!),
        );
    }
    return {
      accessToken,
      tokenType: 'Bearer' as const,
      expiresAt: result.session.expiresAt,
      sessionId: result.session.id,
      created: result.created,
    };
  }

  /**
   * BE-P6-004: revokes the provider tokens of a deleted account. Runs after the
   * deletion committed; a failure is logged (no token) and never undoes it.
   */
  async revokeStored(tokens: StoredProviderToken[]): Promise<void> {
    for (const token of tokens) {
      let refreshToken: string;
      try {
        refreshToken = this.crypto.decrypt(token.refreshTokenEncrypted);
      } catch {
        this.logger.warn(`Stored ${token.provider} token could not be read`);
        continue;
      }
      const revoked =
        token.provider === 'apple'
          ? await this.apple.revoke(token.clientId, refreshToken)
          : await this.google.revoke(refreshToken);
      if (!revoked) this.logger.warn(`${token.provider} token was not revoked`);
    }
  }

  /** Best effort: the sign-in already succeeded, so a failure here only loses the revoke. */
  private async keepToken(
    identity: Pick<OAuthIdentity, 'provider' | 'subject'>,
    clientId: string,
    exchange: () => Promise<string | null>,
  ): Promise<void> {
    try {
      const refreshToken = await exchange();
      if (refreshToken)
        await this.repository.saveRefreshToken(
          identity,
          clientId,
          this.crypto.encrypt(refreshToken),
        );
    } catch {
      this.logger.warn(`${identity.provider} token could not be kept`);
    }
  }
}
