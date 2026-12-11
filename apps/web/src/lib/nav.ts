/**
 * Main navigation of the public site (WA-P2-106). Kept free of imports so the Node test runner can load it;
 * hrefs match `routes` in ./site.
 */
export type NavKey = "features" | "privacy" | "support";

export const mainNav: readonly { href: string; label: string; key: NavKey }[] = [
  { href: "/#features", label: "Tính năng", key: "features" },
  { href: "/#privacy", label: "Riêng tư", key: "privacy" },
  { href: "/support", label: "Hỏi đáp", key: "support" },
];

export const downloadLink = { href: "/#download", label: "Tải app" } as const;
