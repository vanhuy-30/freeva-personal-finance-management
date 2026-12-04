"use client";

import Link from "next/link";
import { useSyncExternalStore } from "react";
import { SENT_EMAIL_KEY } from "@/lib/deletion";
import { routes } from "@/lib/site";
import { LinkCard, LinkHint, LinkText, Strong } from "../link/link-card";

const noop = () => () => {};

function readSent(): string | null {
  try {
    return sessionStorage.getItem(SENT_EMAIL_KEY);
  } catch {
    return null;
  }
}

/** W1 · 5a. */
export function DeleteSent() {
  const masked = useSyncExternalStore(noop, readSent, () => null);
  return (
    <LinkCard tone="blue" icon="mail" title="Kiểm tra email của bạn">
      <LinkText>
        Nếu {masked ? <Strong>{masked}</Strong> : "email của bạn"} có tài khoản Freeva, link xác nhận xoá vừa được gửi tới. Link dùng được trong 30 phút.
      </LinkText>
      <LinkHint top={20}>
        Không thấy email? Xem thư mục Spam, hoặc <Link href={routes.deleteAccount}>gửi lại</Link>.
      </LinkHint>
    </LinkCard>
  );
}
