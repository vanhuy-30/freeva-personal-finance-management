"use client";

import { useActionState, useState, useTransition, type CSSProperties, type ReactNode } from "react";
import { formatDateTime, relativeDay } from "../../../lib/format";
import { IconLogOut, IconSearch, IconShield } from "../../icons";
import { CardTitle, Chip, GapNote } from "../../ui";
import {
  lookupUserAccount,
  setAccountLocked,
  signOutEverywhere,
  type UserAccountSummary,
  type UserActionResult,
  type UserLookupState,
} from "./user_lookup_actions";

// WA-P2-105 · board AdUsers.dc.html. WA-P7-E01: email and lock state, sign out everywhere,
// lock / unlock (each asks first) and "Tra cứu gần đây của bạn" from the audit log.

export type RecentLookup = { occurredAt: string; by: "email" | "user_id" | null; found: boolean };

const initialState: UserLookupState = { status: "idle" };

const LOCALES: Record<string, string> = { vi: "Tiếng Việt", en: "English" };

export function UserLookupForm({ recent }: { recent: RecentLookup[] | null }) {
  const [state, formAction, pending] = useActionState(lookupUserAccount, initialState);
  const [lookupType, setLookupType] = useState<"email" | "userId">("email");
  const [lookupValue, setLookupValue] = useState("");

  return (
    <>
      <section className="ad-card">
        <form action={formAction} className="flex flex-wrap items-center" style={{ gap: 12 }}>
          <div
            role="radiogroup"
            aria-label="Tra cứu theo"
            className="inline-flex"
            style={{ padding: 4, borderRadius: 12, background: "var(--color-bg-subtle)", gap: 4 }}
          >
            <Segment checked={lookupType === "email"} onSelect={() => { setLookupType("email"); setLookupValue(""); }}>
              Email
            </Segment>
            <Segment checked={lookupType === "userId"} onSelect={() => { setLookupType("userId"); setLookupValue(""); }}>
              Mã người dùng
            </Segment>
          </div>
          <input type="hidden" name="lookupType" value={lookupType} />
          <span className="relative grow" style={{ minWidth: 280 }}>
            <span className="absolute" style={{ left: 14, top: 13, color: "var(--color-text-disabled)" }}>
              <IconSearch />
            </span>
            <input
              className="ad-field"
              name="lookupValue"
              value={lookupValue}
              onChange={(event) => setLookupValue(event.target.value)}
              type={lookupType === "email" ? "email" : "text"}
              autoComplete="off"
              spellCheck={false}
              required
              aria-label={lookupType === "email" ? "Email cần tra cứu" : "Mã người dùng cần tra cứu"}
              style={{ width: "100%", paddingLeft: 42 }}
            />
          </span>
          <button type="submit" className="ad-btn pri" disabled={pending} style={{ height: 44, opacity: pending ? 0.7 : 1 }}>
            {pending ? "Đang tra cứu…" : "Tra cứu"}
          </button>
        </form>
        <p style={{ margin: "12px 0 0 0", fontSize: 13, color: "var(--color-text-disabled)" }}>
          Chỉ tìm đúng chính xác email hoặc mã. Mỗi lần tra cứu được ghi vào nhật ký.
        </p>
        {state.status === "error" ? (
          <p role="alert" style={{ margin: "8px 0 0 0", fontSize: 13, color: "var(--color-status-danger)" }}>
            {state.message}
          </p>
        ) : null}
      </section>

      {/* Keyed by lookup time: a new lookup starts from what the API just returned. */}
      {state.status === "success" ? <Result key={state.at} initial={state.user} /> : null}

      <RecentLookups items={recent} />
    </>
  );
}

function Segment({ checked, onSelect, children }: { checked: boolean; onSelect: () => void; children: ReactNode }) {
  const style: CSSProperties = checked
    ? {
        background: "var(--color-bg-surface)",
        boxShadow: "0 1px 2px color-mix(in srgb, var(--color-text-primary) 8%, transparent)",
        fontWeight: 600,
        color: "var(--color-text-primary)",
      }
    : { background: "transparent", color: "var(--color-text-secondary)", fontWeight: 400 };
  return (
    <button
      type="button"
      role="radio"
      aria-checked={checked}
      onClick={onSelect}
      className="flex items-center"
      style={{ height: 36, padding: "0 14px", borderRadius: 9, border: "none", fontSize: 14, cursor: "pointer", ...style }}
    >
      {children}
    </button>
  );
}

