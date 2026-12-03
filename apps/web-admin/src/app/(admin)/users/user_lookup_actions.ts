"use server";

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
};

export type UserLookupState =
  | { status: "idle" }
  | { status: "success"; user: UserAccountSummary }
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
  try {
    if (response.ok) {
      return {
        status: "success",
        user: (await response.json()) as UserAccountSummary,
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
