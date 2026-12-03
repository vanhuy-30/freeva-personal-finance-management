import Link from "next/link";
import { routes, site } from "@/lib/site";
import { Logo } from "./logo";

function Col({ title, links }: { title: string; links: { href: string; label: string }[] }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12, minWidth: 150 }}>
      <span style={{ fontSize: 14, fontWeight: 600, color: "var(--web-ink)" }}>{title}</span>
      {links.map((l) =>
        l.href.startsWith("mailto:") ? (
          <a key={l.label} href={l.href}>
            {l.label}
          </a>
        ) : (
          <Link key={l.label} href={l.href}>
            {l.label}
          </Link>
        ),
      )}
    </div>
  );
}

export function SiteFooter() {
  const help = [
    { href: routes.support, label: "Hỏi đáp" },
    { href: routes.deleteAccount, label: "Xoá tài khoản" },
    ...(site.supportEmail ? [{ href: `mailto:${site.supportEmail}`, label: site.supportEmail }] : []),
  ];
  return (
    <footer style={{ marginTop: "auto", background: "var(--web-white)", color: "var(--web-muted)", borderTop: "1px solid var(--web-line)" }}>
      <div className="only-sm" style={{ padding: "40px 16px", flexDirection: "column", gap: 22 }}>
        <Logo size={32} fontSize={20} />
        <nav className="foot" aria-label="Liên kết cuối trang" style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 14, fontSize: 14 }}>
          <Link href={routes.support}>Hỏi đáp</Link>
          <Link href={routes.deleteAccount}>Xoá tài khoản</Link>
          <Link href={routes.terms}>Điều khoản sử dụng</Link>
          <Link href={routes.privacyPolicy}>Chính sách bảo mật</Link>
        </nav>
        <span style={{ fontSize: 13, color: "var(--web-caption)", borderTop: "1px solid var(--web-line)", paddingTop: 16 }}>© 2026 Freeva. Làm tại Việt Nam.</span>
      </div>
      <div className="wrap hide-sm" style={{ paddingTop: 64, paddingBottom: 40, display: "flex", flexDirection: "column", gap: 48 }}>
        <div className="stack" style={{ display: "flex", justifyContent: "space-between", gap: 48, alignItems: "flex-start" }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 14, maxWidth: 300 }}>
            <Logo size={36} fontSize={22} />
            <span style={{ fontSize: 15, lineHeight: "23px" }}>Sổ chi tiêu nhỏ gọn cho những ai muốn tiền rõ ràng hơn mỗi tháng.</span>
          </div>
          <nav className="foot" aria-label="Liên kết cuối trang" style={{ display: "flex", flexWrap: "wrap", gap: "32px 64px", fontSize: 15 }}>
            <Col
              title="Freeva"
              links={[
                { href: routes.features, label: "Tính năng" },
                { href: routes.privacy, label: "Riêng tư" },
                { href: routes.download, label: "Tải ứng dụng" },
              ]}
            />
            <Col title="Trợ giúp" links={help} />
            <Col
              title="Pháp lý"
              links={[
                { href: routes.terms, label: "Điều khoản sử dụng" },
                { href: routes.privacyPolicy, label: "Chính sách bảo mật" },
              ]}
            />
          </nav>
        </div>
        <div style={{ borderTop: "1px solid var(--web-line)", paddingTop: 24, fontSize: 13, color: "var(--web-caption)" }}>
          © 2026 Freeva. Làm tại Việt Nam.
        </div>
      </div>
    </footer>
  );
}
