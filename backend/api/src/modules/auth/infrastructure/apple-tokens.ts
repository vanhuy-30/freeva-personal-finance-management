import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { SignJWT, importPKCS8, type KeyLike } from 'jose';

const APPLE = 'https://appleid.apple.com';

export type AppleFetch = (url: string, init: RequestInit) => Promise<Response>;

/**
 * BE-P6-004: Sign in with Apple REST calls that need the `.p8` key. Apple asks
 * apps that offer account deletion to revoke the user's token: the sign-in
 * code is traded for a refresh token, which deletion revokes. Without
 * `APPLE_SIGN_IN_TEAM_ID`, `APPLE_SIGN_IN_KEY_ID` and
 * `APPLE_SIGN_IN_PRIVATE_KEY_BASE64` both calls do nothing.
 * Tokens and Apple's answers are never logged.
 */
@Injectable()
export class AppleTokens {
  private readonly logger = new Logger(AppleTokens.name);
  private readonly teamId: string;
  private readonly keyId: string;
  private readonly pem: string;
  private key?: Promise<KeyLike>;
  /** Replaced in tests. */
  send: AppleFetch = (url, init) => fetch(url, init);

  constructor(config: ConfigService) {
    this.teamId = config.get<string>('APPLE_SIGN_IN_TEAM_ID')?.trim() ?? '';
    this.keyId = config.get<string>('APPLE_SIGN_IN_KEY_ID')?.trim() ?? '';
    const encoded =
      config.get<string>('APPLE_SIGN_IN_PRIVATE_KEY_BASE64')?.trim() ?? '';
    this.pem = encoded ? Buffer.from(encoded, 'base64').toString('utf8') : '';
  }

  get enabled(): boolean {
    return !!(this.teamId && this.keyId && this.pem);
  }

  /** The refresh token for a sign-in code, or null when it cannot be had. */
  async exchange(clientId: string, code: string): Promise<string | null> {
    if (!this.enabled) return null;
    const body = await this.post('/auth/token', clientId, {
      code,
      grant_type: 'authorization_code',
    });
    const token = (body as { refresh_token?: unknown } | null)?.refresh_token;
    return typeof token === 'string' && token ? token : null;
  }

  /** True when Apple accepted the revocation. */
  async revoke(clientId: string, refreshToken: string): Promise<boolean> {
    if (!this.enabled) return false;
    return (
      (await this.post('/auth/revoke', clientId, {
        token: refreshToken,
        token_type_hint: 'refresh_token',
      })) !== null
    );
  }

  private async post(
    path: string,
    clientId: string,
    fields: Record<string, string>,
  ): Promise<unknown> {
    try {
      const response = await this.send(`${APPLE}${path}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          client_id: clientId,
          client_secret: await this.clientSecret(clientId),
          ...fields,
        }).toString(),
        signal: AbortSignal.timeout(5000),
      });
      if (!response.ok) {
        this.logger.warn(`Apple ${path} answered ${response.status}`);
        return null;
      }
      const text = await response.text();
      return text ? (JSON.parse(text) as unknown) : {};
    } catch (error) {
      this.logger.warn(
        `Apple ${path} failed: ${error instanceof Error ? error.name : 'error'}`,
      );
      return null;
    }
  }

  private async clientSecret(clientId: string): Promise<string> {
    this.key ??= importPKCS8(this.pem, 'ES256');
    return new SignJWT({})
      .setProtectedHeader({ alg: 'ES256', kid: this.keyId })
      .setIssuer(this.teamId)
      .setSubject(clientId)
      .setAudience(APPLE)
      .setIssuedAt()
      .setExpirationTime('5m')
      .sign(await this.key);
  }
}
