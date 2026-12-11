/** Ease-out cubic over [0, 1]; inputs outside the range are clamped. */
export function easeOutCubic(p: number): number {
  const t = Math.min(1, Math.max(0, p));
  return 1 - Math.pow(1 - t, 3);
}

/** Whole number with Vietnamese thousands dots ("4.131.000"); no currency sign. */
export function formatVnd(n: number): string {
  const sign = n < 0 ? "-" : "";
  return sign + String(Math.round(Math.abs(n))).replace(/\B(?=(\d{3})+(?!\d))/g, ".");
}
