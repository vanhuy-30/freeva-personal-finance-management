"use client";

import { useEffect, useState } from "react";
import { postApi } from "@/lib/api";
import { routes } from "@/lib/site";
import { LinkButton, LinkCard, LinkText, Strong } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkCopy, useLinkToken } from "./use-link-token";

type State =
  | { name: "checking" }
  | { name: "confirm"; email: string }
  | { name: "deleting"; email: string }
  | { name: "done" }
  | { name: "expired" }
  | { name: "error"; retry: "check" | "delete"; email?: string; limited: boolean };

async function checkLink(token: string): Promise<State> {
  const { status, body } = await postApi("/v1/account/deletion-requests/check", { token });
  if (status === 200 && typeof body?.email === "string") return { name: "confirm", email: body.email };
  if (status === 400) return { name: "expired" };
  return { name: "error", retry: "check", limited: status === 429 };
}

/** W1 · 5b–5c. Opening the link only checks it; deletion needs the explicit tap. */
export function DeleteConfirmFlow() {
  const token = useLinkToken();
  const { copy } = useLinkCopy();
  const t = copy.deletion;
  const [state, setState] = useState<State>({ name: "checking" });

  useEffect(() => {
    if (token) void checkLink(token).then(setState);
  }, [token]);

  const check = (value: string) => {
    setState({ name: "checking" });
    void checkLink(value).then(setState);
  };

  const remove = async (email: string) => {
    if (!token) return;
    setState({ name: "deleting", email });
    const { status } = await postApi("/v1/account/deletion-requests/confirm", { token });
    if (status === 204) setState({ name: "done" });
    else if (status === 400) setState({ name: "expired" });
    else setState({ name: "error", retry: "delete", email, limited: status === 429 });
  };

  if (token === undefined) return <LinkCard tone="red" icon="alert" title="Freeva" busy />;
  if (token === null) return <InvalidLink title={copy.invalidTitle} text={t.invalid} />;
  if (state.name === "checking") return <LinkCard tone="red" icon="alert" title={t.checking} busy />;
  switch (state.name) {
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
          <LinkButton kind="ink" href={routes.deleteAccount}>
            {t.resend}
          </LinkButton>
        </LinkCard>
      );
    case "error":
      return (
        <LinkCard tone="amber" icon="clock" title={state.limited ? copy.limitedTitle : t.errorTitle}>
          <LinkText>{state.limited ? copy.limitedText : copy.errorText}</LinkText>
          <LinkButton kind="primary" onClick={() => (state.retry === "delete" && state.email ? remove(state.email) : check(token))}>
            {copy.retry}
          </LinkButton>
        </LinkCard>
      );
    default: {
      const deleting = state.name === "deleting";
      return (
        <LinkCard tone="red" icon="alert" title={t.question} busy={deleting}>
          <LinkText>
            {t.warningBefore}
            <Strong>{state.email}</Strong>
            {t.warningAfter}
          </LinkText>
          <LinkButton kind="danger" onClick={() => remove(state.email)} disabled={deleting}>
            {deleting ? t.busy : t.button}
          </LinkButton>
          <LinkButton kind="outline" href={routes.home} first={false}>
            {t.keep}
          </LinkButton>
        </LinkCard>
      );
    }
  }
}
