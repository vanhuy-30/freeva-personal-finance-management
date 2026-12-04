"use client";

import { useEffect, useState } from "react";
import { postApi } from "@/lib/api";
import { routes } from "@/lib/site";
import { LinkButton, LinkCard, LinkText, Strong } from "../link/link-card";
import { InvalidLink } from "./invalid-link";
import { useLinkToken } from "./use-link-token";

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

  if (token === null) return <InvalidLink hint="hoặc gửi lại link từ trang Xoá tài khoản." />;
  if (token === undefined || state.name === "checking") return <LinkCard tone="red" icon="alert" title="Đang kiểm tra link…" busy />;
  switch (state.name) {
    case "done":
      return (
        <LinkCard tone="green" icon="checkCircle" title="Đã xoá tài khoản">
          <LinkText>Cảm ơn bạn đã dùng Freeva. Bạn có thể gỡ ứng dụng khỏi điện thoại.</LinkText>
        </LinkCard>
      );
    case "expired":
      return (
        <LinkCard tone="amber" icon="clock" title="Link đã hết hạn hoặc đã dùng">
          <LinkText>Link xác nhận chỉ dùng được một lần trong 30 phút. Gửi lại link mới nhé.</LinkText>
          <LinkButton kind="ink" href={routes.deleteAccount}>
            Gửi lại link
          </LinkButton>
        </LinkCard>
      );
    case "error":
      return (
        <LinkCard tone="amber" icon="clock" title={state.limited ? "Thử quá nhiều lần" : "Chưa xử lý được"}>
          <LinkText>{state.limited ? "Hãy chờ vài phút rồi thử lại." : "Có lỗi kết nối hoặc máy chủ. Hãy thử lại sau ít phút."}</LinkText>
          <LinkButton kind="primary" onClick={() => (state.retry === "delete" && state.email ? remove(state.email) : check(token))}>
            Thử lại
          </LinkButton>
        </LinkCard>
      );
    default: {
      const deleting = state.name === "deleting";
      return (
        <LinkCard tone="red" icon="alert" title="Xoá tài khoản này?" busy={deleting}>
          <LinkText>
            Toàn bộ dữ liệu của <Strong>{state.email}</Strong> sẽ bị xoá và không khôi phục được.
          </LinkText>
          <LinkButton kind="danger" onClick={() => remove(state.email)} disabled={deleting}>
            {deleting ? "Đang xoá…" : "Xoá vĩnh viễn"}
          </LinkButton>
          <LinkButton kind="outline" href={routes.home} first={false}>
            Giữ tài khoản
          </LinkButton>
        </LinkCard>
      );
    }
  }
}
