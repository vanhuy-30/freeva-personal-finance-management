"use client";

import { useLayoutEffect, type ReactNode } from "react";
import { useLinkCopy } from "../flows/use-link-token";
import { LinkShell } from "./link-card";

/**
 * `LinkShell` in the language of the email that opened the page. The page is static, so the tab
 * title, `<html lang>` and the root layout's skip link are switched here and put back on leaving.
 */
export function EmailLinkShell({ page, children }: { page: "verify" | "reset" | "deletion"; children: ReactNode }) {
  const { lang, copy } = useLinkCopy();

  // A layout effect, so the observer is gone before the next page's title can reach it.
  useLayoutEffect(() => {
    if (lang !== "en") return;
    const root = document.documentElement;
    const skip = document.querySelector(".skip-link");
    const before = { lang: root.lang, skip: skip?.textContent ?? "" };
    root.lang = lang;
    if (skip) skip.textContent = copy.skip;
    // Next writes the static (Vietnamese) title again after hydration, so keep ours in place.
    const title = `${copy[page].title} · Freeva`;
    const keepTitle = () => {
      if (document.title !== title) document.title = title;
    };
    keepTitle();
    const head = new MutationObserver(keepTitle);
    head.observe(document.head, { childList: true, subtree: true, characterData: true });
    return () => {
      head.disconnect();
      root.lang = before.lang;
      if (skip) skip.textContent = before.skip;
    };
  }, [lang, copy, page]);

  return <LinkShell lang={lang}>{children}</LinkShell>;
}
