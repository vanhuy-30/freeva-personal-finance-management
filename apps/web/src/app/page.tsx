import { Band } from "@/components/home/band";
import { Download } from "@/components/home/download";
import { Faq } from "@/components/home/faq";
import { Features } from "@/components/home/features";
import { Hero } from "@/components/home/hero";
import { Privacy } from "@/components/home/privacy";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { Reveal } from "@/components/motion/reveal";
import { loadFaq } from "@/lib/faq-source";
import "@/components/home/home.css";

export default async function Home() {
  const faq = await loadFaq("web_home");
  return (
    <>
      <SiteHeader />
      <Reveal>
        <main id="main" className="home">
          <Hero />
          <Band />
          <Features />
          <Privacy />
          <Faq items={faq} />
          <Download />
        </main>
      </Reveal>
      <SiteFooter />
    </>
  );
}
