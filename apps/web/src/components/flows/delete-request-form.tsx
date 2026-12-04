"use client";

import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";
import { postApi } from "@/lib/api";
import { SENT_EMAIL_KEY } from "@/lib/deletion";
import { maskEmail } from "@/lib/link-token";
import { routes } from "@/lib/site";

/** W1 · 5, "Không còn ứng dụng?": the API always answers 202, so the next page never says whether the account exists. */
export function DeleteRequestForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function submit(event: FormEvent) {
    event.preventDefault();
    const value = email.trim().toLowerCase();
    if (!value) return;
    setBusy(true);
    setError(null);
    const { status } = await postApi("/v1/account/deletion-requests", { email: value });
    setBusy(false);
    if (status === 202) {
      try {
        sessionStorage.setItem(SENT_EMAIL_KEY, maskEmail(value));
      } catch {
        // Private mode: the sent page falls back to "email của bạn".
      }
      router.push(routes.deleteSent);
      return;
    }
    setError(
      status === 400
        ? "Email chưa đúng. Kiểm tra lại giúp mình nhé."
        : status === 429
          ? "Bạn gửi hơi nhiều lần. Chờ vài phút rồi thử lại nhé."
          : "Chưa gửi được. Thử lại sau ít phút nhé.",
    );
  }

  return (
    <form onSubmit={submit} noValidate={false} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <label style={{ display: "flex", flexDirection: "column", gap: 6 }}>
        <span style={{ fontSize: 13, fontWeight: 500, color: "var(--color-text-on-wash)" }}>Email</span>
        <input
          type="email"
          name="email"
          required
          maxLength={254}
          placeholder="ten@email.com"
          autoComplete="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? "delete-error" : undefined}
          style={{ height: 52, borderRadius: 16, border: "1px solid var(--web-line)", padding: "0 16px", fontSize: 16, color: "var(--web-ink)", background: "var(--web-white)" }}
        />
      </label>
      {error ? (
        <span id="delete-error" role="alert" style={{ fontSize: 14, lineHeight: "20px", color: "var(--color-status-danger)" }}>
          {error}
        </span>
      ) : null}
      <button type="submit" disabled={busy} className="link-btn link-btn-ink">
        {busy ? "Đang gửi…" : "Gửi link xác nhận"}
      </button>
    </form>
  );
}
