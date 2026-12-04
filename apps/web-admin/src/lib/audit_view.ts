// WA-P7-E01: how Nhật ký (board AdAudit.dc.html) names events, people and results.
// Pure, runs under `node --test`. Rows only carry ids and event keys, never user content.

export type AuditActorType = "staff" | "user" | "system";
export type AuditOutcome = "success" | "failure" | "denied";

export type AuditEvent = {
  id: string;
  occurredAt: string;
  actorType: AuditActorType;
  actorId: string | null;
  action: string;
  targetType: string;
  targetId: string | null;
  outcome: AuditOutcome;
};

export type AuditPage = { total: number; page: number; pageSize: number; items: AuditEvent[] };

/** Event keys staff can filter by, in the order the menu shows them. */
export const ACTION_LABELS: Record<string, string> = {
  "staff.sign_in": "Đăng nhập quản trị",
  "staff.sign_out": "Đăng xuất quản trị",
  "staff.account_create": "Tạo tài khoản quản trị",
  "staff.account_reset": "Đổi mật khẩu quản trị",
  "staff.user_lookup": "Tra cứu người dùng",
  "staff.user_sign_out_all": "Đăng xuất mọi thiết bị",
  "staff.user_lock": "Khoá tài khoản",
  "staff.user_unlock": "Mở khoá tài khoản",
  "staff.app_config_update": "Sửa cấu hình",
  "staff.feedback_view": "Xem email người góp ý",
  "staff.feedback_handle": "Đánh dấu góp ý đã xử lý",
  "staff.feedback_reopen": "Chuyển góp ý về chưa xử lý",
  "staff.faq_create": "Thêm câu hỏi thường gặp",
  "staff.faq_update": "Sửa câu hỏi thường gặp",
  "staff.faq_delete": "Xoá câu hỏi thường gặp",
  "staff.faq_reorder": "Đổi thứ tự câu hỏi thường gặp",
  "user.data_export": "Người dùng xuất dữ liệu",
  "user.transactions_export": "Người dùng xuất CSV giao dịch",
  "user.account_delete": "Người dùng xoá tài khoản",
  "auth.register": "Tạo tài khoản",
  "auth.oauth_register": "Tạo tài khoản bằng Google/Apple",
  "auth.login": "Đăng nhập",
  "auth.oauth_login": "Đăng nhập bằng Google/Apple",
  "auth.change_password": "Đổi mật khẩu",
  "auth.revoke_session": "Đăng xuất một thiết bị",
  "auth.revoke_all_sessions": "Người dùng đăng xuất mọi thiết bị",
  "auth.verify_email": "Xác nhận email",
  "auth.reset_password": "Đặt lại mật khẩu",
  "transaction_import.create": "Nhập CSV",
  "transaction_import.undo": "Hoàn tác nhập CSV",
  "goal.create": "Tạo mục tiêu",
  "goal.adjust": "Điều chỉnh mục tiêu",
  "loan.create": "Tạo khoản vay",
  "loan.adjust": "Điều chỉnh khoản vay",
  "investment.create": "Tạo khoản đầu tư",
  "personal_debt.create": "Tạo khoản cho mượn / đi mượn",
};

export const ACTOR_LABELS: Record<AuditActorType, string> = {
  staff: "Quản trị viên",
  user: "Người dùng",
  system: "Hệ thống",
};

export const DAY_OPTIONS = [1, 7, 30, 90] as const;

export function actionLabel(action: string): string {
  return ACTION_LABELS[action] ?? action;
}

export function outcomeLabel(event: Pick<AuditEvent, "action" | "outcome">): { text: string; tone: "success" | "neutral" | "danger" } {
  if (event.outcome === "success") return { text: "Thành công", tone: "success" };
  if (event.action === "staff.user_lookup") return { text: "Không tìm thấy", tone: "neutral" };
  if (event.outcome === "denied") return { text: "Bị từ chối", tone: "danger" };
  return { text: "Không thành công", tone: "danger" };
}

/** "8f3c2a1e-7b44-…-2e6f0b9d1c37" → "8f3c2a1e…1c37"; null → "—". */
export function shortId(id: string | null): string {
  if (!id) return "—";
  return id.length > 13 ? `${id.slice(0, 8)}…${id.slice(-4)}` : id;
}

export type AuditFilters = {
  actorType?: AuditActorType;
  action?: string;
  q?: string;
  days: number;
  page: number;
};

type Params = Record<string, string | string[] | undefined>;

const first = (value: string | string[] | undefined) => (Array.isArray(value) ? value[0] : value)?.trim() ?? "";

/** Reads the page's search params, dropping anything the API would refuse. */
export function parseAuditFilters(params: Params): AuditFilters {
  const actor = first(params.actorType);
  const action = first(params.action);
  const q = first(params.q).slice(0, 100);
  const days = Number(first(params.days));
  const page = Number(first(params.page));
  return {
    actorType: actor in ACTOR_LABELS ? (actor as AuditActorType) : undefined,
    action: /^[a-z_]+(\.[a-z_]+)*$/.test(action) ? action : undefined,
    q: q || undefined,
    days: (DAY_OPTIONS as readonly number[]).includes(days) ? days : 7,
    page: Number.isInteger(page) && page >= 1 ? page : 1,
  };
}

/** Query string for the API and for the page's own links. Defaults are left out. */
export function auditQuery(filters: AuditFilters, extra: Record<string, string | number> = {}): string {
  const query = new URLSearchParams();
  if (filters.actorType) query.set("actorType", filters.actorType);
  if (filters.action) query.set("action", filters.action);
  if (filters.q) query.set("q", filters.q);
  if (filters.days !== 7) query.set("days", String(filters.days));
  if (filters.page !== 1) query.set("page", String(filters.page));
  for (const [key, value] of Object.entries(extra)) query.set(key, String(value));
  return query.toString();
}

const ZONE = "Asia/Ho_Chi_Minh";

/** "30/11 14:02:11" in Vietnam time (AdAudit "Thời gian"). */
export function auditTime(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const p: Record<string, string> = {};
  for (const part of new Intl.DateTimeFormat("en-GB", {
    timeZone: ZONE,
    day: "2-digit",
    month: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date)) {
    p[part.type] = part.value;
  }
  return `${p.day}/${p.month} ${p.hour}:${p.minute}:${p.second}`;
}

function csvCell(value: string): string {
  // Quote everything; a leading = + - @ would run as a formula in a spreadsheet.
  const safe = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
  return `"${safe.replace(/"/g, '""')}"`;
}

/** CSV for "Xuất CSV": full ids and ISO times so the file can be checked against the database. */
export function auditCsv(events: AuditEvent[]): string {
  const header = ["Thời gian (UTC)", "Người thực hiện", "Mã người thực hiện", "Sự kiện", "Khoá sự kiện", "Loại đối tượng", "Mã đối tượng", "Kết quả"];
  const rows = events.map((event) => [
    event.occurredAt,
    ACTOR_LABELS[event.actorType] ?? event.actorType,
    event.actorId ?? "",
    actionLabel(event.action),
    event.action,
    event.targetType,
    event.targetId ?? "",
    outcomeLabel(event).text,
  ]);
  // BOM so Excel opens the Vietnamese text as UTF-8.
  return "﻿" + [header, ...rows].map((row) => row.map(csvCell).join(",")).join("\r\n") + "\r\n";
}
