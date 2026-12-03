"use client";

import { useSyncExternalStore } from "react";
import { tokenFromHash } from "@/lib/link-token";

function subscribe(onChange: () => void) {
  window.addEventListener("hashchange", onChange);
  return () => window.removeEventListener("hashchange", onChange);
}

/**
 * The emailed token from the URL fragment: undefined while rendering on the server, null if
 * missing or malformed. A new fragment in the same tab re-renders, so the state matches the link.
 */
export function useLinkToken(): string | null | undefined {
  const hash = useSyncExternalStore(subscribe, () => window.location.hash, () => null);
  return hash === null ? undefined : tokenFromHash(hash);
}
