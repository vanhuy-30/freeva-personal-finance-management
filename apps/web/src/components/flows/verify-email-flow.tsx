"use client";

import { useCallback, useState } from "react";
import { postApi } from "@/lib/api";
import { LinkButton, LinkCard, LinkHint, LinkText } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkCopy, useLinkToken } from "./use-link-token";

type State = "idle" | "busy" | "done" | "expired" | "limited" | "error";

/** W1 · 6. A visit never spends the token (mail scanners open links); only the tap does. */
export function VerifyEmailFlow() {
  const token = useLinkToken();
  const { copy } = useLinkCopy();
  const t = copy.verify;
  const [state, setState] = useState<State>("idle");

  const verify = useCallback(async () => {
    if (!token) return;
    setState("busy");
    const { status } = await postApi("/v1/auth/verify-email", { token });
    setState(status === 204 ? "done" : status === 400 ? "expired" : status === 429 ? "limited" : "error");
  }, [token]);

  if (token === undefined) return <LinkCard tone="blue" icon="mail" title="Freeva" busy />;
  if (token === null) return <InvalidLink title={copy.invalidTitle} text={t.invalid} />;
  switch (state) {
    case "done":
      return (
        <LinkCard tone="green" icon="checkCircle" title={t.doneTitle}>
          <LinkText>{t.doneText}</LinkText>
        </LinkCard>
      );
    case "expired":
      return (
        <LinkCard tone="amber" icon="clock" title={copy.expiredTitle}>
          <LinkText>{t.expiredText}</LinkText>
        </LinkCard>
      );
    case "limited":
    case "error":
      return (
        <LinkCard tone="amber" icon="clock" title={state === "limited" ? copy.limitedTitle : t.errorTitle}>
          <LinkText>{state === "limited" ? copy.limitedText : copy.errorText}</LinkText>
          <LinkButton kind="primary" onClick={verify}>
            {copy.retry}
          </LinkButton>
        </LinkCard>
      );
    default:
      return (
        <LinkCard tone="blue" icon="mail" title={t.title} busy={state === "busy"}>
          <LinkText>{t.intro}</LinkText>
          <LinkButton kind="primary" onClick={verify} disabled={state === "busy"}>
            {state === "busy" ? t.busy : t.button}
          </LinkButton>
          <LinkHint>{t.once}</LinkHint>
        </LinkCard>
      );
  }
}
