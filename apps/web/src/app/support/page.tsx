import type { Metadata } from "next";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { SupportContent } from "@/components/support/support-content";
import { loadFaq } from "@/lib/faq-source";

export const metadata: Metadata = {
  title: "Hỏi đáp",
  description: "Câu hỏi thường gặp khi dùng Freeva và cách liên hệ với chúng tôi.",
};

export default async function SupportPage() {
  const faq = await loadFaq("web_support");
  return (
    <>
      <SiteHeader active="support" />
      <SupportContent faq={faq} />
      <SiteFooter />
    </>
  );
}
