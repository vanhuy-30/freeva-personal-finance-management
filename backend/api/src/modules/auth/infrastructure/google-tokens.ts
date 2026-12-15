import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const REVOKE_URL = 'https://oauth2.googleapis.com/revoke';

export type GoogleFetch = (url: string, init: RequestInit) => Promise<Response>;

/**
 * Google sign-in REST calls that need the web client's secret. Deleting an
 * account should also drop what the person granted Freeva: the app's
 * one-time server auth code is traded for a refresh token, which deletion
 * revokes. Without `GOOGLE_OAUTH_SERVER_CLIENT_ID` and
 * `GOOGLE_OAUTH_CLIENT_SECRET` both calls do nothing. Tokens and Google's
 * answers are never logged.
 */
@Injectable()
export class GoogleTokens {
  private readonly logger = new Logger(GoogleTokens.name);
  readonly clientId: string;
  private readonly secret: string;
  /** Replaced in tests. */
  send: GoogleFetch = (url, init) => fetch(url, init);

  constructor(config: ConfigService) {
    this.clientId = config.get<string>('GOOGLE_OAUTH_SERVER_CLIENT_ID')?.trim() ?? '';
    this.secret = config.get<string>('GOOGLE_OAUTH_CLIENT_SECRET')?.trim() ?? '';
  }

  get enabled(): boolean {
    return !!(this.clientId && this.secret);
  }

  /** The refresh token for a server auth code, or null when it cannot be had. */
  async exchange(code: string): Promise<string | null> {
    if (!this.enabled) return null;
    const body = await this.post(TOKEN_URL, {
      client_id: this.clientId,
      client_secret: this.secret,
      code,
      grant_type: 'authorization_code',
    });
    const token = (body as { refresh_token?: unknown } | null)?.refresh_token;
    return typeof token === 'string' && token ? token : null;
  }

  /** True when Google accepted the revocation. */
  async revoke(refreshToken: string): Promise<boolean> {
    if (!this.enabled) return false;
    return (await this.post(REVOKE_URL, { token: refreshToken })) !== null;
  }

  private async post(url: string, fields: Record<string, string>): Promise<unknown> {
    try {
      const response = await this.send(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams(fields).toString(),
        signal: AbortSignal.timeout(5000),
      });
      if (!response.ok) {
        this.logger.warn(`Google ${new URL(url).pathname} answered ${response.status}`);
        return null;
      }
      const text = await response.text();
      return text ? (JSON.parse(text) as unknown) : {};
    } catch (error) {
      this.logger.warn(
        `Google ${new URL(url).pathname} failed: ${error instanceof Error ? error.name : 'error'}`,
      );
      return null;
    }
  }
}
