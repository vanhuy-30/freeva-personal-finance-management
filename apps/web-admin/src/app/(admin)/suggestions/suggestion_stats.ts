// WA-P2-105 · board AdSuggest.dc.html on top of GET /api/admin/category-suggestions/stats (BE-P5-E03).
// Pure so it runs under `node --test`. The API counts accepted / corrected suggestions per UTC day,
// surface and source; everything on the screen is derived from those counts, nothing else.

export type SuggestSurface = "entry" | "import";
export type SuggestSource = "remembered" | "history" | "common";

export type SuggestionStats = {
  from: string;
  to: string;
  accepted: number;
  corrected: number;
  acceptRatePercent: number | null;
  rows: { day: string; surface: SuggestSurface; source: SuggestSource; accepted: number; corrected: number }[];
};

export const RANGE_DAYS = [7, 14, 30, 90] as const;
export type RangeDays = (typeof RANGE_DAYS)[number];

export function parseRangeDays(raw: unknown): RangeDays {
  const value = Number(raw);
  return (RANGE_DAYS as readonly number[]).includes(value) ? (value as RangeDays) : 14;
}

function isoDay(date: Date): string {
  return date.toISOString().slice(0, 10);
}

/** Current and previous window of `days` UTC days, both inclusive, ending today (UTC, like the API). */
export function statsRanges(days: number, now: Date = new Date()) {
  const day = 86_400_000;
  const today = Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate());
  const from = today - (days - 1) * day;
  return {
    current: { from: isoDay(new Date(from)), to: isoDay(new Date(today)) },
    previous: { from: isoDay(new Date(from - days * day)), to: isoDay(new Date(from - day)) },
  };
}

/** accepted / (accepted + corrected) in whole percent; null when nothing was counted. */
export function ratePercent(accepted: number, corrected: number): number | null {
  const total = accepted + corrected;
  return total ? Math.round((accepted * 100) / total) : null;
}

export const SURFACE_LABELS: Record<SuggestSurface, string> = { entry: "Ghi chi", import: "Nhập CSV" };
export const SOURCE_LABELS: Record<SuggestSource, string> = {
  remembered: "Cửa hàng đã nhớ",
  history: "Lịch sử của người dùng",
  common: "Danh sách chung",
};

const SURFACES: SuggestSurface[] = ["entry", "import"];
const SOURCES: SuggestSource[] = ["remembered", "history", "common"];

export type GroupRow = { surface: SuggestSurface; source: SuggestSource; shown: number; acceptPercent: number; correctPercent: number };

/** Board table "Theo màn và nguồn": one row per surface × source that has counts. */
export function byGroup(stats: SuggestionStats): GroupRow[] {
  const out: GroupRow[] = [];
  for (const surface of SURFACES) {
    for (const source of SOURCES) {
      let accepted = 0;
      let corrected = 0;
      for (const row of stats.rows) {
        if (row.surface === surface && row.source === source) {
          accepted += row.accepted;
          corrected += row.corrected;
        }
      }
      const rate = ratePercent(accepted, corrected);
      if (rate !== null) out.push({ surface, source, shown: accepted + corrected, acceptPercent: rate, correctPercent: 100 - rate });
    }
  }
  return out;
}

/** Accept rate of one source across surfaces (board card "Cửa hàng đã nhớ"). */
export function sourceRate(stats: SuggestionStats, source: SuggestSource): number | null {
  let accepted = 0;
  let corrected = 0;
  for (const row of stats.rows) {
    if (row.source === source) {
      accepted += row.accepted;
      corrected += row.corrected;
    }
  }
  return ratePercent(accepted, corrected);
}

/** Daily accept rate from `from` to `to`, null on days without counts. */
export function dailyRates(stats: SuggestionStats): { day: string; rate: number | null }[] {
  const totals = new Map<string, { accepted: number; corrected: number }>();
  for (const row of stats.rows) {
    const total = totals.get(row.day) ?? { accepted: 0, corrected: 0 };
    total.accepted += row.accepted;
    total.corrected += row.corrected;
    totals.set(row.day, total);
  }
  const out: { day: string; rate: number | null }[] = [];
  const end = Date.parse(`${stats.to}T00:00:00Z`);
  for (let t = Date.parse(`${stats.from}T00:00:00Z`); t <= end; t += 86_400_000) {
    const day = isoDay(new Date(t));
    const total = totals.get(day);
    out.push({ day, rate: total ? ratePercent(total.accepted, total.corrected) : null });
  }
  return out;
}

/**
 * SVG paths for the board's line chart (viewBox 0 0 520 100). Like the board, the chart is zoomed
 * on the band the rates live in: the bottom is the lowest rate rounded down to 10 points (minus 10),
 * the top (y = 10) is 100%. Days without counts break the line; the area is drawn under each run.
 */
export function chartPaths(points: { rate: number | null }[]): { line: string; area: string } {
  const width = 520;
  const step = points.length > 1 ? width / (points.length - 1) : 0;
  const rates = points.flatMap((point) => (point.rate === null ? [] : [point.rate]));
  const low = rates.length ? Math.max(0, Math.floor(Math.min(...rates) / 10) * 10 - 10) : 0;
  const y = (rate: number) => Math.round((95 - ((rate - low) / (100 - low)) * 85) * 10) / 10;
  const runs: { x: number; y: number }[][] = [];
  let run: { x: number; y: number }[] = [];
  points.forEach((point, index) => {
    if (point.rate === null) {
      if (run.length) runs.push(run);
      run = [];
      return;
    }
    run.push({ x: Math.round(index * step * 10) / 10, y: y(point.rate) });
  });
  if (run.length) runs.push(run);

  const line = runs
    .map((r) => (r.length === 1 ? [r[0], { x: r[0].x + 0.1, y: r[0].y }] : r))
    .map((r) => r.map((p, i) => `${i === 0 ? "M" : "L"} ${p.x} ${p.y}`).join(" "))
    .join(" ");
  const area = runs
    .filter((r) => r.length > 1)
    .map((r) => `${r.map((p, i) => `${i === 0 ? "M" : "L"} ${p.x} ${p.y}`).join(" ")} L ${r[r.length - 1].x} 100 L ${r[0].x} 100 Z`)
    .join(" ");
  return { line, area };
}

/** "+3 điểm so với kỳ trước" for the accept-rate card. */
export function rateDelta(current: number | null, previous: number | null): { text: string; tone: "secondary" | "success" | "danger" } {
  if (current === null || previous === null) return { text: "Chưa có kỳ trước để so", tone: "secondary" };
  const diff = current - previous;
  if (diff === 0) return { text: "Bằng kỳ trước", tone: "secondary" };
  return diff > 0
    ? { text: `+${diff} điểm so với kỳ trước`, tone: "success" }
    : { text: `−${Math.abs(diff)} điểm so với kỳ trước`, tone: "danger" };
}
