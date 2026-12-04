import Link from "next/link";
import { redirect } from "next/navigation";
import type { CSSProperties, ReactNode } from "react";
import {
  KIND_LABELS,
  KIND_TONES,
  appVersionLabel,
  feedbackQuery,
  maskEmail,
  parseFeedbackFilters,
  replyHref,
  sentAgo,
  sentAt,
  topicLabel,
  type FeedbackDetail,
  type FeedbackFilters,
  type FeedbackKind,
  type FeedbackPage,
} from "../../../lib/feedback_view";
import { formatCount } from "../../../lib/format";
import { staffFetch } from "../../../lib/staff_api";
import { IconBug, IconDownload, IconHeart, IconLightbulb, IconMessageReply, IconX } from "../../icons";
import { CardTitle, Chip, GapNote, PageHeader } from "../../ui";
import { FeedbackFilterBar } from "./filter_bar";
import { HandledButton } from "./handled_button";

export const metadata = { title: "Góp ý · Freeva Admin" };

const PAGE_SIZE = 50;

const KIND_ICONS: Record<FeedbackKind, ReactNode> = { bug: <IconBug />, idea: <IconLightbulb />, praise: <IconHeart /> };
const TONE_COLORS: Record<(typeof KIND_TONES)[FeedbackKind], CSSProperties> = {
  danger: { background: "var(--color-status-danger-bg)", color: "var(--color-status-danger)" },
  warning: { background: "var(--color-status-warning-bg)", color: "var(--color-status-warning)" },
  success: { background: "var(--color-status-success-bg)", color: "var(--color-status-success)" },
};

