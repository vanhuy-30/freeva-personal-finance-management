import { apiBase } from "../../lib/api_base";
import { formatDateTime } from "../../lib/format";
import { IconDashboard, IconShield } from "../icons";
import { CardTitle, Chip, ComingSoon } from "../ui";

export const metadata = { title: "Tổng quan · Freeva Admin" };

type HealthResponse = {
  status: string;
  timestamp: string;
  database: string;
};

/** Public health check; 503 still carries a body when the database is down. */
async function fetchHealth(): Promise<HealthResponse | null> {
  try {
    const response = await fetch(`${apiBase()}/api/health`, { cache: "no-store" });
    const body = (await response.json().catch(() => null)) as HealthResponse | null;
    return body && typeof body.status === "string" ? body : null;
  } catch {
    return null;
  }
}

// WA-P2-105 · board AdHome.dc.html. Counts and charts have no API yet (WA-P7-E01): show "Sắp có",
// the board's privacy card and the server health that used to live on this page.
export default async function OverviewPage() {
  const health = await fetchHealth();

  return (
    <ComingSoon
      title="Tổng quan"
      subtitle="Số đếm tổng, không có dữ liệu tài chính của ai."
      icon={<IconDashboard size={20} />}
      gap="Chưa có API cho các số đếm và biểu đồ ở trang này (thuộc WA-P7-E01). Tỷ lệ không lỗi lấy từ Sentry."
    >
      <div className="grid2 grid" style={{ gridTemplateColumns: "minmax(0,1fr) minmax(0,1fr)", gap: 16 }}>
        <section className="ad-card">
          <CardTitle>Máy chủ</CardTitle>
          {health ? (
            <>
              <Row label="Dịch vụ">
                {health.status === "ok" ? <Chip tone="success">Đang chạy</Chip> : <Chip tone="warning">Chạy chưa ổn</Chip>}
              </Row>
              <Row label="Cơ sở dữ liệu">
                {health.database === "up" ? <Chip tone="success">Kết nối được</Chip> : <Chip tone="danger">Mất kết nối</Chip>}
              </Row>
              <Row label="Kiểm tra lúc">
                <span className="num">{formatDateTime(health.timestamp)}</span>
              </Row>
            </>
          ) : (
            <Row label="Dịch vụ">
              <Chip tone="danger">Không kết nối được</Chip>
            </Row>
          )}
        </section>
        <section className="ad-card">
          <CardTitle>Quyền riêng tư</CardTitle>
          <div className="flex items-center" style={{ gap: 12 }}>
            <span
              className="flex items-center justify-center"
              style={{
                width: 40,
                height: 40,
                flexShrink: 0,
                borderRadius: 12,
                background: "var(--color-tint-blue)",
                color: "var(--color-tint-blue-fg)",
              }}
            >
              <IconShield size={20} />
            </span>
            <span style={{ fontSize: 14, lineHeight: "21px", color: "var(--color-text-secondary)" }}>
              Trang quản trị không hiện số dư, giao dịch hay ghi chú của người dùng. Các số ở đây là số đếm tổng.
            </span>
          </div>
        </section>
      </div>
    </ComingSoon>
  );
}

function Row({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div
      className="grid items-center"
      style={{
        gridTemplateColumns: "160px minmax(0,1fr)",
        gap: 16,
        padding: "14px 0",
        borderTop: "1px solid var(--color-border-divider)",
        fontSize: 14,
      }}
    >
      <span style={{ color: "var(--color-text-secondary)" }}>{label}</span>
      <span>{children}</span>
    </div>
  );
}
