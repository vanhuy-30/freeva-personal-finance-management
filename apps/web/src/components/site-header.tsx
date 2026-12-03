import Link from "next/link";
import { routes } from "@/lib/site";
import { Icon } from "./icon";
import { Logo } from "./logo";

type Active = "features" | "privacy" | "support" | "";

const links: { href: string; label: string; key: Active }[] = [
  { href: routes.features, label: "Tính năng", key: "features" },
  { href: routes.privacy, label: "Riêng tư", key: "privacy" },
  { href: routes.support, label: "Hỏi đáp", key: "support" },
];

export function SiteHeader({ active = "", minimal = false }: { active?: Active; minimal?: boolean }) {
  return (
    <header style={{ position: "relative", zIndex: 5, background: "var(--web-white)" }}>
      <div className="wrap site-header" style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 24 }}>
        <span className="hide-sm">
          <Logo />
        </span>
        <span className="only-sm">
          <Logo size={30} fontSize={19} />
        </span>
        {minimal ? null : (
          <>
            <nav className="nav hide-sm" aria-label="Điều hướng chính" style={{ display: "flex", alignItems: "center", gap: 32, fontSize: 15, fontWeight: 500 }}>
              {links.map((l) => (
                <Link key={l.key} href={l.href} style={l.key === active ? { color: "var(--web-ink)", fontWeight: 600 } : undefined}>
                  {l.label}
                </Link>
              ))}
              <Link
                className="cta"
                href={routes.download}
                style={{ height: 44, padding: "0 22px", borderRadius: 999, background: "var(--color-action-ink)", display: "flex", alignItems: "center", fontWeight: 600 }}
              >
                Tải Freeva
              </Link>
            </nav>
            <details className="only-sm" style={{ position: "relative" }}>
              <summary
                aria-label="Mở menu"
                style={{ width: 44, height: 44, borderRadius: 999, border: "1px solid var(--web-line)", background: "var(--web-white)", color: "var(--web-ink)", display: "flex", alignItems: "center", justifyContent: "center" }}
              >
                <Icon name="menu" size={20} />
              </summary>
              <nav
                aria-label="Điều hướng chính"
                style={{ position: "absolute", right: 0, top: 52, width: 220, background: "var(--web-white)", border: "1px solid var(--web-line)", borderRadius: 20, padding: 8, display: "flex", flexDirection: "column", boxShadow: "var(--elevation-2)" }}
              >
                {[...links, { href: routes.download, label: "Tải Freeva", key: "" as Active }].map((l) => (
                  <Link key={l.label} href={l.href} style={{ padding: "12px 14px", borderRadius: 12, color: "var(--web-ink)", textDecoration: "none", fontSize: 15, fontWeight: 500 }}>
                    {l.label}
                  </Link>
                ))}
              </nav>
            </details>
          </>
        )}
      </div>
    </header>
  );
}
