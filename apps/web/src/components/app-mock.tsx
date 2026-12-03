import type { CSSProperties, ReactNode } from "react";
import { Icon, type IconName } from "./icon";

/*
 * Drawings of the real app used as illustrations on the site (board values from WebHome.dc.html).
 * Numbers are sample data and must stay consistent across sections.
 */

export type Tone = "blue" | "violet" | "cyan" | "green" | "amber" | "gray" | "red";

const TONES: Record<Tone, [string, string]> = {
  blue: ["var(--color-tint-blue)", "var(--color-tint-blue-fg)"],
  violet: ["var(--color-tint-violet)", "var(--color-tint-violet-fg)"],
  cyan: ["var(--color-tint-cyan)", "var(--color-tint-cyan-fg)"],
  green: ["var(--color-tint-green)", "var(--color-tint-green-fg)"],
  amber: ["var(--color-status-warning-bg)", "var(--color-status-warning)"],
  gray: ["var(--color-bg-subtle)", "var(--color-text-on-wash)"],
  red: ["var(--color-status-danger-bg)", "var(--color-status-danger)"],
};

export const DATA = ["var(--color-data-1)", "var(--color-data-2)", "var(--color-data-3)", "var(--color-data-4)", "var(--color-data-4)"];

export function TintIcon({ icon, tone, size = 36, iconSize = 17, round = true }: { icon: IconName; tone: Tone; size?: number; iconSize?: number; round?: boolean }) {
  const [bg, fg] = TONES[tone];
  return (
    <span
      style={{ width: size, height: size, borderRadius: round ? 999 : 12, background: bg, color: fg, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}
    >
      <Icon name={icon} size={iconSize} />
    </span>
  );
}

export function Ring({ pct, size, stroke, color = "var(--color-data-saving)", track = "var(--color-tint-green)", fontSize = 13 }: { pct: number; size: number; stroke: number; color?: string; track?: string; fontSize?: number }) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const d = (c * pct) / 100;
  const h = size / 2;
  return (
    <span style={{ position: "relative", width: size, height: size, flexShrink: 0, display: "block" }}>
      <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true" style={{ transform: "rotate(-90deg)" }}>
        <circle cx={h} cy={h} r={r} style={{ stroke: track }} strokeWidth={stroke} fill="none" />
        <circle cx={h} cy={h} r={r} style={{ stroke: color }} strokeWidth={stroke} fill="none" strokeLinecap="round" strokeDasharray={`${d.toFixed(1)} ${c.toFixed(1)}`} />
      </svg>
      <span className="num" style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center", fontSize, fontWeight: 600 }}>
        {pct}%
      </span>
    </span>
  );
}

const muted: CSSProperties = { color: "var(--web-muted)" };

function Tx({ icon, name, sub, amount, income = false, tone }: { icon: IconName; name: string; sub: string; amount: string; income?: boolean; tone: Tone }) {
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 10, padding: "8px 0" }}>
      <TintIcon icon={icon} tone={tone} size={34} iconSize={16} />
      <span style={{ display: "flex", flexDirection: "column", flexGrow: 1, minWidth: 0 }}>
        <span style={{ fontSize: 13, fontWeight: 600 }}>{name}</span>
        <span style={{ fontSize: 11, ...muted }}>{sub}</span>
      </span>
      <span className="num" style={{ fontSize: 13, fontWeight: 600, color: income ? "var(--color-money-income)" : "var(--color-money-expense)" }}>
        {amount}
      </span>
    </div>
  );
}

function BottomNav() {
  const item = (icon: IconName, on = false) => (
    <span
      style={{
        width: 40,
        height: 40,
        borderRadius: 999,
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        ...(on ? { background: "var(--web-white)", color: "var(--web-ink)" } : { color: "color-mix(in srgb, var(--web-white) 72%, transparent)" }),
      }}
    >
      <Icon name={icon} size={18} />
    </span>
  );
  return (
    <div
      style={{
        position: "absolute",
        left: 14,
        right: 14,
        bottom: 14,
        height: 56,
        borderRadius: 999,
        background: "var(--color-action-ink)",
        display: "flex",
        alignItems: "center",
        justifyContent: "space-around",
        padding: "0 8px",
        boxShadow: "0 10px 24px color-mix(in srgb, var(--web-ink) 25%, transparent)",
      }}
    >
      {item("home", true)}
      {item("list")}
      <span style={{ width: 46, height: 46, borderRadius: 999, background: "var(--color-action-primary)", color: "var(--web-white)", display: "flex", alignItems: "center", justifyContent: "center" }}>
        <Icon name="plus" size={22} strokeWidth={2.4} />
      </span>
      {item("chart")}
      {item("user")}
    </div>
  );
}

