/**
 * WA-P2-105 / BE-P7-E03: admin session cookie.
 *
 * Pure (no Next imports) so it runs under `node --test`. The cookie carries the session token
 * from POST /api/admin/sessions (email + password), so it is httpOnly (never readable by page
 * JS), SameSite=Strict, Secure in production and lives as long as the API session (8 hours).
 * The token never goes into a URL, a log or Sentry.
 */

export const STAFF_COOKIE = "freeva_admin_staff";

/** 8 hours: one working shift, same as the API session, then sign in again. */
export const STAFF_SESSION_MAX_AGE = 8 * 60 * 60;

export type StaffCookieOptions = {
  httpOnly: true;
  secure: boolean;
  sameSite: "strict";
  path: "/";
  maxAge: number;
};

export function staffCookieOptions(
  env: Record<string, string | undefined> = process.env,
): StaffCookieOptions {
  return {
    httpOnly: true,
    secure: env.NODE_ENV === "production",
    sameSite: "strict",
    path: "/",
    maxAge: STAFF_SESSION_MAX_AGE,
  };
}

/** Same name and path with max-age 0, so the browser drops the cookie. */
export function clearedStaffCookieOptions(
  env: Record<string, string | undefined> = process.env,
): StaffCookieOptions {
  return { ...staffCookieOptions(env), maxAge: 0 };
}

/** The cookie value → a session token the API could accept (64 hex), or null. */
export function normalizeStaffToken(raw: unknown): string | null {
  return typeof raw === "string" && /^[a-f0-9]{64}$/.test(raw) ? raw : null;
}

/**
 * What was typed on the login form → something worth sending, or null (then the form says the
 * email or password is wrong without a network call). Email is trimmed and lower-cased like the API.
 */
export function readSignIn(email: unknown, password: unknown): { email: string; password: string } | null {
  if (typeof email !== "string" || typeof password !== "string") return null;
  const normalized = email.trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+$/.test(normalized) || normalized.length > 254) return null;
  if (password.length === 0 || password.length > 128) return null;
  return { email: normalized, password };
}
