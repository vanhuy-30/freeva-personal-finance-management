import { auditCsv, auditQuery, parseAuditFilters, type AuditEvent, type AuditPage } from "../../../../lib/audit_view";
import { staffFetch } from "../../../../lib/staff_api";

// WA-P7-E01: "Xuất CSV" on Nhật ký, with the same filters as the table. Pages through the API
// (500 a call) and stops at MAX_ROWS so one click cannot pull the whole table.

const PAGE_SIZE = 500;
const MAX_ROWS = 10_000;

export async function GET(request: Request): Promise<Response> {
  const filters = parseAuditFilters(Object.fromEntries(new URL(request.url).searchParams));
  const events: AuditEvent[] = [];
  for (let page = 1; events.length < MAX_ROWS; page++) {
    const response = await staffFetch(`/api/admin/audit-events?${auditQuery({ ...filters, page }, { pageSize: PAGE_SIZE })}`);
    if (response?.status === 401) return new Response(null, { status: 303, headers: { Location: "/login" } });
    const data = response?.ok ? ((await response.json().catch(() => null)) as AuditPage | null) : null;
    if (!data) return new Response("Không lấy được nhật ký. Thử lại sau nhé.", { status: 502, headers: { "Content-Type": "text/plain; charset=utf-8" } });
    events.push(...data.items);
    if (data.items.length < PAGE_SIZE || page * PAGE_SIZE >= data.total) break;
  }
  const day = new Date().toISOString().slice(0, 10);
  return new Response(auditCsv(events.slice(0, MAX_ROWS)), {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="freeva-nhat-ky-${day}.csv"`,
      "Cache-Control": "no-store",
    },
  });
}
