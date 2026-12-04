import Link from "next/link";
import { redirect } from "next/navigation";
import { staffFetch } from "../../lib/staff_api";
import { IconLogOut } from "../icons";
import { signOut } from "../login/actions";
import { AdminBadge } from "../ui";
import { MobileNav } from "./mobile_nav";
import { SidebarNav } from "./sidebar_nav";

export const dynamic = "force-dynamic";

// WA-P2-105 · shell from the W2 boards: 260px white sidebar, content on the subtle background.
export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  // BE-P7-E03: no cookie → staffFetch sends to /login; a session the API ended (signed out,
  // expired, password reset) → /login too. A network blip still shows the page without the email.
  const response = await staffFetch("/api/admin/sessions/current");
  if (response?.status === 401) redirect("/login");
  const email = response?.ok ? (((await response.json()) as { email?: unknown }).email ?? null) : null;
  const staffEmail = typeof email === "string" ? email : null;

  return (
    <div className="ad-shell flex min-h-screen" style={{ background: "var(--color-bg-subtle)", color: "var(--color-text-primary)" }}>
      <aside
        className="ad-side sticky top-0 flex h-screen flex-col"
        style={{
          width: 260,
          flexShrink: 0,
          background: "var(--color-bg-surface)",
          borderRight: "1px solid var(--color-border-default)",
          padding: "22px 16px",
          gap: 24,
        }}
      >
        <Link
          href="/"
          className="flex items-center"
          style={{ gap: 10, padding: "0 8px", height: 40, color: "var(--color-text-primary)", textDecoration: "none" }}
        >
          <span style={{ fontSize: 20, fontWeight: 600, letterSpacing: "-0.5px" }}>Freeva</span>
          <AdminBadge style={{ marginLeft: "auto" }} />
        </Link>
        <SidebarNav />
        <StaffCard email={staffEmail} />
      </aside>
      <MobileNav>
        <SidebarNav />
        <StaffCard email={staffEmail} />
      </MobileNav>
      <main className="ad-main flex min-w-0 grow flex-col" style={{ padding: "32px 40px 48px 40px", gap: 24 }}>
        {children}
      </main>
    </div>
  );
}

/** Shared by the sidebar and the phone menu: who is signed in, and sign out. */
function StaffCard({ email }: { email: string | null }) {
  return (
    <div className="flex flex-col" style={{ marginTop: "auto", gap: 12 }}>
      <div
        className="flex items-center"
        style={{ gap: 10, padding: 12, borderRadius: 14, background: "var(--color-bg-subtle)" }}
      >
        <span
          className="flex items-center justify-center"
          style={{
            width: 36,
            height: 36,
            borderRadius: 999,
            background: "var(--color-brand-primary)",
            color: "var(--color-text-on-action)",
            fontSize: 14,
            fontWeight: 600,
          }}
          aria-hidden="true"
        >
          {email ? email[0].toUpperCase() : "Q"}
        </span>
        <span className="flex min-w-0 flex-col">
          <span style={{ fontSize: 14, fontWeight: 600 }}>Quản trị viên</span>
          {email ? (
            <span className="truncate" style={{ fontSize: 12, color: "var(--color-text-disabled)" }} title={email}>
              {email}
            </span>
          ) : null}
        </span>
        <form action={signOut} style={{ marginLeft: "auto" }}>
          <button
            type="submit"
            aria-label="Đăng xuất"
            title="Đăng xuất"
            className="flex items-center justify-center"
            style={{
              width: 36,
              height: 36,
              borderRadius: 10,
              border: "none",
              background: "transparent",
              color: "var(--color-text-secondary)",
              cursor: "pointer",
            }}
          >
            <IconLogOut />
          </button>
        </form>
      </div>
    </div>
  );
}
