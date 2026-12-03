"use client";

import Link from "next/link";
import { useEffect, useState, type MouseEvent, type ReactNode } from "react";
import { IconMenu, IconX } from "../icons";
import { AdminBadge } from "../ui";

/**
 * WA-P2-105: below 900px the sidebar is hidden (as on the boards), so phones get a top bar whose
 * menu opens the same navigation and sign-out as a drawer. Tapping a link, the backdrop or Esc closes it.
 */
export function MobileNav({ children }: { children: ReactNode }) {
  const [open, setOpen] = useState(false);

  useEffect(() => {
    if (!open) return;
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOpen(false);
    };
    document.addEventListener("keydown", onKey);
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = "";
    };
  }, [open]);

  const closeOnLink = (event: MouseEvent<HTMLDivElement>) => {
    if ((event.target as HTMLElement).closest("a")) setOpen(false);
  };

  return (
    <>
      <header className="ad-topbar">
        <Link href="/" className="flex items-center" style={{ gap: 10, color: "var(--color-text-primary)", textDecoration: "none" }}>
          <span style={{ fontSize: 19, fontWeight: 600, letterSpacing: "-0.5px" }}>Freeva</span>
          <AdminBadge />
        </Link>
        <button
          type="button"
          className="ad-icon-btn"
          aria-label="Mở menu"
          aria-expanded={open}
          aria-controls="ad-drawer"
          onClick={() => setOpen(true)}
        >
          <IconMenu />
        </button>
      </header>
      {open ? (
        <div className="ad-drawer-wrap">
          <button type="button" className="ad-backdrop" aria-label="Đóng menu" onClick={() => setOpen(false)} />
          <div id="ad-drawer" role="dialog" aria-modal="true" aria-label="Menu quản trị" className="ad-drawer" onClick={closeOnLink}>
            <div className="flex items-center justify-between" style={{ padding: "0 8px", height: 40 }}>
              <span className="flex items-center" style={{ gap: 10 }}>
                <span style={{ fontSize: 20, fontWeight: 600, letterSpacing: "-0.5px" }}>Freeva</span>
                <AdminBadge />
              </span>
              <button type="button" className="ad-icon-btn" aria-label="Đóng menu" onClick={() => setOpen(false)} autoFocus>
                <IconX />
              </button>
            </div>
            {children}
          </div>
        </div>
      ) : null}
    </>
  );
}
