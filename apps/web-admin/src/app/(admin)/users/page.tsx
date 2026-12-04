import { staffFetch } from "../../../lib/staff_api";
import { PageHeader } from "../../ui";
import { UserLookupForm, type RecentLookup } from "./user_lookup_form";

export const metadata = { title: "Người dùng · Freeva Admin" };

// WA-P2-105 · board AdUsers.dc.html; WA-P7-E01 adds the recent lookups and the support actions.
export default async function UsersPage() {
  const response = await staffFetch("/api/admin/user-lookups");
  const body = response?.ok ? ((await response.json().catch(() => null)) as { items: RecentLookup[] } | null) : null;
  return (
    <>
      <PageHeader title="Người dùng" subtitle="Tra cứu một tài khoản để hỗ trợ." />
      <UserLookupForm recent={body?.items ?? null} />
    </>
  );
}
