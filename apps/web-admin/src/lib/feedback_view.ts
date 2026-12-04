// WA-P7-E01: how Góp ý (board AdFeedback.dc.html) names kinds and topics, filters, dates and the CSV.
// Pure, runs under `node --test`. Labels match what the app shows the user (app_vi.arb fbKind*/fbTopic*).

export type FeedbackKind = "bug" | "idea" | "praise";
export type FeedbackTopic = "record" | "reports" | "wallets" | "categories" | "appearance" | "other";
export type FeedbackStatus = "open" | "handled" | "all";

export type FeedbackItem = {
  id: string;
  kind: FeedbackKind;
  topic: FeedbackTopic;
  message: string;
  allowReply: boolean;
  appVersion: string;
  createdAt: string;
  handledAt: string | null;
};
export type FeedbackDetail = FeedbackItem & { replyEmail: string | null };
export type FeedbackPage = {
  total: number;
  counts: Record<"all" | FeedbackKind, number>;
  page: number;
  pageSize: number;
  items: FeedbackItem[];
};

/** Board tab labels ("Khen" is shorter than the app's "Lời khen"). */
export const KIND_LABELS: Record<FeedbackKind, string> = { bug: "Lỗi", idea: "Ý tưởng", praise: "Khen" };
export const KIND_TONES = { bug: "danger", idea: "warning", praise: "success" } as const;

export const TOPIC_LABELS: Record<FeedbackTopic, string> = {
  record: "Ghi chi",
  reports: "Báo cáo",
  wallets: "Ví",
  categories: "Danh mục",
  appearance: "Giao diện",
  other: "Khác",
};

export const STATUS_LABELS: Record<FeedbackStatus, string> = { open: "Chưa xử lý", handled: "Đã xử lý", all: "Mọi trạng thái" };

export const kindLabel = (kind: string) => KIND_LABELS[kind as FeedbackKind] ?? kind;
export const topicLabel = (topic: string) => TOPIC_LABELS[topic as FeedbackTopic] ?? topic;

export type FeedbackFilters = { kind?: FeedbackKind; topic?: FeedbackTopic; status: FeedbackStatus; page: number; id?: string };

type Params = Record<string, string | string[] | undefined>;
const first = (value: string | string[] | undefined) => (Array.isArray(value) ? value[0] : value)?.trim() ?? "";
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Reads the page's search params, dropping anything the API would refuse. */
export function parseFeedbackFilters(params: Params): FeedbackFilters {
  const kind = first(params.kind);
  const topic = first(params.topic);
  const status = first(params.status);
  const page = Number(first(params.page));
  const id = first(params.id);
  return {
    kind: kind in KIND_LABELS ? (kind as FeedbackKind) : undefined,
    topic: topic in TOPIC_LABELS ? (topic as FeedbackTopic) : undefined,
    status: status in STATUS_LABELS ? (status as FeedbackStatus) : "open",
    page: Number.isInteger(page) && page >= 1 ? page : 1,
    id: UUID.test(id) ? id.toLowerCase() : undefined,
  };
}

/** Query string for the API and the page's links. Defaults are left out; `id` only when asked. */
export function feedbackQuery(filters: FeedbackFilters, extra: Record<string, string | number | undefined> = {}): string {
  const query = new URLSearchParams();
  if (filters.kind) query.set("kind", filters.kind);
  if (filters.topic) query.set("topic", filters.topic);
  if (filters.status !== "open") query.set("status", filters.status);
  if (filters.page !== 1) query.set("page", String(filters.page));
  for (const [key, value] of Object.entries(extra)) if (value !== undefined) query.set(key, String(value));
  return query.toString();
}

/** "Vừa xong", "12 phút trước", "3 giờ trước", then "Hôm qua" / "28/11" (AdFeedback "Gửi lúc"). */
export function sentAgo(iso: string, now: Date = new Date()): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const minutes = Math.floor((now.getTime() - date.getTime()) / 60_000);
  if (minutes < 1) return "Vừa xong";
  if (minutes < 60) return `${minutes} phút trước`;
  const day = vnDate(date);
  if (day.key === vnDate(now).key) return `${Math.floor(minutes / 60)} giờ trước`;
  if (day.key === vnDate(new Date(now.getTime() - 86_400_000)).key) return "Hôm qua";
  return day.year === vnDate(now).year ? `${day.day}/${day.month}` : `${day.day}/${day.month}/${day.year}`;
}

/** "30/11 13:48" in Vietnam time (detail "Gửi lúc"). */
export function sentAt(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const p = vnDate(date);
  return `${p.day}/${p.month} ${p.hour}:${p.minute}`;
}

function vnDate(date: Date) {
  const p: Record<string, string> = {};
  for (const part of new Intl.DateTimeFormat("en-GB", {
    timeZone: "Asia/Ho_Chi_Minh",
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date)) {
    p[part.type] = part.value;
  }
  return { day: p.day, month: p.month, year: p.year, hour: p.hour, minute: p.minute, key: `${p.year}-${p.month}-${p.day}` };
}

/** "1.0.0+12" → "1.0.0 (12)"; anything else as sent. */
export function appVersionLabel(version: string): string {
  const match = /^([^+]+)\+(\d+)$/.exec(version);
  return match ? `${match[1]} (${match[2]})` : version;
}

/** "lan.nguyen@gmail.com" → "lan.ng•••@gmail.com": enough to recognise, not to copy off a screen share. */
export function maskEmail(email: string): string {
  const at = email.lastIndexOf("@");
  if (at < 1) return "•••";
  const local = email.slice(0, at);
  const keep = Math.min(6, Math.max(1, local.length - 3));
  return `${local.slice(0, keep)}•••${email.slice(at)}`;
}

/** mailto: for "Trả lời qua email". */
export function replyHref(email: string): string {
  return `mailto:${encodeURIComponent(email).replace(/%40/g, "@")}?subject=${encodeURIComponent("Freeva: về góp ý của bạn")}`;
}

function csvCell(value: string): string {
  const safe = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
  return `"${safe.replace(/"/g, '""')}"`;
}

/** CSV for "Xuất CSV": no email or user id, ISO times. */
export function feedbackCsv(items: FeedbackItem[]): string {
  const header = ["Gửi lúc (UTC)", "Loại", "Chủ đề", "Nội dung", "Muốn được trả lời", "Phiên bản app", "Đã xử lý lúc (UTC)", "Mã góp ý"];
  const rows = items.map((item) => [
    item.createdAt,
    kindLabel(item.kind),
    topicLabel(item.topic),
    item.message,
    item.allowReply ? "Có" : "Không",
    item.appVersion,
    item.handledAt ?? "",
    item.id,
  ]);
  return "﻿" + [header, ...rows].map((row) => row.map(csvCell).join(",")).join("\r\n") + "\r\n";
}
