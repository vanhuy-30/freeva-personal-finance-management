"use server";

import { endStaffSession, staffFetch } from "../../../lib/staff_api";
import type { ConfigDefinition, ConfigValue, FlagInput } from "./app_config_format";

// WA-P5-001: staff calls to the BE-P5-E08 admin API. WA-P2-105: the staff token comes from the
// httpOnly session cookie (see lib/staff_api.ts); nothing is stored or logged here.

export type LastChange = { updatedAt: string; updatedBy: string } | null;

export type AdminFlag = {
  key: string;
  description: string;
  enabled: boolean;
  userIds: string[];
  percentage: number;
  version: number;
  lastChange: LastChange;
};

export type AdminConfigEntry = {
  key: string;
  definition: ConfigDefinition;
  value: ConfigValue;
  isDefault: boolean;
  version: number;
  lastChange: LastChange;
};

export type AdminAppConfig = { version: number; flags: AdminFlag[]; config: AdminConfigEntry[] };

export type AdminResult =
  | { status: "ok"; data: AdminAppConfig }
  | { status: "error"; code: string; message: string; reason?: string };

async function call(method: string, path: string, body?: unknown): Promise<AdminResult> {
  const response = await staffFetch(`/api/admin/app-config${path}`, {
    method,
    headers: body === undefined ? {} : { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response) return { status: "error", code: "NETWORK", message: "Không kết nối được máy chủ. Thử lại sau nhé." };
  // The token was rotated or is wrong: sign out instead of failing every save.
  if (response.status === 401) await endStaffSession();
  const payload: unknown = await response.json().catch(() => null);
  if (response.ok) return { status: "ok", data: payload as AdminAppConfig };
  const error = (payload as { error?: { code?: string; details?: { reason?: string }[] } } | null)?.error;
  const code = error?.code ?? "UNKNOWN";
  return { status: "error", code, message: messageFor(response.status, code), reason: error?.details?.[0]?.reason };
}

function messageFor(status: number, code: string): string {
  if (code === "CONFIG_CONFLICT") return "Khóa này vừa được người khác sửa. Tải lại trang rồi sửa lại.";
  if (code === "CONFIG_VALUE_INVALID") return "Giá trị không hợp với khóa này.";
  if (code === "CONFIG_KEY_UNKNOWN") return "Khóa không còn tồn tại trên máy chủ.";
  if (code === "CONFIG_KEY_READONLY") return "Khóa này chỉ xem, không sửa được.";
  if (status === 503) return "Máy chủ chưa sẵn sàng. Thử lại sau nhé.";
  if (status === 400) return "Dữ liệu gửi lên không hợp lệ.";
  return "Thao tác thất bại. Thử lại nhé.";
}

export async function saveFlag(key: string, input: FlagInput, version: number): Promise<AdminResult> {
  return call("PUT", `/flags/${encodeURIComponent(key)}`, { ...input, version });
}

export async function saveConfigValue(key: string, value: ConfigValue, version: number): Promise<AdminResult> {
  return call("PUT", `/values/${encodeURIComponent(key)}`, { value, version });
}

export async function resetConfigValue(key: string, version: number): Promise<AdminResult> {
  return call("DELETE", `/values/${encodeURIComponent(key)}?version=${version}`);
}
