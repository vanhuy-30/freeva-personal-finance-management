import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { apiBase } from "./api_base";
import { STAFF_COOKIE, clearedStaffCookieOptions, normalizeStaffToken } from "./staff_session";

// WA-P2-105: server-only helpers for staff calls. Never import from a client component and never
// add "use server" here: that would turn these into endpoints and could hand the token to the page.

/** Token from the httpOnly session cookie, or null when signed out. */
export async function readStaffToken(): Promise<string | null> {
  const store = await cookies();
  return normalizeStaffToken(store.get(STAFF_COOKIE)?.value);
}

/**
 * Fetch an admin endpoint with the session token. No session → login page.
 * `path` starts with `/api/admin/…`. Network failure → null (never throws, so callers do not
 * wrap it in a try that would also swallow the redirect).
 */
export async function staffFetch(path: string, init: RequestInit = {}): Promise<Response | null> {
  const token = await readStaffToken();
  if (!token) redirect("/login");
  try {
    return await fetch(`${apiBase()}${path}`, {
      ...init,
      cache: "no-store",
      headers: { ...init.headers, Authorization: `Bearer ${token}` },
    });
  } catch {
    return null;
  }
}

/**
 * The API refused the token (rotated or wrong): drop the cookie and go to login.
 * Only callable from a server action (cookies can be changed there, not while rendering).
 */
export async function endStaffSession(): Promise<never> {
  const store = await cookies();
  store.set(STAFF_COOKIE, "", clearedStaffCookieOptions());
  redirect("/login");
}
