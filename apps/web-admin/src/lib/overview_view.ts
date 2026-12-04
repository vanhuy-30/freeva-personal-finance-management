// WA-P7-E01: how Tổng quan (board AdHome.dc.html) prints its counts, chart and config changes.
// Pure, runs under `node --test`. Everything here is a count; no user is named.

export type Overview = {
  generatedAt: string;
  users: { total: number; newLast7Days: number; activeLast30Days: number };
  transactions: { today: number; yesterday: number };
  newUsersPerDay: { date: string; count: number }[];
  recentConfigChanges: ConfigChange[];
};
export type ConfigChange = { kind: "flag" | "value"; key: string; before: unknown; after: unknown; occurredAt: string };
export type Tone = "success" | "danger" | "secondary";

export const OVERVIEW_DAYS = [7, 30, 90] as const;

export function parseOverviewDays(value: string | string[] | undefined): number {
  const days = Number(Array.isArray(value) ? value[0] : value);
  return (OVERVIEW_DAYS as readonly number[]).includes(days) ? days : 30;
}

const group = (n: number) => String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ".");

/** "+312 so với tuần trước": users who joined in the last 7 days. */
export function newUsersCaption(newLast7Days: number): { text: string; tone: Tone } {
  if (newLast7Days === 0) return { text: "Chưa có ai mới trong tuần", tone: "secondary" };
  return { text: `+${group(newLast7Days)} so với tuần trước`, tone: "success" };
}

/** "63% tổng người dùng". */
export function activeCaption(active: number, total: number): string {
  if (total === 0) return "Chưa có người dùng";
  return `${Math.round((active / total) * 100)}% tổng người dùng`;
}

/** "+6,1% so với hôm qua" / "−3,0% so với hôm qua". */
export function transactionsCaption(today: number, yesterday: number): { text: string; tone: Tone } {
  if (yesterday === 0) return today === 0 ? { text: "Hôm qua cũng chưa có", tone: "secondary" } : { text: "Hôm qua chưa có", tone: "secondary" };
  const change = ((today - yesterday) / yesterday) * 100;
  if (Math.abs(change) < 0.05) return { text: "Bằng hôm qua", tone: "secondary" };
  const text = `${change > 0 ? "+" : "−"}${Math.abs(change).toFixed(1).replace(".", ",")}% so với hôm qua`;
  return { text, tone: change > 0 ? "success" : "danger" };
}

/** Bar heights (0–100) and which bars are the last 7 days (drawn solid on the board). */
export function chartBars(points: { date: string; count: number }[]): { date: string; count: number; height: number; recent: boolean; today: boolean }[] {
  const max = Math.max(1, ...points.map((p) => p.count));
  return points.map((point, i) => ({
    ...point,
    height: point.count === 0 ? 0 : Math.max(3, Math.round((point.count / max) * 100)),
    recent: i >= points.length - 7,
    today: i === points.length - 1,
  }));
}

/** Five "dd/mm" ticks spread across the window, first and last included. */
export function chartTicks(points: { date: string }[]): string[] {
  if (points.length === 0) return [];
  const label = (date: string) => `${date.slice(8, 10)}/${date.slice(5, 7)}`;
  const n = Math.min(5, points.length);
  if (n === 1) return [label(points[0].date)];
  return Array.from({ length: n }, (_, i) => label(points[Math.round((i * (points.length - 1)) / (n - 1))].date));
}

export type FlagState = { enabled: boolean; percentage: number; userIds: string[] };
export type ChangeNames = {
  /** Short name of a config value ("Mốc báo mặc định"). */
  valueName: (key: string) => string;
  /** Readable value; null = back to the default. */
  valueText: (key: string, value: unknown) => string;
  flagName: (key: string) => string;
  /** Who gets the feature ("Tắt", "50% người dùng"); null = never set (off). */
  flagAudience: (state: FlagState | null) => string;
};

const isFlag = (value: unknown): value is FlagState =>
  typeof value === "object" && value !== null && typeof (value as FlagState).enabled === "boolean";

/** "Đổi Mốc báo mặc định" / "80, 100 → 70, 90, 100. Hôm qua 21:14" (AdHome "Thay đổi cấu hình gần đây"). */
export function configChangeLine(change: ConfigChange, names: ChangeNames, now: Date = new Date()): { title: string; detail: string } {
  const when = changeTime(change.occurredAt, now);
  if (change.kind === "flag") {
    const before = isFlag(change.before) ? change.before : null;
    const after = isFlag(change.after) ? change.after : null;
    const name = names.flagName(change.key);
    const wasOn = before?.enabled ?? false;
    const on = after?.enabled ?? false;
    const title = !wasOn && on ? `Bật cờ ${name}` : wasOn && !on ? `Tắt cờ ${name}` : `Đổi cờ ${name}`;
    return { title, detail: `${names.flagAudience(before)} → ${names.flagAudience(after)}. ${when}` };
  }
  const title = change.after === null ? `Đặt lại ${names.valueName(change.key)}` : `Đổi ${names.valueName(change.key)}`;
  return { title, detail: `${names.valueText(change.key, change.before)} → ${names.valueText(change.key, change.after)}. ${when}` };
}

/** "Hôm nay 09:12", "Hôm qua 21:14", "28/11 10:02" in Vietnam time. */
export function changeTime(iso: string, now: Date = new Date()): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const p = vn(date);
  const time = `${p.hour}:${p.minute}`;
  if (p.key === vn(now).key) return `Hôm nay ${time}`;
  if (p.key === vn(new Date(now.getTime() - 86_400_000)).key) return `Hôm qua ${time}`;
  return p.year === vn(now).year ? `${p.day}/${p.month} ${time}` : `${p.day}/${p.month}/${p.year} ${time}`;
}

function vn(date: Date) {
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
  return { ...p, key: `${p.year}-${p.month}-${p.day}` } as { day: string; month: string; year: string; hour: string; minute: string; key: string };
}

function csvCell(value: string): string {
  return `"${value.replace(/"/g, '""')}"`;
}

/** CSV for "Xuất CSV": the counts and one row per day of the chart. */
export function overviewCsv(overview: Overview): string {
  const rows: string[][] = [
    ["Số liệu", "Giá trị"],
    ["Tổng người dùng", String(overview.users.total)],
    ["Người dùng mới 7 ngày", String(overview.users.newLast7Days)],
    ["Hoạt động 30 ngày", String(overview.users.activeLast30Days)],
    ["Giao dịch ghi hôm nay", String(overview.transactions.today)],
    ["Giao dịch ghi hôm qua", String(overview.transactions.yesterday)],
    ["Lấy lúc (UTC)", overview.generatedAt],
    [],
    ["Ngày", "Người dùng mới"],
    ...overview.newUsersPerDay.map((d) => [d.date, String(d.count)]),
  ];
  return "﻿" + rows.map((row) => row.map(csvCell).join(",")).join("\r\n") + "\r\n";
}
