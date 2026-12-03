import type { CSSProperties, ReactNode } from "react";
import { IconInfo } from "./icons";

// WA-P2-105: small pieces repeated on every W2 board.

export function AdminBadge({ style }: { style?: CSSProperties }) {
  return (
    <span
      className="flex items-center"
      style={{
        height: 22,
        padding: "0 8px",
        borderRadius: 999,
        background: "var(--color-action-ink)",
        color: "var(--color-text-on-ink)",
        fontSize: 11,
        fontWeight: 600,
        ...style,
      }}
    >
      Admin
    </span>
  );
}

/** Title block at the top of each screen: 28/34 semibold, 15/22 secondary subtitle. */
export function PageHeader({ title, subtitle, actions }: { title: string; subtitle: string; actions?: ReactNode }) {
  return (
    <div className="flex flex-wrap items-end justify-between" style={{ gap: 24 }}>
      <div className="flex flex-col" style={{ gap: 6 }}>
        <h1 style={{ margin: 0, fontSize: 28, lineHeight: "34px", fontWeight: 600, letterSpacing: "-0.6px" }}>{title}</h1>
        <p style={{ margin: 0, fontSize: 15, lineHeight: "22px", color: "var(--color-text-secondary)" }}>{subtitle}</p>
      </div>
      <div className="flex flex-wrap" style={{ gap: 10 }}>
        {actions}
      </div>
    </div>
  );
}

/** Card heading row: 17/24 semibold title, optional link or control on the right, 16 below. */
export function CardTitle({ children, aside }: { children: ReactNode; aside?: ReactNode }) {
  return (
    <div className="flex items-center justify-between" style={{ gap: 16, marginBottom: 16 }}>
      <h2 style={{ margin: 0, fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>{children}</h2>
      {aside}
    </div>
  );
}

/** The yellow strip the boards use where the API does not exist yet. */
export function GapNote({ children }: { children: ReactNode }) {
  return (
    <div
      className="flex items-start"
      style={{
        gap: 10,
        padding: "12px 14px",
        borderRadius: 14,
        background: "var(--color-status-warning-bg)",
        color: "var(--color-status-warning)",
        fontSize: 13,
        lineHeight: "19px",
      }}
    >
      <span className="flex" style={{ flexShrink: 0, marginTop: 1 }}>
        <IconInfo />
      </span>
      <span>{children}</span>
    </div>
  );
}

export type ChipTone = "neutral" | "blue" | "success" | "warning" | "danger";

const CHIP_TONES: Record<ChipTone, CSSProperties> = {
  neutral: { background: "var(--color-bg-subtle)", color: "var(--color-text-secondary)" },
  blue: { background: "var(--color-tint-blue)", color: "var(--color-action-primary-pressed)" },
  success: { background: "var(--color-status-success-bg)", color: "var(--color-status-success)" },
  warning: { background: "var(--color-status-warning-bg)", color: "var(--color-status-warning)" },
  danger: { background: "var(--color-status-danger-bg)", color: "var(--color-status-danger)" },
};

export function Chip({ tone, children }: { tone: ChipTone; children: ReactNode }) {
  return (
    <span className="ad-chip" style={CHIP_TONES[tone]}>
      {children}
    </span>
  );
}

/** Stat tile from AdHome / AdSuggest: 14 label, 32/36 number, 13 semibold caption. */
export function StatCard({ label, value, caption, captionTone = "secondary" }: {
  label: string;
  value: string;
  caption: string;
  captionTone?: "secondary" | "success" | "danger";
}) {
  const captionColor = {
    secondary: "var(--color-text-secondary)",
    success: "var(--color-status-success)",
    danger: "var(--color-status-danger)",
  }[captionTone];
  return (
    <section className="ad-card" style={{ padding: 22 }}>
      <div className="flex flex-col" style={{ gap: 10 }}>
        <span style={{ fontSize: 14, color: "var(--color-text-secondary)" }}>{label}</span>
        <span className="num" style={{ fontSize: 32, lineHeight: "36px", fontWeight: 600, letterSpacing: "-1px" }}>
          {value}
        </span>
        <span className="num" style={{ fontSize: 13, fontWeight: 600, color: captionColor }}>
          {caption}
        </span>
      </div>
    </section>
  );
}

/** Screen whose admin API does not exist yet: board header, a short "Sắp có" card and the board's gap note. */
export function ComingSoon({ title, subtitle, icon, gap, children }: {
  title: string;
  subtitle: string;
  icon: ReactNode;
  gap: string;
  children?: ReactNode;
}) {
  return (
    <>
      <PageHeader title={title} subtitle={subtitle} />
      <section className="ad-card">
        <div className="flex flex-col" style={{ gap: 14 }}>
          <div className="flex items-center" style={{ gap: 12 }}>
            <span
              className="flex items-center justify-center"
              style={{
                width: 40,
                height: 40,
                borderRadius: 12,
                background: "var(--color-tint-blue)",
                color: "var(--color-tint-blue-fg)",
              }}
            >
              {icon}
            </span>
            <span className="flex flex-col" style={{ gap: 2 }}>
              <span style={{ fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>Sắp có</span>
              <span style={{ fontSize: 14, lineHeight: "21px", color: "var(--color-text-secondary)" }}>
                Màn này sẽ mở khi máy chủ có dữ liệu cho nó.
              </span>
            </span>
          </div>
          <GapNote>{gap}</GapNote>
        </div>
      </section>
      {children}
    </>
  );
}
