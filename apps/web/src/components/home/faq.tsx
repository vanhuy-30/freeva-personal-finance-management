import Link from "next/link";
import type { FaqPair } from "@/lib/faq";
import { routes } from "@/lib/site";
import { Icon } from "../icon";

/** Home FAQ; items come from the API (WA-P7-E01). Hidden when staff leave none for the home page. */
export function Faq({ items }: { items: FaqPair[] }) {
  if (items.length === 0) return null;
  return (
    <section className="faq">
      <div className="wrap faq-in">
        <div className="sec-head" data-reveal>
          <h2>Câu hỏi thường gặp</h2>
          <Link className="faq-more" href={routes.support}>
            Xem thêm ở trang Hỏi đáp
          </Link>
        </div>
        <div className="faq-list" data-reveal>
          {items.map(([q, a], n) => (
            <details key={q} open={n === 0}>
              <summary>
                {q}
                <span className="chev">
                  <Icon name="chev" size={18} />
                </span>
              </summary>
              <p>{a}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
