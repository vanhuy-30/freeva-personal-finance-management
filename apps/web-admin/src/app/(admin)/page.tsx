import Link from "next/link";
import { redirect } from "next/navigation";
import type { ReactNode } from "react";
import { KIND_LABELS, KIND_TONES, sentAgo, type FeedbackKind, type FeedbackPage } from "../../lib/feedback_view";
import { formatCount } from "../../lib/format";
import {
  activeCaption,
  chartBars,
  chartTicks,
  configChangeLine,
  newUsersCaption,
  parseOverviewDays,
  transactionsCaption,
  type ChangeNames,
  type FlagState,
  type Overview,
} from "../../lib/overview_view";
import { staffFetch } from "../../lib/staff_api";
import { IconBug, IconDownload, IconHeart, IconLightbulb, IconShield } from "../icons";
import { CardTitle, GapNote, PageHeader, StatCard } from "../ui";
import type { AdminAppConfig } from "./config/app_config_actions";
import { FLAG_LABELS, configLabel, describeValue, flagAudience, plainDescription, type ConfigValue } from "./config/app_config_format";
import { DaysSelect } from "./days_select";

export const metadata = { title: "Tổng quan · Freeva Admin" };

const KIND_ICONS: Record<FeedbackKind, ReactNode> = { bug: <IconBug />, idea: <IconLightbulb />, praise: <IconHeart /> };
const TONE_STYLE = {
  danger: { background: "var(--color-status-danger-bg)", color: "var(--color-status-danger)" },
  warning: { background: "var(--color-status-warning-bg)", color: "var(--color-status-warning)" },
  success: { background: "var(--color-status-success-bg)", color: "var(--color-status-success)" },
} as const;

async function json<T>(response: Response | null): Promise<T | null> {
  return response?.ok ? ((await response.json().catch(() => null)) as T | null) : null;
}

