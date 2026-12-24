import Link from "next/link";
import { linkCopy, type LinkCopy } from "@/lib/link-copy";
import { routes, site } from "@/lib/site";
import { Logo } from "./logo";

export function SiteFooter({ copy = linkCopy.vi.footer }: { copy?: LinkCopy["footer"] }) {
  const links = [
    { href: routes.support, label: copy.support },
    { href: routes.terms, label: copy.terms },
    { href: routes.privacyPolicy, label: copy.privacy },
    { href: routes.deleteAccount, label: copy.deleteAccount },
  ];
  return (
    <footer className="site-foot">
      <div className="wrap site-foot-in">
        <div className="site-foot-top">
          <div className="site-foot-brand">
            <Logo height={26} />
            <p>{copy.tagline}</p>
          </div>
          <nav className="foot" aria-label={copy.label}>
            {links.map((l) => (
              <Link key={l.href} href={l.href}>
                {l.label}
              </Link>
            ))}
            {site.supportEmail ? <a href={`mailto:${site.supportEmail}`}>{site.supportEmail}</a> : null}
          </nav>
        </div>
        <span className="site-foot-copy">{copy.copyright}</span>
      </div>
    </footer>
  );
}
