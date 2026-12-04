import Link from "next/link";
import { redirect } from "next/navigation";
import {
  ACTOR_LABELS,
  actionLabel,
  auditQuery,
  auditTime,
  outcomeLabel,
  parseAuditFilters,
  shortId,
  type AuditPage,
} from "../../../lib/audit_view";
import { formatCount } from "../../../lib/format";
import { staffFetch } from "../../../lib/staff_api";
import { IconDownload } from "../../icons";
import { Chip, GapNote, PageHeader } from "../../ui";
import { AuditFilterBar } from "./filter_bar";

export const metadata = { title: "Nhật ký · Freeva Admin" };

const PAGE_SIZE = 50;

// WA-P7-E01 · board AdAudit.dc.html. Reads GET /api/admin/audit-events; the table is append-only
// in the database, so what is shown here cannot have been edited or removed.
export default async function AuditLogPage({ searchParams }: { searchParams: Promise<Record<string, string | string[] | undefined>> }) {
  const filters = parseAuditFilters(await searchParams);
  const response = await staffFetch(`/api/admin/audit-events?${auditQuery(filters, { pageSize: PAGE_SIZE })}`);
  if (response?.status === 401) redirect("/login");
  const data = response?.ok ? ((await response.json().catch(() => null)) as AuditPage | null) : null;

  const exportHref = `/audit/export?${auditQuery({ ...filters, page: 1 })}`;
  const header = (
    <PageHeader
      title="Nhật ký"
      subtitle="Mọi thao tác của staff và các sự kiện nhạy cảm của người dùng."
      actions={
        <a className="ad-btn" href={exportHref} download>
          <IconDownload />
          Xuất CSV
        </a>
      }
    />
  );

  if (!data) {
    return (
      <>
        {header}
        <GapNote>
          {response ? "Máy chủ chưa trả được nhật ký. Thử tải lại trang sau nhé." : "Không kết nối được máy chủ. Thử tải lại trang sau nhé."}
        </GapNote>
      </>
    );
  }

  const lastPage = Math.max(1, Math.ceil(data.total / PAGE_SIZE));
  const pageHref = (page: number) => {
    const query = auditQuery({ ...filters, page });
    return query ? `/audit?${query}` : "/audit";
  };

  return (
    <>
      {header}
      <section className="ad-card" style={{ padding: "20px 8px 12px 8px", overflowX: "auto" }}>
        <AuditFilterBar filters={filters} />
        <table className="ad-table">
          <thead>
            <tr>
              <th>Thời gian</th>
              <th>Người thực hiện</th>
              <th>Sự kiện</th>
              <th>Đối tượng</th>
              <th>Kết quả</th>
            </tr>
          </thead>
          <tbody>
            {data.items.length === 0 ? (
              <tr>
                <td colSpan={5} style={{ color: "var(--color-text-secondary)" }}>
                  Không có sự kiện nào khớp.
                </td>
              </tr>
            ) : null}
            {data.items.map((event) => {
              const outcome = outcomeLabel(event);
              return (
                <tr key={event.id}>
                  <td className="num" style={{ whiteSpace: "nowrap", color: "var(--color-text-secondary)" }} title={event.occurredAt}>
                    {auditTime(event.occurredAt)}
                  </td>
                  <td style={{ whiteSpace: "nowrap" }} title={event.actorId ?? undefined}>
                    {ACTOR_LABELS[event.actorType] ?? event.actorType}
                  </td>
                  <td>
                    <div className="flex flex-col" style={{ gap: 2 }}>
                      <span style={{ fontWeight: 600 }}>{actionLabel(event.action)}</span>
                      <span className="mono" style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>
                        {event.action}
                      </span>
                    </div>
                  </td>
                  <td className="mono" style={{ fontSize: 13, whiteSpace: "nowrap" }} title={event.targetId ?? event.targetType}>
                    {event.targetId ? shortId(event.targetId) : "—"}
                  </td>
                  <td>
                    <Chip tone={outcome.tone}>{outcome.text}</Chip>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
        <div className="flex items-center justify-between" style={{ gap: 12, padding: "14px 8px 4px 8px", fontSize: 13, color: "var(--color-text-disabled)" }}>
          <span>
            Hiện {formatCount(data.items.length)} trong {formatCount(data.total)} sự kiện
          </span>
          <span className="flex" style={{ gap: 8 }}>
            <PageLink href={filters.page > 1 ? pageHref(filters.page - 1) : null}>Trước</PageLink>
            <PageLink href={filters.page < lastPage ? pageHref(filters.page + 1) : null}>Sau</PageLink>
          </span>
        </div>
      </section>
    </>
  );
}

function PageLink({ href, children }: { href: string | null; children: string }) {
  if (!href) {
    return (
      <span className="ad-btn" aria-disabled="true" style={{ height: 34, opacity: 0.45, cursor: "default" }}>
        {children}
      </span>
    );
  }
  return (
    <Link className="ad-btn" href={href} style={{ height: 34 }}>
      {children}
    </Link>
  );
}
