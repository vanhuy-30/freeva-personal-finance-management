import type { Metadata } from "next";
import { ResetPasswordFlow } from "@/components/flows/reset-password-flow";
import { LinkShell } from "@/components/link/link-card";

export const metadata: Metadata = { title: "Đặt lại mật khẩu", robots: { index: false, follow: false }, referrer: "no-referrer" };

export default function ResetPasswordPage() {
  return (
    <LinkShell>
      <ResetPasswordFlow />
    </LinkShell>
  );
}
