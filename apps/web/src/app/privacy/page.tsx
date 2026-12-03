import type { Metadata } from "next";
import { LegalPage } from "@/components/legal-page";
import { loadLegal } from "@/lib/legal";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Chính sách bảo mật",
  robots: site.legalFinal ? undefined : { index: false, follow: true },
};

export default function PrivacyPolicyPage() {
  return <LegalPage heading="Chính sách bảo mật" doc={loadLegal("privacy-policy")} />;
}
