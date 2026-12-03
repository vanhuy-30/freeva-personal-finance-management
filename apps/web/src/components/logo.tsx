import Image from "next/image";
import Link from "next/link";
import { routes } from "@/lib/site";

export function Logo({ size = 34, fontSize = 21 }: { size?: number; fontSize?: number }) {
  return (
    <Link
      href={routes.home}
      aria-label="Freeva, về trang chủ"
      style={{ display: "flex", alignItems: "center", gap: 10, textDecoration: "none", color: "var(--web-ink)" }}
    >
      <Image src="/brand/freeva-symbol.png" alt="" width={size} height={size} priority />
      <span style={{ fontSize, fontWeight: 600, letterSpacing: -0.5 }}>Freeva</span>
    </Link>
  );
}
