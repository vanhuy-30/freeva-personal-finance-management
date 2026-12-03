import { PageHeader } from "../../ui";
import { UserLookupForm } from "./user_lookup_form";

export const metadata = { title: "Người dùng · Freeva Admin" };

// WA-P2-105 · board AdUsers.dc.html
export default function UsersPage() {
  return (
    <>
      <PageHeader title="Người dùng" subtitle="Tra cứu một tài khoản để hỗ trợ." />
      <UserLookupForm />
    </>
  );
}