// WA-P7-E01 · board AdFeedback.dc.html. Reads GET /api/admin/feedback; opening one with
// "Muốn được trả lời" shows the reply email, and the API audits that read.
export default async function FeedbackPage({ searchParams }: { searchParams: Promise<Record<string, string | string[] | undefined>> }) {
  const filters = parseFeedbackFilters(await searchParams);
  const [listResponse, detailResponse] = await Promise.all([
    staffFetch(`/api/admin/feedback?${feedbackQuery(filters, { pageSize: PAGE_SIZE })}`),
    filters.id ? staffFetch(`/api/admin/feedback/${filters.id}`) : Promise.resolve(null),
  ]);
  if (listResponse?.status === 401 || detailResponse?.status === 401) redirect("/login");
  const data = listResponse?.ok ? ((await listResponse.json().catch(() => null)) as FeedbackPage | null) : null;
  const detail = detailResponse?.ok ? ((await detailResponse.json().catch(() => null)) as FeedbackDetail | null) : null;

  const href = (next: Partial<FeedbackFilters>) => {
    const query = feedbackQuery({ ...filters, ...next }, { id: "id" in next ? next.id : filters.id });
    return query ? `/feedback?${query}` : "/feedback";
  };
  const exportHref = `/feedback/export?${feedbackQuery({ ...filters, page: 1 })}`;
  const header = (
    <PageHeader
      title="Góp ý"
      subtitle="Người dùng gửi từ màn Góp ý trong app."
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
          {listResponse ? "Máy chủ chưa trả được góp ý. Thử tải lại trang sau nhé." : "Không kết nối được máy chủ. Thử tải lại trang sau nhé."}
        </GapNote>
      </>
    );
  }

  const lastPage = Math.max(1, Math.ceil(data.total / PAGE_SIZE));
  const tabs: { kind?: FeedbackKind; label: string; count: number }[] = [
    { label: "Tất cả", count: data.counts.all },
    ...(Object.keys(KIND_LABELS) as FeedbackKind[]).map((kind) => ({ kind, label: KIND_LABELS[kind], count: data.counts[kind] })),
  ];

  return (
    <>
      {header}
      <div className="flex flex-wrap items-start" style={{ gap: 16 }}>
        <section className="ad-card" style={{ padding: 24, minWidth: "min(100%, 520px)", flex: "1.7 1 0" }}>
          <div className="flex flex-wrap items-center" style={{ gap: 10 }}>
            {tabs.map((tab) => (
              <Link
                key={tab.label}
                className="ad-tab"
                href={href({ kind: tab.kind, page: 1, id: undefined })}
                aria-current={filters.kind === tab.kind ? "page" : undefined}
              >
                {tab.label} {formatCount(tab.count)}
              </Link>
            ))}
            <FeedbackFilterBar filters={filters} />
          </div>
          <div style={{ margin: "16px -16px -8px -16px", overflowX: "auto" }}>
            <table className="ad-table">
              <thead>
                <tr>
                  <th aria-label="Chưa xử lý" />
                  <th>Loại</th>
                  <th>Chủ đề</th>
                  <th>Nội dung</th>
                  <th>Gửi lúc</th>
                </tr>
              </thead>
              <tbody>
                {data.items.length === 0 ? (
                  <tr>
                    <td colSpan={5} style={{ color: "var(--color-text-secondary)" }}>
                      {filters.status === "open" ? "Không còn góp ý nào cần xử lý." : "Không có góp ý nào khớp."}
                    </td>
                  </tr>
                ) : null}
                {data.items.map((item) => {
                  const open = item.handledAt === null;
                  return (
                    <tr key={item.id} className={item.id === filters.id ? "ad-row-link sel" : "ad-row-link"}>
                      <td style={{ width: 20 }}>
                        {open ? (
                          <span
                            title="Chưa xử lý"
                            style={{ width: 8, height: 8, borderRadius: 999, background: "var(--color-action-primary)", display: "block" }}
                          />
                        ) : null}
                      </td>
                      <td style={{ whiteSpace: "nowrap" }}>
                        <span className="flex items-center" style={{ gap: 10 }}>
                          <span
                            className="flex items-center justify-center"
                            style={{ width: 30, height: 30, flexShrink: 0, borderRadius: 10, ...TONE_COLORS[KIND_TONES[item.kind]] }}
                          >
                            {KIND_ICONS[item.kind]}
                          </span>
                          {KIND_LABELS[item.kind] ?? item.kind}
                        </span>
                      </td>
                      <td style={{ whiteSpace: "nowrap" }}>{topicLabel(item.topic)}</td>
                      <td style={{ width: "100%", maxWidth: 0, minWidth: 160, fontWeight: open ? 600 : 400 }}>
                        <Link className="ad-stretch" href={href({ id: item.id })} scroll={false}>
                          {item.message}
                        </Link>
                      </td>
                      <td className="num" style={{ color: "var(--color-text-disabled)", whiteSpace: "nowrap" }} title={sentAt(item.createdAt)}>
                        {sentAgo(item.createdAt)}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
          <div className="flex items-center justify-between" style={{ gap: 12, padding: "22px 0 0 0", fontSize: 13, color: "var(--color-text-disabled)" }}>
            <span>
              Hiện {formatCount(data.items.length)} trong {formatCount(data.total)} góp ý
            </span>
            <span className="flex" style={{ gap: 8 }}>
              <PageLink href={filters.page > 1 ? href({ page: filters.page - 1 }) : null}>Trước</PageLink>
              <PageLink href={filters.page < lastPage ? href({ page: filters.page + 1 }) : null}>Sau</PageLink>
            </span>
          </div>
        </section>
        <section className="ad-card ad-feedback-detail" style={{ padding: 24, minWidth: "min(100%, 320px)", flex: "1 1 0" }}>
          <Detail detail={detail} missing={Boolean(filters.id) && !detail} closeHref={href({ id: undefined })} />
        </section>
      </div>
    </>
  );
}

function Detail({ detail, missing, closeHref }: { detail: FeedbackDetail | null; missing: boolean; closeHref: string }) {
  if (!detail) {
    return (
      <>
        <CardTitle>Chi tiết góp ý</CardTitle>
        <p style={{ margin: 0, fontSize: 14, lineHeight: "22px", color: "var(--color-text-secondary)" }}>
          {missing ? "Không mở được góp ý này. Có thể người gửi đã xoá tài khoản." : "Chọn một góp ý để xem đầy đủ."}
        </p>
      </>
    );
  }
  return (
    <>
      <CardTitle
        aside={
          <Link
            href={closeHref}
            scroll={false}
            aria-label="Đóng"
            className="flex items-center justify-center"
            style={{ width: 32, height: 32, borderRadius: 10, background: "var(--color-bg-subtle)", color: "var(--color-text-primary)" }}
          >
            <IconX />
          </Link>
        }
      >
        Chi tiết góp ý
      </CardTitle>
      <div className="flex flex-col" style={{ gap: 16 }}>
        <div className="flex flex-wrap" style={{ gap: 8 }}>
          <Chip tone={KIND_TONES[detail.kind]}>{KIND_LABELS[detail.kind] ?? detail.kind}</Chip>
          <Chip tone="neutral">{topicLabel(detail.topic)}</Chip>
          {detail.allowReply ? <Chip tone="blue">Muốn được trả lời</Chip> : null}
          {detail.handledAt ? <Chip tone="success">Đã xử lý</Chip> : null}
        </div>
        <p style={{ margin: 0, fontSize: 16, lineHeight: "26px", whiteSpace: "pre-wrap", overflowWrap: "anywhere" }}>{detail.message}</p>
        <div
          style={{
            borderRadius: 14,
            background: "var(--color-bg-subtle)",
            padding: 14,
            display: "grid",
            gridTemplateColumns: "1fr 1fr",
            gap: 10,
            fontSize: 13,
          }}
        >
          <span style={{ color: "var(--color-text-disabled)" }}>Phiên bản app</span>
          <span className="num">{appVersionLabel(detail.appVersion)}</span>
          <span style={{ color: "var(--color-text-disabled)" }}>Gửi lúc</span>
          <span className="num">{sentAt(detail.createdAt)}</span>
          {detail.handledAt ? (
            <>
              <span style={{ color: "var(--color-text-disabled)" }}>Xử lý lúc</span>
              <span className="num">{sentAt(detail.handledAt)}</span>
            </>
          ) : null}
          {detail.replyEmail ? (
            <>
              <span style={{ color: "var(--color-text-disabled)" }}>Email trả lời</span>
              <span style={{ overflowWrap: "anywhere" }}>{maskEmail(detail.replyEmail)}</span>
            </>
          ) : null}
        </div>
        <div className="flex flex-wrap" style={{ gap: 10 }}>
          {detail.replyEmail ? (
            <a className="ad-btn pri" href={replyHref(detail.replyEmail)}>
              <IconMessageReply />
              Trả lời qua email
            </a>
          ) : null}
          <HandledButton id={detail.id} handled={detail.handledAt !== null} />
        </div>
      </div>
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
