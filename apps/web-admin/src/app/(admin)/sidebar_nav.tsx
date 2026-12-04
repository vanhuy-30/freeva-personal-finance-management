"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  IconDashboard,
  IconFile,
  IconHistory,
  IconMessage,
  IconSliders,
  IconSparkles,
  IconUsers,
} from "../icons";

// WA-P2-105: sidebar items in board order (AdHome.dc.html).
const ITEMS = [
  { href: "/", label: "Tổng quan", icon: <IconDashboard /> },
  { href: "/users", label: "Người dùng", icon: <IconUsers /> },
  { href: "/config", label: "Cờ và cấu hình", icon: <IconSliders /> },
  { href: "/feedback", label: "Góp ý", icon: <IconMessage /> },
  { href: "/suggestions", label: "Gợi ý danh mục", icon: <IconSparkles /> },
  { href: "/content", label: "Nội dung", icon: <IconFile /> },
  { href: "/audit", label: "Nhật ký", icon: <IconHistory /> },
] as const;

export function SidebarNav() {
  const pathname = usePathname();
  return (
    <nav aria-label="Điều hướng admin" className="flex flex-col" style={{ gap: 4 }}>
      {ITEMS.map((item) => {
        const current = item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
        return (
          <Link
            key={item.href}
            href={item.href}
            className={current ? "ad-nav on" : "ad-nav"}
            aria-current={current ? "page" : undefined}
          >
            {item.icon}
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}