function Frame({ w, h, label, radius, className, children }: { w: number; h: number; label: string; radius: number; className?: string; children: ReactNode }) {
  return (
    <div
      className={className}
      role="img"
      aria-label={label}
      style={{
        position: "relative",
        width: w,
        height: h,
        borderRadius: radius,
        background: "var(--color-bg-canvas)",
        border: "10px solid var(--color-action-ink)",
        boxShadow: "var(--web-shadow-phone)",
        overflow: "hidden",
        padding: "30px 16px 16px 16px",
        display: "flex",
        flexDirection: "column",
        gap: 14,
        color: "var(--web-ink)",
        textAlign: "left",
      }}
    >
      {children}
    </div>
  );
}

export function PhoneHome({ w = 310, h = 640, className = "rise" }: { w?: number; h?: number; className?: string }) {
  const tile: CSSProperties = { background: "color-mix(in srgb, var(--web-white) 72%, transparent)", borderRadius: 16, padding: 10, display: "flex", flexDirection: "column", gap: 2 };
  const onWash: CSSProperties = { fontSize: 11, fontWeight: 500, color: "var(--color-text-on-wash)" };
  return (
    <Frame w={w} h={h} radius={50} label="Màn Tổng quan của ứng dụng Freeva" className={className}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
        <div style={{ display: "flex", flexDirection: "column", gap: 2 }}>
          <span style={{ fontSize: 11, ...muted }}>Chủ nhật, 30/11</span>
          <span style={{ fontSize: 19, fontWeight: 600, letterSpacing: -0.4 }}>Chào Lan</span>
        </div>
        <span style={{ width: 34, height: 34, borderRadius: 999, background: "var(--web-white)", border: "1px solid var(--web-divider)", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <Icon name="bell" size={16} />
        </span>
      </div>
      <div style={{ borderRadius: 24, padding: 16, background: "var(--web-wash)", display: "flex", flexDirection: "column", gap: 10 }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <span style={{ fontSize: 12, fontWeight: 500, color: "var(--color-text-on-wash)" }}>Tổng số dư</span>
          <span style={{ width: 28, height: 28, borderRadius: 999, background: "color-mix(in srgb, var(--web-white) 75%, transparent)", display: "flex", alignItems: "center", justifyContent: "center" }}>
            <Icon name="eye" size={14} />
          </span>
        </div>
        <span className="num" style={{ fontSize: 27, lineHeight: "30px", fontWeight: 600, letterSpacing: -0.8 }}>
          21.600.000 <span style={{ fontSize: 14, color: "var(--color-text-on-wash)" }}>₫</span>
        </span>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
          <div style={tile}>
            <span style={onWash}>Thu tháng này</span>
            <span className="num" style={{ fontSize: 14, fontWeight: 600, color: "var(--color-money-income)" }}>+18,5tr</span>
          </div>
          <div style={tile}>
            <span style={onWash}>Chi tháng này</span>
            <span className="num" style={{ fontSize: 14, fontWeight: 600 }}>−6,8tr</span>
          </div>
        </div>
      </div>
      <div style={{ background: "var(--web-white)", border: "1px solid var(--web-divider)", borderRadius: 20, padding: "12px 14px", display: "flex", flexDirection: "column", gap: 8 }}>
        <div style={{ display: "flex", justifyContent: "space-between", fontSize: 12 }}>
          <span style={{ fontWeight: 600 }}>Ngân sách tháng</span>
          <span className="num" style={muted}>62%</span>
        </div>
        <div style={{ height: 6, borderRadius: 999, background: "var(--color-bg-track)" }}>
          <div style={{ width: "62%", height: 6, borderRadius: 999, background: "var(--color-brand-primary)" }} />
        </div>
        <span className="num" style={{ fontSize: 11, ...muted }}>Còn 4.160.000 ₫ cho 12 ngày</span>
      </div>
      <div style={{ display: "flex", flexDirection: "column" }}>
        <span style={{ fontSize: 12, fontWeight: 600, marginBottom: 2, ...muted }}>Hôm nay</span>
        <Tx icon="coffee" name="Cà phê sữa đá" sub="Cà phê" amount="−29.000" tone="amber" />
        <Tx icon="up" name="Lương tháng 11" sub="Vietcombank" amount="+18.500.000" income tone="green" />
        <Tx icon="car" name="Grab về nhà" sub="Đi lại" amount="−42.000" tone="cyan" />
        <Tx icon="fork" name="Phở Thìn" sub="Ăn uống" amount="−65.000" tone="violet" />
      </div>
      <BottomNav />
    </Frame>
  );
}

export function PhoneReports({ w = 290, h = 600, className }: { w?: number; h?: number; className?: string }) {
  const segs = [42, 22, 16, 12, 8];
  const r = 70;
  const c = 2 * Math.PI * r;
  let off = 0;
  const arcs = segs.map((pct, k) => {
    const d = (c * pct) / 100;
    const el = (
      <circle key={k} cx={90} cy={90} r={70} fill="none" style={{ stroke: DATA[k] }} strokeWidth={26} strokeDasharray={`${(d - 3).toFixed(1)} ${c.toFixed(1)}`} strokeDashoffset={(-off).toFixed(1)} />
    );
    off += d;
    return el;
  });
  const legend: [string, string][] = [
    ["Nhà ở", "2,9tr"],
    ["Ăn uống", "1,5tr"],
    ["Đi lại", "1,1tr"],
    ["Khác", "1,3tr"],
  ];
  return (
    <Frame w={w} h={h} radius={48} label="Màn Báo cáo tháng của ứng dụng Freeva" className={className}>
      <div style={{ display: "flex", flexDirection: "column", gap: 2 }}>
        <span style={{ fontSize: 11, ...muted }}>Tháng 11</span>
        <span style={{ fontSize: 19, fontWeight: 600, letterSpacing: -0.4 }}>Tiền đi đâu?</span>
      </div>
      <div style={{ display: "flex", gap: 6 }}>
        {["Tuần", "Tháng", "Năm"].map((t) => (
          <span
            key={t}
            style={{
              flex: "1 1 0",
              height: 30,
              borderRadius: 999,
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              fontSize: 12,
              fontWeight: 600,
              ...(t === "Tháng" ? { background: "var(--color-action-ink)", color: "var(--web-white)" } : { background: "var(--color-bg-subtle)", color: "var(--web-muted)" }),
            }}
          >
            {t}
          </span>
        ))}
      </div>
      <div style={{ position: "relative", width: 180, height: 180, alignSelf: "center" }}>
        <svg width={180} height={180} viewBox="0 0 180 180" aria-hidden="true" style={{ transform: "rotate(-90deg)" }}>
          {arcs}
        </svg>
        <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center" }}>
          <span style={{ fontSize: 11, ...muted }}>Đã chi</span>
          <span className="num" style={{ fontSize: 20, fontWeight: 600, letterSpacing: -0.4 }}>6,8tr</span>
        </div>
      </div>
      <div style={{ display: "flex", flexDirection: "column" }}>
        {legend.map(([n, a], k) => (
          <div key={n} style={{ display: "flex", alignItems: "center", gap: 8, fontSize: 12, padding: "5px 0" }}>
            <span style={{ width: 10, height: 10, borderRadius: 3, background: DATA[k] }} />
            <span style={{ flexGrow: 1 }}>{n}</span>
            <span className="num" style={{ fontWeight: 600 }}>{a}</span>
          </div>
        ))}
      </div>
      <div style={{ borderRadius: 16, background: "var(--color-bg-subtle)", padding: "10px 12px", display: "flex", justifyContent: "space-between", fontSize: 12 }}>
        <span style={muted}>So với tháng 10</span>
        <span className="num" style={{ fontWeight: 600, color: "var(--color-money-income)" }}>−1,2tr</span>
      </div>
    </Frame>
  );
}

export function Glass({ className, style, width = 240, children }: { className: string; style: CSSProperties; width?: number; children: ReactNode }) {
  return (
    <div className={`glass ${className}`} style={{ position: "absolute", width, borderRadius: 22, padding: 16, zIndex: 3, ...style }}>
      {children}
    </div>
  );
}

export function GlassBudget({ short = false }: { short?: boolean }) {
  return (
    <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
      <TintIcon icon="bell" tone="amber" size={40} iconSize={18} round={false} />
      <span style={{ display: "flex", flexDirection: "column", gap: 2 }}>
        <span style={{ fontSize: 14, fontWeight: 600 }}>Ăn uống đã dùng 80%</span>
        <span className="num" style={{ fontSize: 12, ...muted }}>{short ? "Còn 800.000 ₫" : "Còn 800.000 ₫, cứ từ từ nhé"}</span>
      </span>
    </div>
  );
}

export function GlassIncome() {
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
      <span style={{ fontSize: 12, ...muted }}>Lương về rồi</span>
      <span className="num" style={{ fontSize: 24, fontWeight: 600, letterSpacing: -0.6, color: "var(--color-money-income)" }}>+18.500.000 ₫</span>
      <span style={{ fontSize: 12, color: "var(--web-caption)" }}>Vietcombank, 05/11</span>
    </div>
  );
}

export function GlassGoal() {
  return (
    <div style={{ display: "flex", gap: 14, alignItems: "center" }}>
      <Ring pct={60} size={56} stroke={6} />
      <span style={{ display: "flex", flexDirection: "column", gap: 2 }}>
        <span style={{ fontSize: 14, fontWeight: 600 }}>Du lịch Đà Nẵng</span>
        <span className="num" style={{ fontSize: 12, ...muted }}>Còn 4.000.000 ₫ nữa</span>
      </span>
    </div>
  );
}
