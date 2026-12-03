import Link from "next/link";
import { routes } from "@/lib/site";
import { Icon, type IconName } from "../icon";

const POINTS: [IconName, string, string][] = [
  ["shield", "Không quảng cáo, không bán dữ liệu", "Số liệu của bạn chỉ dùng để app chạy cho chính bạn."],
  ["lock", "Khoá bằng PIN hoặc Face ID", "Chưa mở khoá thì không hiện số tiền nào, kể cả lúc chuyển app."],
  ["download", "Muốn đi lúc nào cũng được", "Xuất toàn bộ dữ liệu về máy, hoặc xoá hẳn tài khoản ngay trong app."],
];

export function Privacy() {
  return (
    <section id="rieng-tu" className="privacy-sec">
      <div className="privacy-card">
        <div className="wrap sec split privacy-inner">
          <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
            <h2 className="privacy-h2">
              Tiền của bạn,
              <br />
              chuyện riêng của bạn
            </h2>
            <p style={{ margin: "0 0 16px 0", fontSize: 18, lineHeight: "28px", color: "var(--web-on-ink-muted)" }}>Freeva chỉ giữ những gì cần để app chạy cho bạn, không hơn.</p>
            <div>
              {POINTS.map(([icon, title, text]) => (
                <div key={title} style={{ display: "flex", gap: 16, padding: "22px 0", borderTop: "1px solid color-mix(in srgb, var(--web-white) 12%, transparent)" }}>
                  <span style={{ width: 48, height: 48, borderRadius: 16, background: "color-mix(in srgb, var(--color-brand-primary) 22%, transparent)", color: "var(--color-text-on-ink-link)", display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}>
                    <Icon name={icon} size={22} />
                  </span>
                  <span style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                    <span style={{ fontSize: 18, fontWeight: 600, color: "var(--web-white)" }}>{title}</span>
                    <span style={{ fontSize: 15, lineHeight: "23px", color: "var(--web-on-ink-muted)" }}>{text}</span>
                  </span>
                </div>
              ))}
            </div>
            <Link href={routes.privacyPolicy} style={{ color: "var(--color-text-on-ink-link)", fontSize: 16, fontWeight: 600, minHeight: 44, display: "flex", alignItems: "center" }}>
              Đọc Chính sách bảo mật
            </Link>
          </div>
          <div className="hide-md" style={{ position: "relative", height: 580, display: "flex", alignItems: "center", justifyContent: "center" }}>
            <div aria-hidden="true" style={{ position: "absolute", width: 520, height: 520, borderRadius: 999, background: "radial-gradient(closest-side, color-mix(in srgb, var(--color-brand-primary) 55%, transparent), transparent)" }} />
            <div className="glass-d" style={{ position: "relative", width: 340, borderRadius: 36, padding: "44px 30px", display: "flex", flexDirection: "column", alignItems: "center", gap: 20, color: "var(--web-white)", boxShadow: "0 24px 60px color-mix(in srgb, var(--web-ink) 25%, transparent)" }}>
              <span style={{ width: 76, height: 76, borderRadius: 999, background: "var(--color-action-primary)", display: "flex", alignItems: "center", justifyContent: "center", boxShadow: "0 0 0 10px color-mix(in srgb, var(--color-brand-primary) 25%, transparent)" }}>
                <Icon name="lock" size={32} />
              </span>
              <span style={{ fontSize: 21, fontWeight: 600 }}>Nhập mã PIN</span>
              <div style={{ display: "flex", gap: 14 }} aria-hidden="true">
                {[0, 1, 2, 3, 4, 5].map((n) => (
                  <span key={n} style={{ width: 16, height: 16, borderRadius: 999, background: n < 4 ? "var(--web-white)" : "color-mix(in srgb, var(--web-white) 25%, transparent)" }} />
                ))}
              </div>
              <div style={{ width: "100%", marginTop: 14, borderRadius: 22, background: "color-mix(in srgb, var(--web-white) 8%, transparent)", padding: 18, display: "flex", flexDirection: "column", gap: 6 }}>
                <span style={{ fontSize: 12, color: "var(--web-on-ink-muted)" }}>Tổng số dư</span>
                <span className="num" style={{ fontSize: 28, fontWeight: 600, letterSpacing: 3 }}>•••••••• ₫</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
