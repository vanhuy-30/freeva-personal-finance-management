import type { LegalDoc } from "@/lib/markdown";
import { PageHero } from "./page-hero";
import { SiteFooter } from "./site-footer";
import { SiteHeader } from "./site-header";
import { Toc } from "./toc";

export function LegalPage({ heading, doc }: { heading: string; doc: LegalDoc }) {
  const dates = [doc.effective && `Có hiệu lực từ ${doc.effective}.`, doc.updated && `Cập nhật lần cuối ${doc.updated}.`].filter(Boolean).join(" ");
  return (
    <>
      <SiteHeader />
      <main id="main">
      <PageHero>
        <h1 className="h1" style={{ margin: 0, fontSize: 56, lineHeight: "64px", fontWeight: 600, letterSpacing: -2 }}>{heading}</h1>
        {dates ? <span style={{ fontSize: 14, lineHeight: "20px", color: "var(--web-muted)" }}>{dates}</span> : null}
      </PageHero>
      <div className="wrap" style={{ paddingTop: 48, paddingBottom: 96, width: "100%" }}>
        <div className="doc">
          <Toc items={doc.toc} />
          <article style={{ maxWidth: 720, minWidth: 0 }} dangerouslySetInnerHTML={{ __html: doc.html }} />
        </div>
      </div>
      </main>
      <SiteFooter />
    </>
  );
}
