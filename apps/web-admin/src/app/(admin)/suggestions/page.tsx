import { redirect } from "next/navigation";
import { formatCount, shortDay } from "../../../lib/format";
import { staffFetch } from "../../../lib/staff_api";
import { CardTitle, GapNote, PageHeader, StatCard } from "../../ui";
import { RangePicker } from "./range_picker";
import {
  SOURCE_LABELS,
  SURFACE_LABELS,
  byGroup,
  chartPaths,
  dailyRates,
  parseRangeDays,
  rateDelta,
  sourceRate,
  statsRanges,
  type SuggestionStats,
} from "./suggestion_stats";

export const metadata = { title: "Gợi ý danh mục · Freeva Admin" };

const TITLE = "Gợi ý danh mục";
const SUBTITLE = "Gợi ý có đúng ý người dùng không.";

type Load = { status: "ok"; stats: SuggestionStats } | { status: "error"; message: string };

async function load(from: string, to: string): Promise<Load> {
  const response = await staffFetch(`/api/admin/category-suggestions/stats?from=${from}&to=${to}`);
  if (!response) return { status: "error", message: "Không kết nối được máy chủ. Thử tải lại trang sau nhé." };
  if (response.status === 401) redirect("/login");
  const body = (await response.json().catch(() => null)) as SuggestionStats | null;
  if (!response.ok || !body) return { status: "error", message: "Máy chủ chưa trả được số liệu. Thử tải lại trang sau nhé." };
  return { status: "ok", stats: body };
}

// WA-P2-105 · board AdSuggest.dc.html. Counts are per day, surface and source; no user data.
export default async function SuggestionsPage({ searchParams }: PageProps<"/suggestions">) {
  const days = parseRangeDays((await searchParams).days);
  const ranges = statsRanges(days);
  const [current, previous] = await Promise.all([
    load(ranges.current.from, ranges.current.to),
    load(ranges.previous.from, ranges.previous.to),
  ]);

  const header = <PageHeader title={TITLE} subtitle={SUBTITLE} actions={<RangePicker days={days} />} />;
  if (current.status === "error") {
    return (
      <>
        {header}
        <GapNote>{current.message}</GapNote>
      </>
    );
  }

  const { stats } = current;
  const shown = stats.accepted + stats.corrected;
  const rate = shown ? Math.round((stats.accepted * 100) / shown) : null;
  const previousRate =
    previous.status === "ok" && previous.stats.accepted + previous.stats.corrected > 0
      ? Math.round((previous.stats.accepted * 100) / (previous.stats.accepted + previous.stats.corrected))
      : null;
  const delta = rateDelta(rate, previousRate);
  const remembered = sourceRate(stats, "remembered");
  const groups = byGroup(stats);
  const daily = dailyRates(stats);
  const paths = chartPaths(daily);
  const labels = [daily[0], daily[Math.floor((daily.length - 1) / 2)], daily[daily.length - 1]];

  return (
    <>
      {header}
      <div className="grid4 grid" style={{ gridTemplateColumns: "repeat(4, minmax(0,1fr))", gap: 16 }}>
        <StatCard label="Lượt gợi ý" value={formatCount(shown)} caption={`${days} ngày qua`} />
        <StatCard label="Dùng gợi ý" value={rate === null ? "—" : `${rate}%`} caption={delta.text} captionTone={delta.tone} />
        <StatCard label="Sửa lại" value={rate === null ? "—" : `${100 - rate}%`} caption="Người dùng đổi sang danh mục khác" />
        <StatCard label="Cửa hàng đã nhớ" value={remembered === null ? "—" : `${remembered}%`} caption="Tỷ lệ dùng gợi ý từ nguồn này" />
      </div>
      <div className="grid2 grid items-start" style={{ gridTemplateColumns: "minmax(0,1.6fr) minmax(0,1fr)", gap: 16 }}>
        <section className="ad-card" style={{ padding: "20px 8px 8px 8px", overflowX: "auto" }}>
          <div style={{ padding: "0 16px" }}>
            <CardTitle>Theo màn và nguồn</CardTitle>
          </div>
          <table className="ad-table">
            <thead>
              <tr>
                <th>Màn</th>
                <th>Nguồn gợi ý</th>
                <th>Lượt gợi ý</th>
                <th>Dùng gợi ý</th>
                <th>Sửa lại</th>
              </tr>
            </thead>
            <tbody>
              {groups.length === 0 ? (
                <tr>
                  <td colSpan={5} style={{ color: "var(--color-text-secondary)" }}>
                    Chưa có lượt gợi ý nào trong {days} ngày qua.
                  </td>
                </tr>
              ) : null}
              {groups.map((group) => (
                <tr key={`${group.surface}:${group.source}`}>
                  <td>{SURFACE_LABELS[group.surface]}</td>
                  <td>{SOURCE_LABELS[group.source]}</td>
                  <td className="num">{formatCount(group.shown)}</td>
                  <td style={{ width: "34%" }}>
                    <div className="flex items-center" style={{ gap: 12 }}>
                      <div
                        className="flex grow overflow-hidden"
                        style={{ height: 10, borderRadius: 999, background: "var(--color-status-danger-bg)" }}
                      >
                        <span style={{ width: `${group.acceptPercent}%`, background: "var(--color-data-1)" }} />
                      </div>
                      <span className="num" style={{ width: 44, textAlign: "right", fontWeight: 600 }}>
                        {group.acceptPercent}%
                      </span>
                    </div>
                  </td>
                  <td className="num" style={{ color: "var(--color-text-secondary)" }}>
                    {group.correctPercent}%
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </section>
        <section className="ad-card">
          <CardTitle>Tỷ lệ dùng gợi ý</CardTitle>
          {paths.line ? (
            <svg viewBox="0 0 520 100" preserveAspectRatio="none" aria-hidden="true" style={{ width: "100%", height: 160, display: "block", overflow: "visible" }}>
              {paths.area ? <path d={paths.area} fill="color-mix(in srgb, var(--color-data-1) 12%, transparent)" /> : null}
              <path
                d={paths.line}
                stroke="var(--color-action-primary)"
                strokeWidth={3}
                fill="none"
                strokeLinejoin="round"
                strokeLinecap="round"
                vectorEffect="non-scaling-stroke"
              />
            </svg>
          ) : (
            <div className="flex items-center justify-center" style={{ height: 160, fontSize: 14, color: "var(--color-text-secondary)" }}>
              Chưa có số liệu
            </div>
          )}
          <div className="num flex justify-between" style={{ fontSize: 12, color: "var(--color-text-disabled)", marginTop: 8 }}>
            {labels.map((point, index) => (
              <span key={index}>{shortDay(point.day)}</span>
            ))}
          </div>
          <p style={{ margin: "12px 0 0 0", fontSize: 13, lineHeight: "19px", color: "var(--color-text-secondary)" }}>
            Tỷ lệ dùng gợi ý mỗi ngày. Số đếm theo ngày, màn và nguồn, không gắn với người dùng nào.
          </p>
        </section>
      </div>
    </>
  );
}