function Result({ initial }: { initial: UserAccountSummary }) {
  const [user, setUser] = useState(initial);
  return (
    <div className="flex flex-wrap items-start" style={{ gap: 16 }}>
      <section className="ad-card" style={{ flex: "2 1 0", minWidth: "min(100%, 420px)" }}>
        <div className="flex items-center" style={{ gap: 14, marginBottom: 8 }}>
          <span
            className="flex items-center justify-center"
            aria-hidden="true"
            style={{
              width: 52,
              height: 52,
              flexShrink: 0,
              borderRadius: 999,
              background: "var(--color-brand-primary)",
              color: "var(--color-text-on-action)",
              fontSize: 20,
              fontWeight: 600,
            }}
          >
            {user.email.charAt(0).toUpperCase()}
          </span>
          <span className="flex min-w-0 flex-col" style={{ gap: 2 }}>
            <span className="flex flex-wrap items-center" style={{ gap: 10 }}>
              <span className="break-all" style={{ fontSize: 18, fontWeight: 600 }}>
                {user.email}
              </span>
              {user.lockedAt ? <Chip tone="danger">Đang khoá</Chip> : null}
            </span>
            <span style={{ fontSize: 13, color: "var(--color-text-disabled)" }}>
              Hồ sơ tối thiểu, không có dữ liệu tài chính
            </span>
          </span>
        </div>
        <Row label="Mã người dùng">
          <span className="num mono break-all" style={{ fontSize: 13 }}>
            {user.id}
          </span>
        </Row>
        <Row label="Email">
          <span className="break-all">{user.email}</span>
          {user.emailVerifiedAt ? <Chip tone="success">Đã xác nhận</Chip> : <Chip tone="warning">Chưa xác nhận</Chip>}
        </Row>
        <Row label="Ngôn ngữ">{LOCALES[user.locale] ?? user.locale}</Row>
        <Row label="Múi giờ">{user.timezone}</Row>
        <Row label="Tiền tệ mặc định">{user.defaultCurrencyCode}</Row>
        <Row label="Tháng tính từ">Ngày {user.fiscalMonthStartDay}</Row>
        <Row label="Tạo tài khoản">
          <span className="num">{formatDateTime(user.createdAt)}</span>
        </Row>
      </section>
      <Actions user={user} onChange={setUser} />
    </div>
  );
}

function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div
      className="ad-kv grid"
      style={{
        padding: "14px 0",
        borderTop: "1px solid var(--color-border-divider)",
        fontSize: 14,
      }}
    >
      <span style={{ color: "var(--color-text-secondary)" }}>{label}</span>
      <span className="flex flex-wrap items-center" style={{ gap: 10 }}>
        {children}
      </span>
    </div>
  );
}

type Pending = "signOut" | "lock" | null;

function Actions({ user, onChange }: { user: UserAccountSummary; onChange: (user: UserAccountSummary) => void }) {
  const [confirming, setConfirming] = useState<Pending>(null);
  const [message, setMessage] = useState<{ tone: "ok" | "error"; text: string } | null>(null);
  const [busy, startTransition] = useTransition();

  const run = (action: () => Promise<UserActionResult>, done: string) => {
    setMessage(null);
    startTransition(async () => {
      const result = await action();
      setConfirming(null);
      if (result.status === "error") return setMessage({ tone: "error", text: result.message });
      if (result.user) onChange(result.user);
      setMessage({ tone: "ok", text: done });
    });
  };

  return (
    <section className="ad-card" style={{ flex: "1 1 0", minWidth: "min(100%, 260px)" }}>
      <CardTitle>Thao tác</CardTitle>
      <div className="flex flex-col" style={{ gap: 12 }}>
        {confirming === "signOut" ? (
          <Confirm
            text="Đăng xuất mọi thiết bị của tài khoản này? Người dùng cần đăng nhập lại."
            confirmLabel="Đăng xuất"
            busy={busy}
            onConfirm={() => run(() => signOutEverywhere(user.id), "Đã đăng xuất mọi thiết bị.")}
            onCancel={() => setConfirming(null)}
          />
        ) : (
          <button
            type="button"
            className="ad-btn"
            disabled={busy || confirming !== null}
            onClick={() => { setMessage(null); setConfirming("signOut"); }}
            style={{ justifyContent: "flex-start" }}
          >
            <IconLogOut size={16} />
            Đăng xuất mọi thiết bị
          </button>
        )}

        {user.lockedAt ? (
          <>
            <button
              type="button"
              className="ad-btn"
              disabled={busy || confirming !== null}
              onClick={() => run(() => setAccountLocked(user.id, false), "Đã mở khoá. Người dùng đăng nhập lại được rồi.")}
              style={{ justifyContent: "flex-start" }}
            >
              <IconShield />
              Mở khoá tài khoản
            </button>
            <span style={{ fontSize: 13, color: "var(--color-text-disabled)" }}>Khoá lúc {formatDateTime(user.lockedAt)}</span>
          </>
        ) : confirming === "lock" ? (
          <Confirm
            text="Khoá tài khoản này? Mọi thiết bị bị đăng xuất và không đăng nhập lại được cho tới khi mở khoá. Dữ liệu vẫn giữ nguyên."
            confirmLabel="Khoá"
            danger
            busy={busy}
            onConfirm={() => run(() => setAccountLocked(user.id, true), "Đã khoá tài khoản.")}
            onCancel={() => setConfirming(null)}
          />
        ) : (
          <button
            type="button"
            className="ad-btn danger"
            disabled={busy || confirming !== null}
            onClick={() => { setMessage(null); setConfirming("lock"); }}
            style={{ justifyContent: "flex-start" }}
          >
            <IconShield />
            Khoá tài khoản
          </button>
        )}

        {message ? (
          <p
            role={message.tone === "error" ? "alert" : "status"}
            style={{ margin: 0, fontSize: 13, color: message.tone === "error" ? "var(--color-status-danger)" : "var(--color-status-success)" }}
          >
            {message.text}
          </p>
        ) : null}
        <p style={{ margin: 0, fontSize: 13, lineHeight: "19px", color: "var(--color-text-secondary)" }}>
          Hỗ trợ xoá tài khoản thì hướng dẫn người dùng tự xoá trong app hoặc ở trang web xoá tài khoản.
        </p>
      </div>
    </section>
  );
}

