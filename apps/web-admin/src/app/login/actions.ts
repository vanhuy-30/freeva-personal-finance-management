"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { apiBase } from "../../lib/api_base";
import { endStaffSession, staffFetch } from "../../lib/staff_api";
import { STAFF_COOKIE, normalizeStaffToken, readSignIn, staffCookieOptions } from "../../lib/staff_session";

// BE-P7-E03: sign in with the admin account's email and password. POST /api/admin/sessions checks
// them (and writes the attempt to the audit log), then returns a session token that is kept only in
// an httpOnly cookie; it is never returned to the page, logged or put in a URL. The password is
// sent once and never stored here.

export type SignInState = { status: "idle"; email?: string } | { status: "error"; message: string; email: string };

const WRONG = "Email hoặc mật khẩu không đúng.";

export async function signIn(_previous: SignInState, formData: FormData): Promise<SignInState> {
  const typedEmail = typeof formData.get("email") === "string" ? String(formData.get("email")) : "";
  const input = readSignIn(formData.get("email"), formData.get("password"));
  if (!input) return { status: "error", message: WRONG, email: typedEmail };

  let response: Response;
  try {
    response = await fetch(`${apiBase()}/api/admin/sessions`, {
      method: "POST",
      cache: "no-store",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(input),
    });
  } catch {
    return { status: "error", message: "Không kết nối được máy chủ. Thử lại sau nhé.", email: typedEmail };
  }

  if (response.status === 400 || response.status === 401) return { status: "error", message: WRONG, email: typedEmail };
  if (response.status === 429) {
    return { status: "error", message: "Thử sai quá nhiều lần. Chờ 15 phút rồi thử lại nhé.", email: typedEmail };
  }
  const token =
    response.status === 201 ? normalizeStaffToken(((await response.json().catch(() => null)) as { token?: unknown } | null)?.token) : null;
  if (!token) return { status: "error", message: "Máy chủ chưa sẵn sàng. Thử lại sau nhé.", email: typedEmail };

  const store = await cookies();
  store.set(STAFF_COOKIE, token, staffCookieOptions());
  redirect("/");
}

/** Ends the session on the API too, so the token stops working even if it was copied. */
export async function signOut(): Promise<void> {
  await staffFetch("/api/admin/sessions/current", { method: "DELETE" });
  await endStaffSession();
}
