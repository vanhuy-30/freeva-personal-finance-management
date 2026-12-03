import { IconShield } from "../icons";
import { AdminBadge } from "../ui";
import { LoginForm } from "./login_form";

export const metadata = { title: "Đăng nhập · Freeva Admin" };

// WA-P2-105 · board AdLogin.dc.html
export default function LoginPage() {
  return (
    <div
      className="grid min-h-screen grid-cols-1 min-[901px]:grid-cols-2"
      style={{ background: "var(--color-bg-surface)", color: "var(--color-text-primary)" }}
    >
      <div className="ad-login-pane flex flex-col" style={{ padding: "48px 64px" }}>
        <div className="flex items-center" style={{ gap: 10 }}>
          <span style={{ fontSize: 21, fontWeight: 600, letterSpacing: "-0.5px" }}>Freeva</span>
          <AdminBadge />
        </div>
        <LoginForm />
        <span style={{ fontSize: 13, color: "var(--color-text-disabled)" }}>admin.freeva.io.vn</span>
      </div>
      <div
        className="relative hidden items-center justify-center overflow-hidden min-[901px]:flex"
        style={{ margin: 16, borderRadius: 36, background: "var(--ad-wash)" }}
      >
        <div
          aria-hidden="true"
          className="absolute inset-0"
          style={{
            backgroundImage:
              "linear-gradient(color-mix(in srgb, var(--color-text-primary) 4%, transparent) 1px, transparent 1px), linear-gradient(90deg, color-mix(in srgb, var(--color-text-primary) 4%, transparent) 1px, transparent 1px)",
            backgroundSize: "48px 48px",
          }}
        />
        <div className="relative flex flex-col" style={{ width: 420, gap: 14 }}>
          <div
            className="flex flex-col"
            style={{
              background: "color-mix(in srgb, var(--color-bg-surface) 94%, transparent)",
              borderRadius: 28,
              padding: 32,
              gap: 16,
              boxShadow: "0 24px 60px color-mix(in srgb, var(--color-text-primary) 10%, transparent)",
            }}
          >
            <span
              className="flex items-center justify-center"
              style={{
                width: 56,
                height: 56,
                borderRadius: 18,
                background: "var(--color-tint-blue)",
                color: "var(--color-tint-blue-fg)",
              }}
            >
              <IconShield size={26} />
            </span>
            <span style={{ fontSize: 22, lineHeight: "28px", fontWeight: 600, letterSpacing: "-0.4px" }}>
              Quyền riêng tư đi trước
            </span>
            <span style={{ fontSize: 15, lineHeight: "23px", color: "var(--color-text-secondary)" }}>
              Trang quản trị không hiện số dư, giao dịch hay ghi chú của người dùng. Đăng nhập, tra cứu và mỗi lần
              sửa cấu hình đều được ghi nhật ký.
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}
