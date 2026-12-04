import { Bento } from "@/components/home/bento";
import { Cta } from "@/components/home/cta";
import { Faq } from "@/components/home/faq";
import { Hero } from "@/components/home/hero";
import { Marquee } from "@/components/home/marquee";
import { Privacy } from "@/components/home/privacy";
import { Quick } from "@/components/home/quick";
import { Showcase } from "@/components/home/showcase";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { loadFaq } from "@/lib/faq-source";

export default async function Home() {
  const faq = await loadFaq("web_home");
  return (
    <>
      <SiteHeader />
      <main>
        <Hero />
        <Marquee />
        <Quick />
        <Showcase />
        <Bento />
        <Privacy />
        <Faq items={faq} />
        <Cta />
      </main>
      <SiteFooter />
    </>
  );
}
