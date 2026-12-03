import type { Metadata } from "next";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { SupportContent } from "@/components/support/support-content";

export const metadata: Metadata = {
  title: "Hỏi đáp",
  description: "Câu hỏi thường gặp khi dùng Freeva và cách liên hệ với chúng tôi.",
};

export default function SupportPage() {
  return (
    <>
      <SiteHeader active="support" />
      <SupportContent />
      <SiteFooter />
    </>
  );
}
