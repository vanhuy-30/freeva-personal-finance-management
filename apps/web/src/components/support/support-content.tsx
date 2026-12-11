"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import type { FaqPair } from "@/lib/faq";
import { routes, site } from "@/lib/site";
import { TintIcon, type Tone } from "../app-mock";
import { Icon, type IconName } from "../icon";
import { PageHero } from "../page-hero";

/** Lowercase and drop Vietnamese tone marks so "xoa" finds "Xoá". */
function fold(text: string): string {
  return text.normalize("NFD").replace(/[̀-ͯ]/g, "").replace(/đ/g, "d").replace(/Đ/g, "D").toLowerCase();
}

function HelpRow({ icon, tone, title, text, href }: { icon: IconName; tone: Tone; title: string; text: string; href?: string }) {
  const body = (
    <>
      <TintIcon icon={icon} tone={tone} size={40} iconSize={18} round={false} />
      <span style={{ display: "flex", flexDirection: "column", gap: 4 }}>
        <span style={{ fontSize: 15, fontWeight: 600 }}>{title}</span>
        <span style={{ fontSize: 14, lineHeight: "20px", color: "var(--web-muted)" }}>{text}</span>
      </span>
    </>
  );
  const style = { display: "flex", gap: 14, alignItems: "flex-start", padding: "16px 0", borderTop: "1px solid var(--web-line)", textDecoration: "none", color: "inherit" } as const;
  if (!href) return <div style={style}>{body}</div>;
  return href.startsWith("/") ? (
    <Link href={href} style={style}>
      {body}
    </Link>
  ) : (
    <a href={href} style={style}>
      {body}
    </a>
  );
}

export function SupportContent({ faq }: { faq: FaqPair[] }) {
  const [query, setQuery] = useState("");
  const items = useMemo(() => {
    const q = fold(query.trim());
    return q ? faq.filter(([question, answer]) => fold(`${question} ${answer}`).includes(q)) : faq;
  }, [query, faq]);

  return (
    <>
      <main id="main">
      <PageHero center>
        <h1 className="h1" style={{ margin: 0, fontSize: 56, lineHeight: "64px", fontWeight: 600, letterSpacing: -2 }}>Chúng tôi giúp được gì?</h1>
        <label style={{ width: "100%", maxWidth: 560, position: "relative", display: "block" }}>
          <span style={{ position: "absolute", left: 20, top: 18, color: "var(--web-caption)", display: "flex" }}>
            <Icon name="search" size={20} />
          </span>
          <input
            type="search"
            placeholder="Tìm câu hỏi"
            aria-label="Tìm câu hỏi"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            style={{ width: "100%", height: 56, borderRadius: 999, border: "1px solid var(--web-line)", background: "var(--web-white)", padding: "0 20px 0 52px", fontSize: 16, color: "var(--web-ink)" }}
          />
        </label>
      </PageHero>
      <div className="wrap stack" style={{ paddingTop: 64, paddingBottom: 120, width: "100%", display: "flex", gap: 64, alignItems: "flex-start" }}>
        <div style={{ flexGrow: 1, minWidth: 0 }}>
          <h2 style={{ margin: "0 0 8px 0", fontSize: 22, lineHeight: "28px", fontWeight: 600 }}>Câu hỏi thường gặp</h2>
          {items.map(([q, a], n) => (
            <details key={q} open={n === 0} style={{ borderTop: "1px solid var(--web-line)" }}>
              <summary style={{ minHeight: 64, display: "flex", alignItems: "center", justifyContent: "space-between", gap: 16, fontSize: 16, fontWeight: 600 }}>
                {q}
                <span className="chev" style={{ color: "var(--web-caption)", display: "flex" }}>
                  <Icon name="chev" size={20} />
                </span>
              </summary>
              <p style={{ margin: "0 0 20px 0", maxWidth: 640, fontSize: 15, lineHeight: "24px", color: "var(--web-muted)" }}>{a}</p>
            </details>
          ))}
          {items.length === 0 ? (
            <p role="status" style={{ margin: 0, padding: "20px 0", borderTop: "1px solid var(--web-line)", fontSize: 15, lineHeight: "24px", color: "var(--web-muted)" }}>
              Chưa có câu hỏi nào khớp. Thử từ khác, hoặc hỏi chúng tôi ở bên cạnh.
            </p>
          ) : null}
          <div style={{ borderTop: "1px solid var(--web-line)" }} />
        </div>
        <aside style={{ width: 340, maxWidth: "100%", flexShrink: 0, background: "var(--web-white)", border: "1px solid var(--web-line)", borderRadius: "var(--web-radius-tile)", padding: "8px 24px 12px 24px" }}>
          <h2 style={{ margin: "16px 0 12px 0", fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>Chưa thấy câu trả lời?</h2>
          <HelpRow icon="message" tone="blue" title="Góp ý trong ứng dụng" text="Cá nhân → Góp ý. Kèm ảnh chụp màn hình nếu cần." />
          {site.supportEmail ? <HelpRow icon="mail" tone="violet" title="Gửi email" text={site.supportEmail} href={`mailto:${site.supportEmail}`} /> : null}
          <HelpRow icon="trash" tone="red" title="Xoá tài khoản" text="Cách xoá trong app hoặc trên web." href={routes.deleteAccount} />
        </aside>
      </div>
      </main>
    </>
  );
}