function Confirm({ text, confirmLabel, danger = false, busy, onConfirm, onCancel }: {
  text: string;
  confirmLabel: string;
  danger?: boolean;
  busy: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  return (
    <div
      role="group"
      aria-label={confirmLabel}
      className="flex flex-col"
      style={{ gap: 12, padding: 14, borderRadius: 16, background: "var(--color-bg-subtle)" }}
    >
      <span style={{ fontSize: 14, lineHeight: "20px" }}>{text}</span>
      <span className="flex flex-wrap" style={{ gap: 8 }}>
        <button type="button" className={danger ? "ad-btn danger" : "ad-btn pri"} disabled={busy} onClick={onConfirm} autoFocus>
          {busy ? "Đang làm…" : confirmLabel}
        </button>
        <button type="button" className="ad-btn" disabled={busy} onClick={onCancel}>
          Huỷ
        </button>
      </span>
    </div>
  );
}

const BY_LABELS = { email: "Email", user_id: "Mã người dùng" } as const;

function RecentLookups({ items }: { items: RecentLookup[] | null }) {
  return (
    <section className="ad-card" style={{ padding: "20px 8px 8px 8px", overflowX: "auto" }}>
      <div style={{ padding: "0 16px" }}>
        <CardTitle>Tra cứu gần đây của bạn</CardTitle>
      </div>
      {items === null ? (
        <div style={{ padding: "0 16px 16px 16px" }}>
          <GapNote>Chưa tải được lịch sử tra cứu. Thử tải lại trang sau nhé.</GapNote>
        </div>
      ) : (
        <table className="ad-table">
          <thead>
            <tr>
              <th>Thời gian</th>
              <th>Tra cứu theo</th>
              <th>Kết quả</th>
            </tr>
          </thead>
          <tbody>
            {items.length === 0 ? (
              <tr>
                <td colSpan={3} style={{ color: "var(--color-text-secondary)", borderBottom: "none" }}>
                  Chưa có lần tra cứu nào.
                </td>
              </tr>
            ) : null}
            {items.map((item, index) => (
              <tr key={`${item.occurredAt}-${index}`}>
                <td className="num" style={index === items.length - 1 ? { borderBottom: "none" } : undefined}>
                  {relativeDay(item.occurredAt)} {formatDateTime(item.occurredAt).slice(-5)}
                </td>
                <td style={index === items.length - 1 ? { borderBottom: "none" } : undefined}>{item.by ? BY_LABELS[item.by] : "—"}</td>
                <td style={index === items.length - 1 ? { borderBottom: "none" } : undefined}>
                  {item.found ? <Chip tone="success">Tìm thấy</Chip> : <Chip tone="neutral">Không có</Chip>}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </section>
  );
}
