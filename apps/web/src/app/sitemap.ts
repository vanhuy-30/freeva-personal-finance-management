import type { MetadataRoute } from "next";
import { routes, site } from "@/lib/site";

export default function sitemap(): MetadataRoute.Sitemap {
  const pages = [routes.home, routes.support, routes.deleteAccount, ...(site.legalFinal ? [routes.terms, routes.privacyPolicy] : [])];
  return pages.map((path) => ({ url: new URL(path, site.url).toString() }));
}
