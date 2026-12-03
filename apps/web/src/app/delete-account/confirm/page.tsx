import type { Metadata } from "next";
import { DeleteConfirmFlow } from "@/components/flows/delete-confirm-flow";
import { LinkShell } from "@/components/link/link-card";

export const metadata: Metadata = { title: "Xác nhận xoá tài khoản", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function DeleteConfirmPage() {
  return (
    <LinkShell>
      <DeleteConfirmFlow />
    </LinkShell>
  );
}
