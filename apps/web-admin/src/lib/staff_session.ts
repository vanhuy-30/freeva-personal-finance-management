/**
 * WA-P2-105: staff session cookie for the admin.
 *
 * Pure (no Next imports) so it runs under `node --test`. The cookie carries the shared staff
 * token, so it is httpOnly (never readable by page JS), SameSite=Strict, Secure in production
 * and short-lived. The token never goes into a URL, a log or Sentry.
 */

export const STAFF_COOKIE = "freeva_admin_staff";

/** 8 hours: one working shift, then sign in again. */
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

/**
 * What staff typed → a token worth sending to the API, or null.
 * The API requires at least 32 characters; anything outside visible ASCII could not go in an
 * Authorization header anyway, so it is rejected without a network call.
 */
export function normalizeStaffToken(raw: unknown): string | null {
  if (typeof raw !== "string") return null;
  const token = raw.trim();
  if (token.length < 32 || token.length > 512) return null;
  if (!/^[\x21-\x7e]+$/.test(token)) return null;
  return token;
}
