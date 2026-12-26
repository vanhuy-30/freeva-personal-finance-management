import { ConfigService } from '@nestjs/config';
import { renderEmail, type EmailContent, type RenderedEmail } from '../mail/domain/email-layout';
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

type Copy = Omit<EmailContent, 'locale' | 'action'> & { subject: string; button: string };

function viCopy(purpose: TokenPurpose, lifetime: string): Copy {
  const limit = `Link có hiệu lực tối đa ${lifetime} và chỉ dùng được một lần.`;
  if (purpose === 'verify_email') {
    return {
      subject: 'Freeva — Xác thực email',
      heading: 'Xác thực email của bạn',
      paragraphs: ['Cảm ơn bạn đã đăng ký Freeva. Hãy xác thực email để hoàn tất tài khoản.'],
      button: 'Xác thực email',
      notes: [limit, 'Nếu bạn không đăng ký Freeva, hãy bỏ qua email này.'],
    };
  }
  if (purpose === 'delete_account') {
    return {
      subject: 'Freeva — Xác nhận xoá tài khoản',
      heading: 'Xác nhận xoá tài khoản',
      paragraphs: [
        'Bạn vừa yêu cầu xoá tài khoản Freeva. Sau khi xác nhận, toàn bộ dữ liệu sẽ bị xoá và không khôi phục được.',
      ],
      button: 'Xác nhận xoá',
      notes: [limit, 'Nếu bạn không yêu cầu, hãy bỏ qua email này. Tài khoản vẫn giữ nguyên.'],
    };
  }
  return {
    subject: 'Freeva — Đặt lại mật khẩu',
    heading: 'Đặt lại mật khẩu',
    paragraphs: [
      'Chúng tôi nhận được yêu cầu đặt lại mật khẩu cho tài khoản Freeva của bạn.',
      'Hãy mở email này trên điện thoại đã cài Freeva rồi bấm nút bên dưới.',
    ],
    button: 'Đặt lại mật khẩu',
    notes: [
      `${limit} Đặt lại mật khẩu sẽ đăng xuất mọi thiết bị.`,
      'Nếu bạn không yêu cầu, hãy bỏ qua email này. Mật khẩu hiện tại không đổi.',
    ],
  };
}

function enCopy(purpose: TokenPurpose, lifetime: string): Copy {
  const limit = `The link works for up to ${lifetime} and can be used only once.`;
  if (purpose === 'verify_email') {
    return {
      subject: 'Freeva — Verify your email',
      heading: 'Verify your email',
      paragraphs: ['Thanks for signing up for Freeva. Verify your email to finish setting up your account.'],
      button: 'Verify email',
      notes: [limit, 'If you did not sign up for Freeva, ignore this email.'],
    };
  }
  if (purpose === 'delete_account') {
    return {
      subject: 'Freeva — Confirm account deletion',
      heading: 'Confirm account deletion',
      paragraphs: [
        'You asked to delete your Freeva account. Once you confirm, all your data is deleted and cannot be recovered.',
      ],
      button: 'Confirm deletion',
      notes: [limit, 'If you did not ask for this, ignore this email. Your account stays as it is.'],
    };
  }
  return {
    subject: 'Freeva — Reset your password',
    heading: 'Reset your password',
    paragraphs: [
      'We received a request to reset the password of your Freeva account.',
      'Open this email on a phone that has Freeva installed, then tap the button below.',
    ],
    button: 'Reset password',
    notes: [
      `${limit} Resetting the password signs out every device.`,
      'If you did not ask for this, ignore this email. Your password does not change.',
    ],
  };
}

/** Subject and body for an auth email, in the account language. The token only ever appears inside the link. */
export function buildAuthEmail(
  settings: AppLinkSettings,
  purpose: TokenPurpose,
  token: string,
  locale = 'vi',
): RenderedEmail & { subject: string } {
  const language = locale === 'en' ? 'en' : 'vi';
  const lifetime = lifetimeLabel(TOKEN_TTL_MINUTES[purpose], language === 'en');
  const { subject, button, ...copy } = (language === 'en' ? enCopy : viCopy)(purpose, lifetime);
  const url = buildAuthLink(settings, purpose, token, language);
  return {
    subject,
    ...renderEmail({ ...copy, locale: language, action: { label: button, url, danger: purpose === 'delete_account' } }),
  };
}
