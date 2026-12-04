import { HOME_FAQ, SUPPORT_FAQ, parseFaq, type FaqPair, type FaqPlacement } from "./faq";
import { apiBase } from "./site";

/** How often a page re-reads the FAQ after staff publish a change (seconds). */
const REFRESH_SECONDS = 300;
const FALLBACK: Record<FaqPlacement, FaqPair[]> = { web_support: SUPPORT_FAQ, web_home: HOME_FAQ };

/** Published FAQ for one page (WA-P7-E01). API down or odd answer → the built-in list. */
export async function loadFaq(placement: FaqPlacement): Promise<FaqPair[]> {
  try {
    const res = await fetch(`${apiBase}/api/v1/faq?placement=${placement}&locale=vi`, {
      next: { revalidate: REFRESH_SECONDS },
      signal: AbortSignal.timeout(4000),
    });
    if (!res.ok) return FALLBACK[placement];
    return parseFaq(await res.json()) ?? FALLBACK[placement];
  } catch {
    return FALLBACK[placement];
  }
}
