"use client";
import Link from "next/link";
import { useId, useRef, useState } from "react";
import { downloadLink, mainNav, type NavKey } from "@/lib/nav";
import { Icon } from "./icon";

/**
 * ☰ menu for narrow screens: a native popover (light dismiss, Esc, top layer). Closes after a link is chosen,
 * since the sticky header would keep it over the page. Browsers without the Popover API fall back to a class toggle.
 */
export function NavMenu({ active }: { active?: NavKey }) {
  const id = useId();
  const ref = useRef<HTMLUListElement>(null);
  // null while the native popover is in charge (or not yet clicked); a boolean once the fallback toggle runs.
  const [fallbackOpen, setFallbackOpen] = useState<boolean | null>(null);
  const toggle = () => {
    if (!Object.hasOwn(HTMLElement.prototype, "popover")) setFallbackOpen((o) => !o);
  };
  const close = () => {
    if (fallbackOpen === null) ref.current?.hidePopover();
    else setFallbackOpen(false);
  };
  return (
    <nav className="only-md nav-menu" aria-label="Điều hướng chính">
      <button
        type="button"
        className="nav-menu-btn"
        aria-label="Mở menu"
        aria-controls={id}
        popoverTarget={id}
        onClick={toggle}
        aria-expanded={fallbackOpen ?? undefined}
      >
        <Icon name="menu" size={20} />
      </button>
      <ul ref={ref} id={id} popover="auto" className={`nav-pop${fallbackOpen ? " is-open" : ""}`}>
        {[...mainNav, downloadLink].map((l) => (
          <li key={l.label}>
            <Link href={l.href} onClick={close} aria-current={"key" in l && l.key === active ? "page" : undefined}>
              {l.label}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
