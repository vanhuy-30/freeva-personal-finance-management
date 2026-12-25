"use client";

import { useSyncExternalStore } from "react";
import { linkCopy, type LinkCopy } from "@/lib/link-copy";
import { langFromHash, tokenFromHash, type Lang } from "@/lib/link-token";

function subscribe(onChange: () => void) {
  window.addEventListener("hashchange", onChange);
  return () => window.removeEventListener("hashchange", onChange);
}

/**
 * The emailed token from the URL fragment: undefined while rendering on the server, null if
 * missing or malformed. A new fragment in the same tab re-renders, so the state matches the link.
 */
export function useLinkToken(): string | null | undefined {
  const hash = useHash();
  return hash === null ? undefined : tokenFromHash(hash);
}

/** The email's language and its words; `lang` is undefined while rendering on the server. */
export function useLinkCopy(): { lang: Lang | undefined; copy: LinkCopy } {
  const hash = useHash();
  const lang = hash === null ? undefined : langFromHash(hash);
  return { lang, copy: linkCopy[lang ?? "vi"] };
}

function useHash(): string | null {
  return useSyncExternalStore(subscribe, () => window.location.hash, () => null);
}
