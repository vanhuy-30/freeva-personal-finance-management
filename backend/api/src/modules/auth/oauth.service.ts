import { ConflictException, Inject, Injectable } from '@nestjs/common';
import type { SessionDevice } from './domain/auth.repository';
import {
  OAUTH_REPOSITORY,
  OAUTH_VERIFIER,
  type OAuthProvider,
  type OAuthRepository,
  type OAuthVerifier,
} from './domain/oauth';
import { AuthCrypto } from './infrastructure/auth-crypto';
import { TERMS_VERSION, accountLocked, unauthorized } from './auth.service';

const conflict = (code: string, message: string) =>
  new ConflictException({ error: { code, message } });

@Injectable()
export class OAuthService {
  constructor(
    @Inject(OAUTH_REPOSITORY) private readonly repository: OAuthRepository,
    @Inject(OAUTH_VERIFIER) private readonly verifier: OAuthVerifier,
    private readonly crypto: AuthCrypto,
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
    options: { termsAccepted?: boolean; device?: SessionDevice } = {},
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
    return {
      accessToken,
      tokenType: 'Bearer' as const,
      expiresAt: result.session.expiresAt,
      sessionId: result.session.id,
      created: result.created,
    };
  }
}
