import type { Metadata } from "next";
import { VerifyEmailFlow } from "@/components/flows/verify-email-flow";
import { LinkShell } from "@/components/link/link-card";

export const metadata: Metadata = { title: "Xác nhận email", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function VerifyEmailPage() {
  return (
    <LinkShell>
      <VerifyEmailFlow />
    </LinkShell>
  );
}
