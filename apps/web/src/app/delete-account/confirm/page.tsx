import type { Metadata } from "next";
import { DeleteConfirmFlow } from "@/components/flows/delete-confirm-flow";
import { EmailLinkShell } from "@/components/link/email-link-shell";

export const metadata: Metadata = { title: "Xác nhận xoá tài khoản", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function DeleteConfirmPage() {
  return (
    <EmailLinkShell page="deletion">
      <DeleteConfirmFlow />
    </EmailLinkShell>
  );
}
