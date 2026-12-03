"use client";

import { useCallback, useState } from "react";
import { postApi } from "@/lib/api";
import { LinkButton, LinkCard, LinkHint, LinkText } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkToken } from "./use-link-token";

type State = "idle" | "busy" | "done" | "expired" | "limited" | "error";

/** W1 · 6. A visit never spends the token (mail scanners open links); only the tap does. */
export function VerifyEmailFlow() {
  const token = useLinkToken();
  const [state, setState] = useState<State>("idle");

  const verify = useCallback(async () => {
    if (!token) return;
    setState("busy");
    const { status } = await postApi("/v1/auth/verify-email", { token });
    setState(status === 204 ? "done" : status === 400 ? "expired" : status === 429 ? "limited" : "error");
  }, [token]);

  if (token === undefined) return <LinkCard tone="blue" icon="mail" title="Xác nhận email" busy />;
  if (token === null) return <InvalidLink hint="hoặc chọn gửi lại email xác nhận trong ứng dụng Freeva." />;
  switch (state) {
    case "done":
      return (
        <LinkCard tone="green" icon="checkCircle" title="Email đã được xác nhận">
          <LinkText>Bạn có thể quay lại ứng dụng Freeva và tiếp tục.</LinkText>
        </LinkCard>
      );
    case "expired":
      return (
        <LinkCard tone="amber" icon="clock" title="Link đã hết hạn hoặc đã dùng">
          <LinkText>Mở ứng dụng Freeva và chọn gửi lại email xác nhận để nhận link mới.</LinkText>
        </LinkCard>
      );
    case "limited":
    case "error":
      return (
        <LinkCard tone="amber" icon="clock" title={state === "limited" ? "Thử quá nhiều lần" : "Chưa xác nhận được"}>
          <LinkText>{state === "limited" ? "Hãy chờ vài phút rồi thử lại." : "Có lỗi kết nối hoặc máy chủ. Hãy thử lại sau ít phút."}</LinkText>
          <LinkButton kind="primary" onClick={verify}>
            Thử lại
          </LinkButton>
        </LinkCard>
      );
    default:
      return (
        <LinkCard tone="blue" icon="mail" title="Xác nhận email" busy={state === "busy"}>
          <LinkText>Bấm nút bên dưới để xác nhận email cho tài khoản Freeva của bạn.</LinkText>
          <LinkButton kind="primary" onClick={verify} disabled={state === "busy"}>
            {state === "busy" ? "Đang xác nhận…" : "Xác nhận email"}
          </LinkButton>
          <LinkHint>Link chỉ dùng được một lần.</LinkHint>
        </LinkCard>
      );
  }
}
