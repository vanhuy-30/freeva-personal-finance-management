"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { apiBase } from "../../lib/api_base";
import { endStaffSession } from "../../lib/staff_api";
import { STAFF_COOKIE, normalizeStaffToken, staffCookieOptions } from "../../lib/staff_session";

// WA-P2-105: sign in once with the shared staff token. The token is checked against a cheap admin
// GET, then kept only in an httpOnly cookie; it is never returned to the page, logged or put in a URL.

export type SignInState = { status: "idle" } | { status: "error"; message: string };

export async function signIn(_previous: SignInState, formData: FormData): Promise<SignInState> {
  const token = normalizeStaffToken(formData.get("staffToken"));
  if (!token) return { status: "error", message: "Mã truy cập không đúng." };

  let status: number;
  try {
    const response = await fetch(`${apiBase()}/api/admin/app-config`, {
      method: "GET",
      cache: "no-store",
      headers: { Authorization: `Bearer ${token}` },
    });
    status = response.status;
  } catch {
    return { status: "error", message: "Không kết nối được máy chủ. Thử lại sau nhé." };
  }

  if (status === 401) return { status: "error", message: "Mã truy cập không đúng." };
  if (status !== 200) return { status: "error", message: "Máy chủ chưa sẵn sàng. Thử lại sau nhé." };

  const store = await cookies();
  store.set(STAFF_COOKIE, token, staffCookieOptions());
  redirect("/");
}

export async function signOut(): Promise<void> {
  await endStaffSession();
}
