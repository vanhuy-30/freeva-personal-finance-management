"use client";

import { useState } from "react";
import { LinkButton, LinkCard, LinkHint, LinkText } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkCopy, useLinkToken } from "./use-link-token";

/** Same scheme the app registers (iOS Info.plist, AndroidManifest). */
const APP_SCHEME = "freeva";

/**
 * A2 · 11. With the app installed, Universal / App Links open it straight from the email and this
 * page never shows; otherwise the button hands the token to the app through its custom scheme.
 */
export function ResetPasswordFlow() {
  const token = useLinkToken();
  const { copy } = useLinkCopy();
  const t = copy.reset;
  const [noApp, setNoApp] = useState(false);
  if (token === undefined) return <LinkCard tone="blue" icon="phone" title="Freeva" busy />;
  if (token === null) return <InvalidLink title={copy.invalidTitle} text={t.invalid} />;
  const open = () => {
    window.setTimeout(() => {
      if (!document.hidden) setNoApp(true);
    }, 1800);
  };
  return (
    <LinkCard tone="blue" icon="phone" title={t.title}>
      <LinkText>{t.intro}</LinkText>
      <LinkButton kind="primary" href={`${APP_SCHEME}://reset-password?token=${encodeURIComponent(token)}`} onClick={open}>
        {t.button}
      </LinkButton>
      {noApp ? <LinkHint>{t.noApp}</LinkHint> : null}
    </LinkCard>
  );
}
