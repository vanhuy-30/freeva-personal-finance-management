import type { ReactNode } from "react";
import { TintIcon, type Tone } from "../app-mock";
import { Icon, type IconName } from "../icon";

const KEYS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "000", "0", "⌫"];
const CHIPS: [IconName, string, Tone, boolean][] = [
  ["coffee", "Cà phê", "amber", true],
  ["fork", "Ăn uống", "violet", false],
  ["car", "Đi lại", "cyan", false],
  ["bag", "Mua sắm", "blue", false],
  ["bolt", "Hóa đơn", "blue", false],
  ["repeat", "Định kỳ", "gray", false],
];

function Step({ n, title, sub, children }: { n: string; title: string; sub: string; children: ReactNode }) {
  return (
    <article className="quick-card">
      <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
        <span className="num" style={{ width: 32, height: 32, borderRadius: 999, background: "var(--color-action-ink)", color: "var(--web-white)", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 14, fontWeight: 600 }}>
          {n}
        </span>
        <span style={{ display: "flex", flexDirection: "column" }}>
          <span style={{ fontSize: 20, fontWeight: 600, letterSpacing: -0.3 }}>{title}</span>
          <span style={{ fontSize: 14, color: "var(--web-muted)" }}>{sub}</span>
        </span>
      </div>
      {children}
    </article>
  );
}

export function Quick() {
  return (
    <section style={{ background: "var(--web-white)" }}>
      <div className="wrap quick-wrap">
        <div className="quick-head">
          <div style={{ display: "flex", flexDirection: "column", gap: 16, maxWidth: 760 }}>
            <h2 className="sec-h2">
              Ghi xong trước khi
              <br />
              cà phê kịp nguội
            </h2>
            <p className="sec-p">Gõ số, chạm danh mục, xong. Không biểu mẫu dài, không bắt nhập đủ thứ.</p>
          </div>
          <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
            <span className="num quick-ten">10</span>
            <span className="quick-sec">
              giây
              <span style={{ fontSize: 16, fontWeight: 400, color: "var(--web-muted)" }}>cho một khoản chi</span>
            </span>
          </div>
        </div>
        <div className="steps quick-steps">
          <Step n="1" title="Gõ số" sub="Có nút 000 cho nhanh">
            <div style={{ display: "flex", alignItems: "baseline", gap: 6 }}>
              <span className="num" style={{ fontSize: 44, lineHeight: "48px", fontWeight: 600, letterSpacing: -1.6 }}>29.000</span>
              <span style={{ fontSize: 20, color: "var(--web-muted)" }}>₫</span>
            </div>
            <div aria-hidden="true" style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 6, padding: 8, borderRadius: 18, background: "var(--color-bg-subtle)" }}>
              {KEYS.map((k) => (
                <span key={k} className="num" style={{ height: 40, borderRadius: 12, background: "var(--web-white)", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 16, fontWeight: 600, boxShadow: "0 1px 2px color-mix(in srgb, var(--web-ink) 6%, transparent)" }}>
                  {k}
                </span>
              ))}
            </div>
          </Step>
          <Step n="2" title="Chạm danh mục" sub="Hay dùng thì nằm sẵn">
            <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 8 }}>
              {CHIPS.map(([i, name, tone, on]) => (
                <span key={name} style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 8, padding: "14px 6px", borderRadius: 18, border: `1.5px solid ${on ? "var(--color-border-selected)" : "var(--web-divider)"}`, background: "var(--web-white)" }}>
                  <TintIcon icon={i} tone={tone} size={40} iconSize={18} />
                  <span style={{ fontSize: 13, fontWeight: on ? 600 : 500 }}>{name}</span>
                </span>
              ))}
            </div>
            <span style={{ fontSize: 13, color: "var(--web-muted)", display: "flex", gap: 6, alignItems: "center" }}>
              <Icon name="clock" size={14} />
              Hay chọn lúc 8 giờ sáng, nên Cà phê lên đầu
            </span>
          </Step>
          <Step n="3" title="Xong" sub="Biết ngay còn bao nhiêu">
            <div style={{ borderRadius: 18, background: "var(--color-action-ink)", color: "var(--web-white)", padding: "14px 16px", display: "flex", alignItems: "center", gap: 12 }}>
              <span style={{ width: 32, height: 32, borderRadius: 999, background: "var(--color-data-saving)", display: "flex", alignItems: "center", justifyContent: "center" }}>
                <Icon name="check" size={16} strokeWidth={2.6} />
              </span>
              <span style={{ display: "flex", flexDirection: "column", gap: 2, flexGrow: 1 }}>
                <span style={{ fontSize: 14, fontWeight: 600 }}>Đã lưu Cà phê</span>
                <span className="num" style={{ fontSize: 12, color: "var(--web-on-ink-muted)" }}>−29.000 ₫ · Tiền mặt</span>
              </span>
              <span style={{ fontSize: 13, fontWeight: 600, color: "var(--color-text-on-ink-link)" }}>Hoàn tác</span>
            </div>
            <div style={{ borderRadius: 18, background: "var(--web-wash)", padding: 16, display: "flex", flexDirection: "column", gap: 6 }}>
              <span style={{ fontSize: 12, fontWeight: 500, color: "var(--color-text-on-wash)" }}>Tháng này còn tiêu được</span>
              <span className="num" style={{ fontSize: 26, fontWeight: 600, letterSpacing: -0.6 }}>4.131.000 ₫</span>
            </div>
          </Step>
        </div>
      </div>
    </section>
  );
}
