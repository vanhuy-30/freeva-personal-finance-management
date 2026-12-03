import type { Metadata } from "next";
import Link from "next/link";
import type { ReactNode } from "react";
import { TintIcon } from "@/components/app-mock";
import { Icon } from "@/components/icon";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { routes, site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Xoá tài khoản",
  description: "Cách xoá tài khoản Freeva và những dữ liệu sẽ bị xoá.",
};

const card = { background: "var(--web-white)", border: "1px solid var(--web-line)", borderRadius: 24, padding: 28, display: "flex", flexDirection: "column", gap: 18 } as const;
const body = { margin: 0, fontSize: 15, lineHeight: "22px", color: "var(--color-text-on-wash)" } as const;

const STEPS: ReactNode[] = [
  <>
    Mở Freeva, vào <strong>Cá nhân</strong>
  </>,
  <>
    Chạm vào thẻ hồ sơ để mở <strong>Hồ sơ</strong>
  </>,
  <>
    Kéo xuống cuối, chạm <strong>Xoá tài khoản</strong> và nhập mật khẩu
  </>,
];

const DELETED = ["Ví, giao dịch và số dư", "Ngân sách, mục tiêu, khoản vay", "Đầu tư và tài sản", "Hồ sơ, cài đặt và phiên đăng nhập"];

export default function DeleteAccountPage() {
  // Until the web deletion API exists (BE-P2-102), people without the app reach us by email.
  const mailto = site.supportEmail ? `mailto:${site.supportEmail}?subject=${encodeURIComponent("Xoá tài khoản Freeva")}` : null;
  return (
    <>
      <SiteHeader />
      <main className="wrap" style={{ paddingTop: 80, paddingBottom: 120, width: "100%", display: "flex", flexDirection: "column", gap: 40 }}>
        <div style={{ maxWidth: 640, display: "flex", flexDirection: "column", gap: 12 }}>
          <h1 className="h1" style={{ margin: 0, fontSize: 56, lineHeight: "64px", fontWeight: 600, letterSpacing: -2 }}>Xoá tài khoản Freeva</h1>
          <p style={{ margin: 0, fontSize: 17, lineHeight: "26px", color: "var(--web-muted)" }}>Xoá xong thì không khôi phục được.</p>
        </div>
        <div className="del-grid">
          <section style={card}>
            <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
              <TintIcon icon="phone" tone="blue" size={40} iconSize={18} round={false} />
              <h2 style={{ margin: 0, fontSize: 19, lineHeight: "26px", fontWeight: 600 }}>Trong ứng dụng</h2>
            </div>
            <ol style={{ margin: 0, padding: 0, listStyle: "none", display: "flex", flexDirection: "column", gap: 14 }}>
              {STEPS.map((step, n) => (
                <li key={n} style={{ ...body, display: "flex", gap: 14, alignItems: "flex-start" }}>
                  <span style={{ width: 28, height: 28, borderRadius: 999, background: "var(--color-tint-blue)", color: "var(--color-tint-blue-fg)", fontSize: 13, fontWeight: 600, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}>
                    {n + 1}
                  </span>
                  <span style={{ paddingTop: 3 }}>{step}</span>
                </li>
              ))}
            </ol>
            <span style={{ fontSize: 14, lineHeight: "20px", color: "var(--web-caption)" }}>Nhanh nhất, xoá ngay sau khi xác nhận.</span>
          </section>
          {mailto ? (
            <section style={card}>
              <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                <TintIcon icon="mail" tone="violet" size={40} iconSize={18} round={false} />
                <h2 style={{ margin: 0, fontSize: 19, lineHeight: "26px", fontWeight: 600 }}>Không còn ứng dụng?</h2>
              </div>
              <p style={body}>Gửi email từ địa chỉ bạn dùng để đăng nhập. Chúng tôi xác nhận lại rồi xoá giúp bạn.</p>
              <a href={mailto} style={{ height: 52, borderRadius: 999, background: "var(--color-action-ink)", color: "var(--web-white)", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 16, fontWeight: 600, textDecoration: "none" }}>
                Gửi email yêu cầu xoá
              </a>
            </section>
          ) : null}
        </div>
        <div className="stack" style={{ display: "flex", gap: 16 }}>
          <section style={{ flex: "1 1 0", borderRadius: 24, background: "var(--color-tint-blue)", padding: 28, display: "flex", flexDirection: "column", gap: 14 }}>
            <h2 style={{ margin: 0, fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>Những gì bị xoá</h2>
            <ul className="del-list">
              {DELETED.map((item) => (
                <li key={item} style={{ ...body, display: "flex", gap: 10, alignItems: "center" }}>
                  <span style={{ color: "var(--color-status-danger)", display: "flex" }}>
                    <Icon name="trash" size={16} />
                  </span>
                  {item}
                </li>
              ))}
            </ul>
            <span style={{ fontSize: 14, lineHeight: "20px", color: "var(--web-muted)" }}>
              Chi tiết trong <Link href={routes.privacyPolicy}>Chính sách bảo mật</Link>.
            </span>
          </section>
          <section style={{ flex: "0 1 360px", borderRadius: 24, border: "1px solid var(--web-line)", background: "var(--web-white)", padding: 28, display: "flex", flexDirection: "column", gap: 10 }}>
            <TintIcon icon="download" tone="green" size={40} iconSize={18} round={false} />
            <h2 style={{ margin: "4px 0 0 0", fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>Muốn giữ số liệu?</h2>
            <p style={body}>Xuất dữ liệu trong app trước: Cá nhân → Xuất dữ liệu.</p>
          </section>
        </div>
      </main>
      <SiteFooter />
    </>
  );
}
