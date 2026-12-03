import type { CSSProperties, ReactNode } from "react";
import { Ring, TintIcon, type Tone } from "../app-mock";
import type { IconName } from "../icon";

function Tile({ cls, bg, title, text, border = false, children }: { cls: string; bg: string; title: string; text: string; border?: boolean; children: ReactNode }) {
  return (
    <article className={`${cls} bento-tile`} style={{ background: bg, ...(border ? { border: "1px solid var(--web-line)" } : {}) }}>
      <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
        <h3 className="bento-h3">{title}</h3>
        <p className="bento-p">{text}</p>
      </div>
      <div style={{ marginTop: "auto" }}>{children}</div>
    </article>
  );
}

const NOTES: [IconName, Tone, string, string, string][] = [
  ["bell", "amber", "Ăn uống đã dùng 80%", "Còn 800.000 ₫ cho 9 ngày, cứ từ từ nhé", "Vừa xong"],
  ["repeat", "blue", "Mai tới hạn tiền điện", "Khoảng 740.000 ₫, chạm để đánh dấu đã trả", "8:00"],
  ["pen", "violet", "Hôm nay chưa ghi gì", "Mất chừng 10 giây thôi", "21:00"],
];

const WALLETS: [IconName, Tone, string, string][] = [
  ["cash", "green", "Tiền mặt", "1.850.000"],
  ["bank", "blue", "Vietcombank", "18.240.000"],
  ["phone2", "violet", "MoMo", "960.000"],
  ["card", "cyan", "Thẻ Visa", "−3.450.000"],
];

const BUDGETS: [string, string, number, string][] = [
  ["Ăn uống", "3,2tr / 4tr", 80, "var(--color-semantic-warning)"],
  ["Đi lại", "680k / 1,5tr", 45, "var(--color-brand-primary)"],
  ["Mua sắm", "600k / 2tr", 30, "var(--color-brand-primary)"],
];

const NET_POINTS: [number, number][] = [
  [0, 112],
  [80, 104],
  [160, 108],
  [240, 82],
  [320, 74],
  [400, 50],
  [480, 28],
];

const muted: CSSProperties = { color: "var(--web-muted)" };

export function Bento() {
  const line = NET_POINTS.map(([x, y], i) => `${i === 0 ? "M" : "L"} ${x} ${y}`).join(" ");
  return (
    <section id="tinh-nang" style={{ background: "var(--web-white)", scrollMarginTop: 16 }}>
      <div className="wrap bento-wrap">
        <div className="bento-head">
          <h2 className="sec-h2" style={{ maxWidth: 620 }}>Nhỏ gọn mà đủ dùng</h2>
          <p className="sec-p" style={{ maxWidth: 400 }}>Từ ly cà phê sáng tới khoản để dành cho chuyến đi, mọi thứ cộng lại đúng từng đồng.</p>
        </div>
        <div className="bento">
          <Tile cls="c4" bg="var(--color-bg-subtle)" title="Nhắc đúng lúc, không làm phiền" text="Sắp chạm ngân sách, sắp tới hạn hoá đơn, hay quên ghi tối nay, Freeva nhắc nhẹ một câu.">
            <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
              {NOTES.map(([icon, tone, head, sub, when], k) => (
                <div key={head} className={`bento-note bento-note-${k}`}>
                  <TintIcon icon={icon} tone={tone} size={40} iconSize={18} round={false} />
                  <span style={{ display: "flex", flexDirection: "column", gap: 2, flexGrow: 1, minWidth: 0 }}>
                    <span style={{ fontSize: 15, fontWeight: 600 }}>{head}</span>
                    <span style={{ fontSize: 13, ...muted }}>{sub}</span>
                  </span>
                  <span className="num" style={{ fontSize: 12, alignSelf: "flex-start", whiteSpace: "nowrap", ...muted }}>{when}</span>
                </div>
              ))}
            </div>
          </Tile>
          <Tile cls="c2" bg="var(--web-white)" border title="Mọi ví một chỗ" text="Tiền mặt, ngân hàng, ví điện tử, thẻ tín dụng.">
            {WALLETS.map(([icon, tone, name, amount]) => (
              <div key={name} style={{ display: "flex", alignItems: "center", gap: 12, padding: "11px 0", borderTop: "1px solid var(--web-divider)" }}>
                <TintIcon icon={icon} tone={tone} size={36} iconSize={17} round={false} />
                <span style={{ flexGrow: 1, fontSize: 15, fontWeight: 500 }}>{name}</span>
                <span className="num" style={{ fontSize: 15, fontWeight: 600 }}>{amount}</span>
              </div>
            ))}
          </Tile>
          <Tile cls="c2" bg="var(--web-white)" border title="Ngân sách vừa sức" text="Đặt mức chi cho từng khoản, thấy ngay còn bao nhiêu.">
            <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
              {BUDGETS.map(([name, amount, pct, color]) => (
                <div key={name} style={{ display: "flex", flexDirection: "column", gap: 8 }}>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: 14 }}>
                    <span style={{ fontWeight: 600 }}>{name}</span>
                    <span className="num" style={muted}>{amount}</span>
                  </div>
                  <div style={{ height: 10, borderRadius: 999, background: "var(--color-bg-track)" }}>
                    <div style={{ width: `${pct}%`, height: 10, borderRadius: 999, background: color }} />
                  </div>
                </div>
              ))}
            </div>
          </Tile>
          <Tile cls="c2" bg="var(--web-white)" border title="Mục tiêu có ngày về đích" text="Biết mỗi tháng cần để dành bao nhiêu cho điều bạn mong.">
            <div style={{ display: "flex", alignItems: "center", gap: 20 }}>
              <Ring pct={60} size={104} stroke={12} fontSize={22} />
              <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                <span style={{ fontSize: 17, fontWeight: 600 }}>Du lịch Đà Nẵng</span>
                <span className="num" style={{ fontSize: 14, ...muted }}>Mỗi tháng 1 triệu là kịp hè sau</span>
              </div>
            </div>
          </Tile>
          <Tile cls="c2" bg="var(--web-wash)" title="Tài sản ròng" text="Cộng ví, vàng, đầu tư, trừ khoản vay. Nhìn là biết mình đang ở đâu.">
            <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
              <span className="num" style={{ fontSize: 36, lineHeight: "40px", fontWeight: 600, letterSpacing: -1.2 }}>
                312.400.000 <span style={{ fontSize: 17, color: "var(--color-text-on-wash)" }}>₫</span>
              </span>
              <svg viewBox="0 0 480 120" preserveAspectRatio="none" aria-hidden="true" style={{ width: "100%", height: 110, display: "block" }}>
                <path d={`${line} L 480 120 L 0 120 Z`} style={{ fill: "color-mix(in srgb, var(--color-brand-primary) 16%, transparent)" }} />
                <path d={line} style={{ stroke: "var(--color-brand-primary)" }} strokeWidth={4} fill="none" strokeLinejoin="round" strokeLinecap="round" />
                <circle cx={480} cy={28} r={7} style={{ fill: "var(--color-action-primary)" }} />
              </svg>
            </div>
          </Tile>
        </div>
      </div>
    </section>
  );
}
