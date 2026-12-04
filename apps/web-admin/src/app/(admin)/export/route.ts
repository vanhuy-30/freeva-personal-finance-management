import { overviewCsv, parseOverviewDays, type Overview } from "../../../lib/overview_view";
import { staffFetch } from "../../../lib/staff_api";

// WA-P7-E01: "Xuất CSV" on Tổng quan: the counts and one row per day of the chart.
export async function GET(request: Request): Promise<Response> {
  const days = parseOverviewDays(new URL(request.url).searchParams.get("days") ?? undefined);
  const response = await staffFetch(`/api/admin/overview?days=${days}`);
  if (response?.status === 401) return new Response(null, { status: 303, headers: { Location: "/login" } });
  const data = response?.ok ? ((await response.json().catch(() => null)) as Overview | null) : null;
  if (!data) return new Response("Không lấy được số liệu. Thử lại sau nhé.", { status: 502, headers: { "Content-Type": "text/plain; charset=utf-8" } });
  const day = new Date().toISOString().slice(0, 10);
  return new Response(overviewCsv(data), {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="freeva-tong-quan-${day}.csv"`,
      "Cache-Control": "no-store",
    },
  });
}
