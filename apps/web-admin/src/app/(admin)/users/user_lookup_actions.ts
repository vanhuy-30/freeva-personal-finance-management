"use server";

import { revalidatePath } from "next/cache";
import { endStaffSession, staffFetch } from "../../../lib/staff_api";

// WA-P0-002 lookup; WA-P2-105: the staff token now comes from the session cookie, not the form.

export type UserAccountSummary = {
  id: string;
  email: string;
  locale: string;
  timezone: string;
  defaultCurrencyCode: string;
  fiscalMonthStartDay: number;
  createdAt: string;
  emailVerifiedAt: string | null;
  lockedAt: string | null;
};

export type UserLookupState =
  | { status: "idle" }
  | { status: "success"; user: UserAccountSummary; at: number }
  | { status: "error"; message: string };

export async function lookupUserAccount(
  _previousState: UserLookupState,
  formData: FormData,
): Promise<UserLookupState> {
  const lookupType = formValue(formData, "lookupType");
  const lookupValue = formValue(formData, "lookupValue");

  if (!lookupValue) {
    return {
      status: "error",
      message: lookupType === "userId" ? "Nhập mã người dùng cần tra cứu." : "Nhập email cần tra cứu.",
    };
  }
  if (lookupType !== "email" && lookupType !== "userId") {
    return {
      status: "error",
      message: "Tiêu chí tra cứu không hợp lệ.",
    };
  }

  const response = await staffFetch("/api/admin/user-lookups", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ [lookupType]: lookupValue }),
  });
  if (!response) {
    return {
      status: "error",
      message: "Không kết nối được máy chủ. Thử lại sau nhé.",
    };
  }
  if (response.status === 401) await endStaffSession();
  // Every lookup is audited, found or not: refresh "Tra cứu gần đây của bạn".
  revalidatePath("/users");
  try {
    if (response.ok) {
      return {
        status: "success",
        user: (await response.json()) as UserAccountSummary,
        at: Date.now(),
      };
    }
    return {
      status: "error",
      message: messageForStatus(response.status),
    };
  } catch {
    return {
      status: "error",
      message: "Tra cứu thất bại. Thử lại nhé.",
    };
  }
}

function formValue(formData: FormData, key: string): string {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}

function messageForStatus(status: number): string {
  switch (status) {
    case 400:
      return "Email hoặc mã chưa đúng định dạng.";
    case 404:
      return "Không tìm thấy tài khoản nào khớp.";
    case 503:
      return "Tra cứu đang tạm dừng vì chưa ghi được nhật ký. Thử lại sau nhé.";
    default:
      return "Tra cứu thất bại. Thử lại nhé.";
  }
}

// WA-P7-E01: support actions. The API records each one in the audit log with the change.

export type UserActionResult = { status: "ok"; user?: UserAccountSummary } | { status: "error"; message: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export async function signOutEverywhere(userId: string): Promise<UserActionResult> {
  return userAction(userId, "sessions", "DELETE");
}

export async function setAccountLocked(userId: string, locked: boolean): Promise<UserActionResult> {
  return userAction(userId, "lock", locked ? "PUT" : "DELETE");
}

async function userAction(userId: string, path: "sessions" | "lock", method: "PUT" | "DELETE"): Promise<UserActionResult> {
  if (!UUID.test(userId)) return { status: "error", message: "Mã người dùng không hợp lệ." };
  const response = await staffFetch(`/api/admin/users/${userId}/${path}`, { method });
  if (!response) return { status: "error", message: "Không kết nối được máy chủ. Thử lại sau nhé." };
  if (response.status === 401) await endStaffSession();
  revalidatePath("/audit");
  if (response.status === 404) return { status: "error", message: "Tài khoản này không còn nữa." };
  if (!response.ok) return { status: "error", message: "Chưa làm được. Thử lại sau nhé." };
  if (response.status === 204) return { status: "ok" };
  try {
    return { status: "ok", user: (await response.json()) as UserAccountSummary };
  } catch {
    return { status: "error", message: "Chưa làm được. Thử lại sau nhé." };
  }
}
