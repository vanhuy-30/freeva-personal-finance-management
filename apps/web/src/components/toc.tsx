"use client";

import { useEffect, useState } from "react";
import type { TocItem } from "@/lib/markdown";

/** Sticky table of contents that highlights the section being read. */
export function Toc({ items }: { items: TocItem[] }) {
  const [active, setActive] = useState(items[0]?.id);
  useEffect(() => {
    const headings = items.map((i) => document.getElementById(i.id)).filter((el): el is HTMLElement => el !== null);
    const observer = new IntersectionObserver(
      (entries) => {
        const visible = entries.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top);
        if (visible[0]) setActive(visible[0].target.id);
      },
      { rootMargin: "0px 0px -70% 0px" },
    );
    headings.forEach((h) => observer.observe(h));
    return () => observer.disconnect();
  }, [items]);
  return (
    <nav className="toc" aria-label="Mục lục" style={{ position: "sticky", top: "calc(var(--web-header-h) + 24px)", display: "flex", flexDirection: "column", gap: 2, maxHeight: "calc(100vh - var(--web-header-h) - 48px)", overflowY: "auto", scrollbarWidth: "thin" }}>
      <span style={{ fontSize: 14, lineHeight: "20px", fontWeight: 600, color: "var(--web-ink)", padding: "0 12px 10px 12px" }}>Mục lục</span>
      {items.map((i) => (
        <a key={i.id} href={`#${i.id}`} className={i.id === active ? "on" : undefined} aria-current={i.id === active ? "location" : undefined}>
          {i.title}
        </a>
      ))}
    </nav>
  );
}
