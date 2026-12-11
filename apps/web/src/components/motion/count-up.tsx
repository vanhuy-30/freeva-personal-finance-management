"use client";
import { useEffect, useRef, useState } from "react";
import { easeOutCubic, formatVnd } from "@/lib/count";

/** Visible this long after load means the final number has already been read: don't drop it back to 0. */
const SETTLED_MS = 1200;

/** Shows `to` (server render, no JS, reduced motion); counts up from 0 once visible when motion is allowed. */
export function CountUp({ to, ms = 1400 }: { to: number; ms?: number }) {
  const ref = useRef<HTMLSpanElement>(null);
  const [value, setValue] = useState(to);
  useEffect(() => {
    const el = ref.current;
    if (!el || matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    let raf = 0;
    let firstCallback = true;
    const io = new IntersectionObserver(([entry]) => {
      const onScreenAtMount = firstCallback && entry.isIntersecting;
      firstCallback = false;
      if (!entry.isIntersecting) return;
      io.disconnect();
      // Hydrated late while already on screen: the final number has been shown, keep it.
      if (onScreenAtMount && performance.now() > SETTLED_MS) return;
      const start = performance.now();
      const tick = (now: number) => {
        const p = (now - start) / ms;
        setValue(Math.round(to * easeOutCubic(p)));
        if (p < 1) raf = requestAnimationFrame(tick);
      };
      setValue(0);
      raf = requestAnimationFrame(tick);
    });
    io.observe(el);
    return () => {
      io.disconnect();
      cancelAnimationFrame(raf);
    };
  }, [to, ms]);
  return (
    <span ref={ref} className="num">
      {formatVnd(value)}
    </span>
  );
}
