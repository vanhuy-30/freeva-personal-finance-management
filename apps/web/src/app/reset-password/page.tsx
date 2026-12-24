import type { Metadata } from "next";
import { ResetPasswordFlow } from "@/components/flows/reset-password-flow";
import { EmailLinkShell } from "@/components/link/email-link-shell";

export const metadata: Metadata = { title: "Đặt lại mật khẩu", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function ResetPasswordPage() {
  return (
    <EmailLinkShell page="reset">
      <ResetPasswordFlow />
    </EmailLinkShell>
  );
}
