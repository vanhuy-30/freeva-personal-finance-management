import Link from "next/link";
import { routes, site } from "@/lib/site";
import { Logo } from "./logo";

export function SiteFooter() {
  const links = [
    { href: routes.support, label: "Hỏi đáp" },
    { href: routes.terms, label: "Điều khoản sử dụng" },
    { href: routes.privacyPolicy, label: "Chính sách bảo mật" },
    { href: routes.deleteAccount, label: "Xoá tài khoản" },
  ];
  return (
    <footer className="site-foot">
      <div className="wrap site-foot-in">
        <div className="site-foot-top">
          <div className="site-foot-brand">
            <Logo height={26} />
            <p>Sổ chi tiêu gọn cho người muốn rõ tiền mỗi tháng.</p>
          </div>
          <nav className="foot" aria-label="Liên kết cuối trang">
            {links.map((l) => (
              <Link key={l.href} href={l.href}>
                {l.label}
              </Link>
            ))}
            {site.supportEmail ? <a href={`mailto:${site.supportEmail}`}>{site.supportEmail}</a> : null}
          </nav>
        </div>
        <span className="site-foot-copy">© 2026 Freeva. Làm tại Việt Nam.</span>
      </div>
    </footer>
  );
}
