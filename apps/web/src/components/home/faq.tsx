import Link from "next/link";
import type { FaqPair } from "@/lib/faq";
import { routes } from "@/lib/site";
import { Icon } from "../icon";

/** Home FAQ; items come from the API (WA-P7-E01). Hidden when staff leave none for the home page. */
export function Faq({ items }: { items: FaqPair[] }) {
  if (items.length === 0) return null;
  return (
    <section style={{ background: "var(--web-white)" }}>
      <div className="wrap sec split faq-wrap">
        <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
          <h2 className="sec-h2">Bạn đang thắc mắc?</h2>
          <p className="sec-p">
            Còn câu hỏi khác thì ghé <Link href={routes.support}>trang Hỏi đáp</Link> nhé.
          </p>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          {items.map(([q, a], n) => (
            <details key={q} open={n === 0} style={{ background: "var(--web-white)", borderRadius: 24, padding: "0 24px", border: "1px solid var(--web-line)" }}>
              <summary style={{ minHeight: 72, display: "flex", alignItems: "center", justifyContent: "space-between", gap: 16, fontSize: 17, fontWeight: 600, padding: "12px 0" }}>
                {q}
                <span className="chev" style={{ width: 36, height: 36, borderRadius: 999, background: "var(--color-tint-blue)", display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0, transition: "transform 150ms" }}>
                  <Icon name="chev" size={18} />
                </span>
              </summary>
              <p style={{ margin: "0 0 22px 0", fontSize: 16, lineHeight: "26px", color: "var(--web-muted)" }}>{a}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
