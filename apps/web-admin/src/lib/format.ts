// WA-P2-105: dates and numbers as the W2 boards print them. Pure, runs under `node --test`.
// Staff work in Vietnam, so times are shown in Asia/Ho_Chi_Minh whatever the server's zone.

const ZONE = "Asia/Ho_Chi_Minh";

function parts(date: Date): { day: string; month: string; year: string; hour: string; minute: string } {
  const out: Record<string, string> = {};
  for (const part of new Intl.DateTimeFormat("en-GB", {
    timeZone: ZONE,
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date)) {
    out[part.type] = part.value;
  }
  return { day: out.day, month: out.month, year: out.year, hour: out.hour, minute: out.minute };
}

/** "12/10/2026 08:41" (AdUsers "Tạo tài khoản"). */
export function formatDateTime(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const p = parts(date);
  return `${p.day}/${p.month}/${p.year} ${p.hour}:${p.minute}`;
}

/** "Hôm nay", "Hôm qua", "11/11", or "11/11/2025" for another year (AdConfig "Sửa lần cuối"). */
export function relativeDay(iso: string, now: Date = new Date()): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "—";
  const p = parts(date);
  const today = parts(now);
  const yesterday = parts(new Date(now.getTime() - 86_400_000));
  const same = (a: typeof p, b: typeof p) => a.day === b.day && a.month === b.month && a.year === b.year;
  if (same(p, today)) return "Hôm nay";
  if (same(p, yesterday)) return "Hôm qua";
  return p.year === today.year ? `${p.day}/${p.month}` : `${p.day}/${p.month}/${p.year}`;
}

/** 11050 → "11.050". */
export function formatCount(value: number): string {
  return String(Math.trunc(value)).replace(/\B(?=(\d{3})+(?!\d))/g, ".");
}

/** "2026-11-30" → "30/11". */
export function shortDay(day: string): string {
  const [, month, date] = day.split("-");
  return `${date}/${month}`;
}
