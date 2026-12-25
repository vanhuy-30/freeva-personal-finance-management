import { ConfigService } from '@nestjs/config';
import type { TokenPurpose } from './domain/auth.repository';

/** Injection token for the validated link settings (see `readAppLinkSettings`). */
export const APP_LINK_SETTINGS = Symbol('APP_LINK_SETTINGS');

export interface AppLinkSettings {
  /** Origin (plus optional path prefix) that serves the link pages, without a trailing slash. */
  baseUrl: string;
}

/** Single-use token lifetimes; the email text and the stored expiry both read this. */
export const TOKEN_TTL_MINUTES: Record<TokenPurpose, number> = {
  verify_email: 24 * 60,
  reset_password: 30,
  delete_account: 30,
};

/**
 * Public paths of the link pages. Verify and reset keep the same shape whether the API serves them
 * (staging fallback) or the web app (apps/web) does, so only `APP_LINK_BASE_URL` changes.
 * The account deletion page exists only on the web app (BE-P2-102).
 */
export const AUTH_LINK_PATHS: Record<TokenPurpose, string> = {
  verify_email: 'verify-email',
  reset_password: 'reset-password',
  delete_account: 'delete-account/confirm',
};

/** Link pages the API itself still serves, outside the `/api` prefix (see `main.ts`). */
export const API_LINK_PAGES = [AUTH_LINK_PATHS.verify_email, AUTH_LINK_PATHS.reset_password];

const LOCAL_BASE_URL = 'http://localhost:3000';

/**
 * Reads `APP_LINK_BASE_URL`. HTTPS is mandatory (mail clients drop other schemes); plain http is
 * accepted only for localhost in development/test, where the variable may also be left unset.
 * Anything else fails start-up so a bad value never reaches a sent email.
 */
export function readAppLinkSettings(config: ConfigService): AppLinkSettings {
  const local = ['development', 'test'].includes(config.get<string>('NODE_ENV') ?? '');
  const raw = config.get<string>('APP_LINK_BASE_URL')?.trim();
  if (!raw) {
    if (local) return { baseUrl: LOCAL_BASE_URL };
    throw new Error('APP_LINK_BASE_URL is required');
  }
  let url: URL;
  try {
    url = new URL(raw);
  } catch {
    throw new Error('APP_LINK_BASE_URL must be an absolute URL');
  }
  const loopback = ['localhost', '127.0.0.1', '[::1]'].includes(url.hostname);
  const allowed = url.protocol === 'https:' || (url.protocol === 'http:' && local && loopback);
  if (!allowed) throw new Error('APP_LINK_BASE_URL must use https');
  if (url.username || url.password) throw new Error('APP_LINK_BASE_URL must not contain credentials');
  if (url.search || url.hash) throw new Error('APP_LINK_BASE_URL must not contain a query or fragment');
  return { baseUrl: `${url.origin}${url.pathname.replace(/\/+$/, '')}` };
}

/**
 * Link for an emailed token. The token sits in the URL fragment, which browsers never send to a
 * server, so it stays out of access logs, proxies and Referer headers. `lang` tells the page which
 * language the email was written in; it sits there too, so the web pages stay static.
 */
export function buildAuthLink(
  settings: AppLinkSettings,
  purpose: TokenPurpose,
  token: string,
  locale = 'vi',
): string {
  const lang = locale === 'en' ? '&lang=en' : '';
  return `${settings.baseUrl}/${AUTH_LINK_PATHS[purpose]}#token=${encodeURIComponent(token)}${lang}`;
}

function lifetimeLabel(minutes: number, english: boolean): string {
  const hours = minutes % 60 === 0;
  const count = hours ? minutes / 60 : minutes;
  if (english) return `${count} ${hours ? 'hours' : 'minutes'}`;
  return `${count} ${hours ? 'giờ' : 'phút'}`;
}

function englishEmail(purpose: TokenPurpose, link: string, lifetime: string): { subject: string; text: string } {
  const limit = `The link works for up to ${lifetime} and can be used only once. `;
  if (purpose === 'verify_email') {
    return {
      subject: 'Freeva — Verify your email',
      text:
        `Verify the email address of your Freeva account:\n\n${link}\n\n` +
        limit +
        'If you did not sign up for Freeva, ignore this email.',
    };
  }
  if (purpose === 'delete_account') {
    return {
      subject: 'Freeva — Confirm account deletion',
      text:
        `You asked to delete your Freeva account. Open this link to confirm:\n\n${link}\n\n` +
        limit +
        'Once the account is deleted, its data cannot be recovered. ' +
        'If you did not ask for this, ignore this email — your account stays as it is.',
    };
  }
  return {
    subject: 'Freeva — Reset your password',
    text:
      `Reset your Freeva password:\n\n${link}\n\n` +
      'Open the link on a phone that has Freeva installed. ' +
      limit +
      'Resetting the password signs out every device. ' +
      'If you did not ask for this, ignore this email — your password does not change.',
  };
}

/** Subject and plain-text body for an auth email, in the account language. Never includes the bare token. */
export function buildAuthEmail(
  settings: AppLinkSettings,
  purpose: TokenPurpose,
  token: string,
  locale = 'vi',
): { subject: string; text: string } {
  const link = buildAuthLink(settings, purpose, token, locale);
  const lifetime = lifetimeLabel(TOKEN_TTL_MINUTES[purpose], locale === 'en');
  if (locale === 'en') return englishEmail(purpose, link, lifetime);
  if (purpose === 'verify_email') {
    return {
      subject: 'Freeva — Xác thực email',
      text:
        `Xác thực email cho tài khoản Freeva của bạn:\n\n${link}\n\n` +
        `Link có hiệu lực tối đa ${lifetime} và chỉ dùng được một lần. ` +
        'Nếu bạn không đăng ký Freeva, hãy bỏ qua email này.',
    };
  }
  if (purpose === 'delete_account') {
    return {
      subject: 'Freeva — Xác nhận xoá tài khoản',
      text:
        `Bạn vừa yêu cầu xoá tài khoản Freeva. Mở link này để xác nhận:\n\n${link}\n\n` +
        `Link có hiệu lực tối đa ${lifetime} và chỉ dùng được một lần. ` +
        'Xoá xong thì toàn bộ dữ liệu không khôi phục được. ' +
        'Nếu bạn không yêu cầu, hãy bỏ qua email này — tài khoản vẫn giữ nguyên.',
    };
  }
  return {
    subject: 'Freeva — Đặt lại mật khẩu',
    text:
      `Đặt lại mật khẩu Freeva:\n\n${link}\n\n` +
      'Hãy mở link trên điện thoại đã cài Freeva. ' +
      `Link có hiệu lực tối đa ${lifetime} và chỉ dùng được một lần. ` +
      'Đặt lại mật khẩu sẽ đăng xuất mọi thiết bị. ' +
      'Nếu bạn không yêu cầu, hãy bỏ qua email này — mật khẩu hiện tại không đổi.',
  };
}