// WA-P7-E01 · board AdHome.dc.html. Counts from GET /api/admin/overview (database only). The
// board's "Không gặp lỗi" card (Sentry) was dropped by the owner; Góp ý mới reads the feedback list.
export default async function OverviewPage({ searchParams }: { searchParams: Promise<Record<string, string | string[] | undefined>> }) {
  const days = parseOverviewDays((await searchParams).days);
  const [overviewResponse, feedbackResponse, configResponse] = await Promise.all([
    staffFetch(`/api/admin/overview?days=${days}`),
    staffFetch("/api/admin/feedback?pageSize=3"),
    staffFetch("/api/admin/app-config"),
  ]);
  if ([overviewResponse, feedbackResponse, configResponse].some((response) => response?.status === 401)) redirect("/login");
  const [data, feedback, config] = await Promise.all([
    json<Overview>(overviewResponse),
    json<FeedbackPage>(feedbackResponse),
    json<AdminAppConfig>(configResponse),
  ]);

  const header = (
    <PageHeader
      title="Tổng quan"
      subtitle="Số đếm tổng, không có dữ liệu tài chính của ai."
      actions={
        <a className="ad-btn" href={days === 30 ? "/export" : `/export?days=${days}`} download>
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
          {overviewResponse ? "Máy chủ chưa trả được số liệu. Thử tải lại trang sau nhé." : "Không kết nối được máy chủ. Thử tải lại trang sau nhé."}
        </GapNote>
        <PrivacyCard />
      </>
    );
  }

  const newUsers = newUsersCaption(data.users.newLast7Days);
  const transactions = transactionsCaption(data.transactions.today, data.transactions.yesterday);
  const bars = chartBars(data.newUsersPerDay);
  const names = changeNames(config);

  return (
    <>
      {header}
      <div className="grid3 grid" style={{ gridTemplateColumns: "repeat(3, minmax(0,1fr))", gap: 16 }}>
        <StatCard label="Tổng người dùng" value={formatCount(data.users.total)} caption={newUsers.text} captionTone={newUsers.tone} />
        <StatCard label="Hoạt động 30 ngày" value={formatCount(data.users.activeLast30Days)} caption={activeCaption(data.users.activeLast30Days, data.users.total)} />
        <StatCard label="Giao dịch ghi hôm nay" value={formatCount(data.transactions.today)} caption={transactions.text} captionTone={transactions.tone} />
      </div>
      <div className="grid2 grid" style={{ gridTemplateColumns: "minmax(0,2fr) minmax(0,1fr)", gap: 16 }}>
        <section className="ad-card">
          <CardTitle aside={<DaysSelect days={days} />}>Người dùng mới mỗi ngày</CardTitle>
          <div className="flex items-end" style={{ height: 220, gap: days > 30 ? 2 : 6, paddingTop: 8 }} role="img" aria-label={`Người dùng mới mỗi ngày, ${days} ngày`}>
            {bars.map((bar) => (
              <span
                key={bar.date}
                title={`${bar.date.slice(8, 10)}/${bar.date.slice(5, 7)}: ${formatCount(bar.count)}`}
                style={{
                  flex: "1 1 0",
                  height: `${bar.height}%`,
                  minHeight: bar.count > 0 ? 2 : 0,
                  borderRadius: days > 30 ? "3px 3px 1px 1px" : "6px 6px 2px 2px",
                  background: bar.today ? "var(--color-action-primary)" : "var(--color-data-1)",
                  opacity: bar.recent ? 1 : 0.45,
                }}
              />
            ))}
          </div>
          <div className="num flex justify-between" style={{ fontSize: 12, color: "var(--color-text-disabled)", marginTop: 10 }}>
            {chartTicks(data.newUsersPerDay).map((tick, i) => (
              <span key={`${tick}-${i}`}>{tick}</span>
            ))}
          </div>
        </section>
        <section className="ad-card">
          <CardTitle aside={<CardLink href="/feedback">Xem tất cả</CardLink>}>Góp ý mới</CardTitle>
          {!feedback ? (
            <Empty>Chưa tải được góp ý.</Empty>
          ) : feedback.items.length === 0 ? (
            <Empty>Không còn góp ý nào cần xử lý.</Empty>
          ) : (
            feedback.items.map((item) => (
              <Link
                key={item.id}
                href={`/feedback?id=${item.id}`}
                className="flex items-center"
                style={{ gap: 12, padding: "12px 0", borderTop: "1px solid var(--color-border-divider)", textDecoration: "none", color: "var(--color-text-primary)" }}
              >
                <span
                  className="flex items-center justify-center"
                  style={{ width: 36, height: 36, borderRadius: 12, flexShrink: 0, ...TONE_STYLE[KIND_TONES[item.kind]] }}
                >
                  {KIND_ICONS[item.kind]}
                </span>
                <span className="flex flex-col" style={{ gap: 2, minWidth: 0, flexGrow: 1 }}>
                  <span style={{ fontSize: 14, fontWeight: 500, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{item.message}</span>
                  <span style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>
                    {KIND_LABELS[item.kind] ?? item.kind}, {sentAgo(item.createdAt).toLowerCase()}
                  </span>
                </span>
              </Link>
            ))
          )}
        </section>
      </div>
      <div className="grid2 grid" style={{ gridTemplateColumns: "minmax(0,1fr) minmax(0,1fr)", gap: 16 }}>
        <section className="ad-card">
          <CardTitle aside={<CardLink href="/audit?action=staff.app_config_update&days=30">Nhật ký</CardLink>}>Thay đổi cấu hình gần đây</CardTitle>
          {data.recentConfigChanges.length === 0 ? (
            <Empty>Chưa đổi cấu hình lần nào.</Empty>
          ) : (
            data.recentConfigChanges.map((change) => {
              const line = configChangeLine(change, names);
              return (
                <div
                  key={`${change.key}-${change.occurredAt}`}
                  className="flex flex-col"
                  style={{ gap: 4, padding: "12px 0", borderTop: "1px solid var(--color-border-divider)" }}
                >
                  <span style={{ fontSize: 14, fontWeight: 500 }}>{line.title}</span>
                  <span className="num" style={{ fontSize: 12, color: "var(--color-text-disabled)", overflowWrap: "anywhere" }}>
                    {line.detail}
                  </span>
                </div>
              );
            })
          )}
        </section>
        <PrivacyCard />
      </div>
    </>
  );
}

/** Names and values for config changes, from the registry the config page also reads. */
function changeNames(config: AdminAppConfig | null): ChangeNames {
  const entries = new Map(config?.config.map((entry) => [entry.key, entry]) ?? []);
  const flags = new Map(config?.flags.map((flag) => [flag.key, flag]) ?? []);
  return {
    valueName: (key) => {
      const entry = entries.get(key);
      return entry ? configLabel(key, entry.definition.description) : key;
    },
    valueText: (key, value) => {
      const entry = entries.get(key);
      if (!entry) return value === null ? "mặc định" : JSON.stringify(value);
      return describeValue(entry.definition, (value ?? entry.definition.default) as ConfigValue);
    },
    flagName: (key) => FLAG_LABELS[key]?.name ?? (flags.get(key) ? plainDescription(flags.get(key)!.description) : key),
    flagAudience: (state: FlagState | null) => flagAudience(state ?? { enabled: false, percentage: 0, userIds: [] }),
  };
}

function PrivacyCard() {
  return (
    <section className="ad-card">
      <CardTitle>Quyền riêng tư</CardTitle>
      <div className="flex items-center" style={{ gap: 12 }}>
        <span
          className="flex items-center justify-center"
          style={{ width: 40, height: 40, flexShrink: 0, borderRadius: 12, background: "var(--color-tint-blue)", color: "var(--color-action-primary)" }}
        >
          <IconShield size={20} />
        </span>
        <span style={{ fontSize: 14, lineHeight: "21px", color: "var(--color-text-secondary)" }}>
          Trang quản trị không hiện số dư, giao dịch hay ghi chú của người dùng. Các số ở đây là số đếm tổng.
        </span>
      </div>
    </section>
  );
}

function CardLink({ href, children }: { href: string; children: string }) {
  return (
    <Link href={href} style={{ fontSize: 14, fontWeight: 600, textDecoration: "none", color: "var(--color-text-link)" }}>
      {children}
    </Link>
  );
}

function Empty({ children }: { children: string }) {
  return (
    <p style={{ margin: 0, padding: "12px 0", borderTop: "1px solid var(--color-border-divider)", fontSize: 14, color: "var(--color-text-secondary)" }}>
      {children}
    </p>
  );
}
