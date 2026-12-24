import Image from "next/image";
import Link from "next/link";
import { routes } from "@/lib/site";

/** Freeva lockup (symbol + wordmark), linked to the home page. Source: docs/brand/freeva-logo-lockup.png (2172×724). */
export function Logo({ height = 28, preload = false, label = "Freeva, về trang chủ" }: { height?: number; preload?: boolean; label?: string }) {
  return (
    <Link href={routes.home} aria-label={label} style={{ display: "flex", alignItems: "center" }}>
      <Image src="/brand/freeva-logo-lockup.png" alt="Freeva" width={Math.round((height * 2172) / 724)} height={height} preload={preload} />
    </Link>
  );
}
