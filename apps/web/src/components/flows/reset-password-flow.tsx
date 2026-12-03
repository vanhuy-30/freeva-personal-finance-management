"use client";

import { useState } from "react";
import { LinkButton, LinkCard, LinkHint, LinkText } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkToken } from "./use-link-token";

/** Same scheme the app registers (iOS Info.plist, AndroidManifest). */
const APP_SCHEME = "freeva";

/**
 * A2 · 11. With the app installed, Universal / App Links open it straight from the email and this
 * page never shows; otherwise the button hands the token to the app through its custom scheme.
 */
export function ResetPasswordFlow() {
  const token = useLinkToken();
  const [noApp, setNoApp] = useState(false);
  if (token === undefined) return <LinkCard tone="blue" icon="phone" title="Đặt lại mật khẩu" busy />;
  if (token === null) return <InvalidLink hint="hoặc yêu cầu gửi email mới trong ứng dụng Freeva." />;
  const open = () => {
    window.setTimeout(() => {
      if (!document.hidden) setNoApp(true);
    }, 1800);
  };
  return (
    <LinkCard tone="blue" icon="phone" title="Đặt lại mật khẩu">
      <LinkText>Mở ứng dụng Freeva trên điện thoại này để đặt mật khẩu mới.</LinkText>
      <LinkButton kind="primary" href={`${APP_SCHEME}://reset-password?token=${encodeURIComponent(token)}`} onClick={open}>
        Mở Freeva
      </LinkButton>
      {noApp ? <LinkHint>Chưa mở được? Hãy cài ứng dụng Freeva, hoặc mở lại link trong email trên điện thoại đã cài.</LinkHint> : null}
    </LinkCard>
  );
}
