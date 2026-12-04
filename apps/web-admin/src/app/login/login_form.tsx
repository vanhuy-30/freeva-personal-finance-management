"use client";

import { useActionState, type ReactNode } from "react";
import { IconKey, IconMail, IconShield } from "../icons";
import { signIn, type SignInState } from "./actions";

const initialState: SignInState = { status: "idle" };

export function LoginForm() {
  const [state, formAction, pending] = useActionState(signIn, initialState);
  const error = state.status === "error" ? state.message : null;

  return (
    <form action={formAction} className="flex w-full flex-col" style={{ margin: "auto 0", maxWidth: 400, gap: 20 }}>
      <div className="flex flex-col" style={{ gap: 8 }}>
        <h1 style={{ margin: 0, fontSize: 34, lineHeight: "40px", fontWeight: 600, letterSpacing: "-1px" }}>
          Đăng nhập quản trị
        </h1>
        <p style={{ margin: 0, fontSize: 15, lineHeight: "23px", color: "var(--color-text-secondary)" }}>
          Chỉ dành cho người vận hành Freeva.
        </p>
      </div>
      <Field label="Email" icon={<IconMail />} input={
        <input
          className="ad-field"
          type="email"
          name="email"
          autoComplete="username"
          required
          defaultValue={state.email}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? "login-error" : undefined}
          style={{ width: "100%", height: 48, paddingLeft: 44 }}
        />
      } />
      <Field label="Mật khẩu" icon={<IconKey />} input={
        <input
          className="ad-field"
          type="password"
          name="password"
          autoComplete="current-password"
          required
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? "login-error" : undefined}
          style={{ width: "100%", height: 48, paddingLeft: 44 }}
        />
      } />
      {error ? (
        <span id="login-error" role="alert" style={{ marginTop: -12, fontSize: 13, color: "var(--color-status-danger)" }}>
          {error}
        </span>
      ) : null}
      <button
        type="submit"
        className="ad-btn pri"
        disabled={pending}
        style={{ height: 48, justifyContent: "center", fontSize: 15, opacity: pending ? 0.7 : 1 }}
      >
        {pending ? "Đang kiểm tra…" : "Vào trang quản trị"}
      </button>
      <span className="flex items-center" style={{ gap: 8, fontSize: 13, color: "var(--color-text-disabled)" }}>
        <IconShield />
        Mỗi lần đăng nhập và tra cứu đều được ghi nhật ký.
      </span>
    </form>
  );
}

function Field({ label, icon, input }: { label: string; icon: ReactNode; input: ReactNode }) {
  return (
    <label className="flex flex-col" style={{ gap: 8 }}>
      <span style={{ fontSize: 14, fontWeight: 600 }}>{label}</span>
      <span className="relative block">
        <span className="absolute" style={{ left: 14, top: 15, color: "var(--color-text-disabled)" }}>
          {icon}
        </span>
        {input}
      </span>
    </label>
  );
}
