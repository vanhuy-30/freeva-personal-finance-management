import type { ReactNode } from "react";

/** Light sky band at the top of inner pages (boards W1 · 2–4). */
export function PageHero({ center = false, children }: { center?: boolean; children: ReactNode }) {
  return (
    <section className="page-hero">
      <div className="wrap" style={{ paddingTop: center ? 88 : 80, paddingBottom: center ? 80 : 72, display: "flex", flexDirection: "column", gap: center ? 20 : 12, ...(center ? { alignItems: "center", textAlign: "center" } : {}) }}>
        {children}
      </div>
    </section>
  );
}
