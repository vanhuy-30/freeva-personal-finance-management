"use client";

import { useActionState, useState, type CSSProperties, type ReactNode } from "react";
import { formatDateTime } from "../../../lib/format";
import { IconLogOut, IconSearch, IconShield } from "../../icons";
import { CardTitle, GapNote } from "../../ui";
import { lookupUserAccount, type UserAccountSummary, type UserLookupState } from "./user_lookup_actions";

// WA-P2-105 · board AdUsers.dc.html. Only what the lookup API returns is shown; lock, remote
// sign-out and the lookup history follow the board's yellow notes instead of inventing data.

const initialState: UserLookupState = { status: "idle" };

const LOCALES: Record<string, string> = { vi: "Tiếng Việt", en: "English" };

export function UserLookupForm() {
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

      {state.status === "success" ? <Result user={state.user} /> : null}

      <section className="ad-card">
        <CardTitle>Tra cứu gần đây của bạn</CardTitle>
        <GapNote>Chưa có API đọc lại lịch sử tra cứu. Các lần tra cứu vẫn được ghi vào nhật ký.</GapNote>
      </section>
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

function Result({ user }: { user: UserAccountSummary }) {
  return (
    <div className="flex flex-wrap items-start" style={{ gap: 16 }}>
      <section className="ad-card" style={{ flex: "2 1 0" }}>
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
            <span className="break-all" style={{ fontSize: 18, fontWeight: 600 }}>
              {user.email}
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
        </Row>
        <Row label="Ngôn ngữ">{LOCALES[user.locale] ?? user.locale}</Row>
        <Row label="Múi giờ">{user.timezone}</Row>
        <Row label="Tiền tệ mặc định">{user.defaultCurrencyCode}</Row>
        <Row label="Tháng tính từ">Ngày {user.fiscalMonthStartDay}</Row>
        <Row label="Tạo tài khoản">
          <span className="num">{formatDateTime(user.createdAt)}</span>
        </Row>
      </section>
      <section className="ad-card" style={{ flex: "1 1 0" }}>
        <CardTitle>Thao tác</CardTitle>
        <div className="flex flex-col" style={{ gap: 12 }}>
          <button type="button" className="ad-btn" disabled style={{ justifyContent: "flex-start", opacity: 0.55 }}>
            <IconLogOut size={16} />
            Đăng xuất mọi thiết bị
          </button>
          <button type="button" className="ad-btn danger" disabled style={{ justifyContent: "flex-start", opacity: 0.55 }}>
            <IconShield />
            Khoá tài khoản
          </button>
          <GapNote>
            Khoá tài khoản và đăng xuất từ xa chưa có (WA-P7-E01). Hỗ trợ xoá tài khoản thì hướng dẫn người dùng tự xoá
            trong app hoặc ở trang web xoá tài khoản.
          </GapNote>
        </div>
      </section>
    </div>
  );
}

function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div
      className="grid"
      style={{
        gridTemplateColumns: "200px minmax(0,1fr)",
        gap: 16,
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
