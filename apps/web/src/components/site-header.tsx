import Link from "next/link";
import { downloadLink, mainNav, type NavKey } from "@/lib/nav";
import { Logo } from "./logo";
import { NavMenu } from "./nav-menu";

export function SiteHeader({ active, minimal = false }: { active?: NavKey; minimal?: boolean }) {
  return (
    <header className="site-head">
      <div className="wrap site-header">
        <Logo preload />
        {minimal ? null : (
          <>
            <nav className="nav hide-md" aria-label="Điều hướng chính">
              {mainNav.map((l) => (
                <Link key={l.key} href={l.href} aria-current={l.key === active ? "page" : undefined}>
                  {l.label}
                </Link>
              ))}
              <Link className="nav-cta" href={downloadLink.href}>
                {downloadLink.label}
              </Link>
            </nav>
            <NavMenu active={active} />
          </>
        )}
      </div>
    </header>
  );
}
