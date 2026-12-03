import type { Metadata } from "next";
import { LegalPage } from "@/components/legal-page";
import { loadLegal } from "@/lib/legal";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Điều khoản sử dụng",
  robots: site.legalFinal ? undefined : { index: false, follow: true },
};

export default function TermsPage() {
  return <LegalPage heading="Điều khoản sử dụng" doc={loadLegal("terms-of-service")} />;
}
