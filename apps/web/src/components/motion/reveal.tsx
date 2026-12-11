"use client";
import { useEffect, useRef, useState, type ReactNode } from "react";

/**
 * Fades [data-reveal] descendants in as they scroll into view. Hiding only starts once this has mounted
 * (`reveal-ready`), so without JavaScript every section stays visible.
 */
export function Reveal({ children }: { children: ReactNode }) {
  const ref = useRef<HTMLDivElement>(null);
  const [ready, setReady] = useState(false);
  useEffect(() => {
    const root = ref.current;
    if (!root || matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const io = new IntersectionObserver(
      (entries) => {
        for (const e of entries) {
          if (e.isIntersecting) {
            e.target.classList.add("is-in");
            io.unobserve(e.target);
          }
        }
      },
      // threshold 0: an element taller than the viewport (e.g. at 400% zoom) must still reveal.
      { rootMargin: "0px 0px -12% 0px", threshold: 0 },
    );
    const vh = window.innerHeight;
    root.querySelectorAll("[data-reveal]").forEach((el) => {
      // Already on screen when we mount (e.g. landing on /#privacy): leave it shown instead of hiding and fading back.
      const r = el.getBoundingClientRect();
      if (r.top < vh && r.bottom > 0) el.classList.add("is-in");
      else io.observe(el);
    });
    setReady(true);
    return () => io.disconnect();
  }, []);
  return (
    <div ref={ref} className={ready ? "reveal-ready" : undefined}>
      {children}
    </div>
  );
}
