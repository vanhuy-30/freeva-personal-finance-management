import type { Metadata } from "next";
import { VerifyEmailFlow } from "@/components/flows/verify-email-flow";
import { EmailLinkShell } from "@/components/link/email-link-shell";

export const metadata: Metadata = { title: "Xác thực email", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function VerifyEmailPage() {
  return (
    <EmailLinkShell page="verify">
      <VerifyEmailFlow />
    </EmailLinkShell>
  );
}
