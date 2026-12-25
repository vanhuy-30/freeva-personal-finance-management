import Link from "next/link";
import type { ReactNode } from "react";
import { linkCopy } from "@/lib/link-copy";
import type { Lang } from "@/lib/link-token";
import { routes } from "@/lib/site";
import { Icon, type IconName } from "../icon";
import { SiteFooter } from "../site-footer";
import { SiteHeader } from "../site-header";

export type LinkTone = "blue" | "red" | "green" | "amber";

const TONES: Record<LinkTone, { bg: string; fg: string; ring: number }> = {
  blue: { bg: "var(--color-tint-blue)", fg: "var(--color-tint-blue-fg)", ring: 10 },
  red: { bg: "var(--color-status-danger-bg)", fg: "var(--color-status-danger)", ring: 7 },
  green: { bg: "var(--color-status-success-bg)", fg: "var(--color-status-success)", ring: 8 },
  amber: { bg: "var(--color-status-warning-bg)", fg: "var(--color-status-warning)", ring: 10 },
};

/** Header (logo only), soft glow, centred card, help line, footer: boards W1 · 5a–5c, 6. */
export function LinkShell({ children, lang = "vi" }: { children: ReactNode; lang?: Lang }) {
  const copy = linkCopy[lang];
  return (
    <>
      <SiteHeader minimal homeLabel={copy.home} />
      <main id="main" className="link-main">
        <div aria-hidden="true" className="link-glow" />
        {children}
        <span style={{ position: "relative", fontSize: 14, color: "var(--web-caption)" }}>
          {copy.help.before}
          <Link href={routes.support}>{copy.help.link}</Link>
          {copy.help.after}
        </span>
      </main>
      <SiteFooter copy={copy.footer} />
    </>
  );
}

export function LinkCard({ tone, icon, title, children, busy = false }: { tone: LinkTone; icon: IconName; title: string; children?: ReactNode; busy?: boolean }) {
  const t = TONES[tone];
  return (
    <div className="link-card" aria-busy={busy || undefined}>
      <span
        style={{
          width: 80,
          height: 80,
          borderRadius: 999,
          background: t.bg,
          color: t.fg,
          boxShadow: `0 0 0 12px color-mix(in srgb, ${t.fg} ${t.ring}%, transparent)`,
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          marginBottom: 28,
        }}
      >
        <Icon name={icon} size={34} />
      </span>
      <h1 role="status" style={{ margin: 0, fontSize: 28, lineHeight: "34px", fontWeight: 600, letterSpacing: -0.8 }}>
        {title}
      </h1>
      {children}
    </div>
  );
}

export function LinkText({ children }: { children: ReactNode }) {
  return <p style={{ margin: "10px 0 0 0", fontSize: 15, lineHeight: "22px", color: "var(--web-muted)" }}>{children}</p>;
}

export function LinkHint({ children, top = 16 }: { children: ReactNode; top?: number }) {
  return <span style={{ marginTop: top, fontSize: 13, lineHeight: "18px", color: "var(--web-caption)" }}>{children}</span>;
}

type ButtonKind = "primary" | "danger" | "ink" | "outline";

/** Full-width pill. `href` makes it a link, otherwise a button. */
export function LinkButton({ kind, children, href, onClick, disabled, first = true }: { kind: ButtonKind; children: ReactNode; href?: string; onClick?: () => void; disabled?: boolean; first?: boolean }) {
  const className = `link-btn link-btn-${kind}`;
  const style = { marginTop: first ? 28 : 8 };
  if (href) {
    return href.startsWith("/") ? (
      <Link href={href} className={className} style={style}>
        {children}
      </Link>
    ) : (
      <a href={href} className={className} style={style} onClick={onClick}>
        {children}
      </a>
    );
  }
  return (
    <button type="button" className={className} style={style} onClick={onClick} disabled={disabled}>
      {children}
    </button>
  );
}

export function Strong({ children }: { children: ReactNode }) {
  return <strong style={{ color: "var(--web-ink)" }}>{children}</strong>;
}
