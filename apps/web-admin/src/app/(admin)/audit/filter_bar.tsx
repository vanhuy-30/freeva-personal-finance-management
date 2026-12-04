"use client";

import { useRef, type ReactNode } from "react";
import { ACTION_LABELS, ACTOR_LABELS, DAY_OPTIONS, type AuditFilters } from "../../../lib/audit_view";
import { IconCalendar, IconChevronDown, IconSearch } from "../../icons";

// WA-P7-E01 · board AdAudit.dc.html: search, "Người thực hiện", "Loại sự kiện", "7 ngày".
// A plain GET form, so the filters live in the URL; a menu change submits it right away.

export function AuditFilterBar({ filters }: { filters: AuditFilters }) {
  const form = useRef<HTMLFormElement>(null);
  const submit = () => form.current?.requestSubmit();

  return (
    <form ref={form} method="get" action="/audit" className="flex flex-wrap items-center" style={{ gap: 10, padding: "0 8px 12px 8px" }}>
      <span className="relative" style={{ width: 300, maxWidth: "100%" }}>
        <span className="absolute" style={{ left: 12, top: 11, color: "var(--color-text-disabled)" }}>
          <IconSearch />
        </span>
        <input
          className="ad-field"
          type="search"
          name="q"
          defaultValue={filters.q ?? ""}
          placeholder="Tìm theo mã hoặc khoá"
          aria-label="Tìm trong nhật ký"
          maxLength={100}
          autoComplete="off"
          spellCheck={false}
          style={{ width: "100%", height: 40, paddingLeft: 36 }}
        />
      </span>
      <Select name="actorType" label="Người thực hiện" value={filters.actorType ?? ""} onChange={submit}>
        <option value="">Người thực hiện</option>
        {Object.entries(ACTOR_LABELS).map(([value, label]) => (
          <option key={value} value={value}>
            {label}
          </option>
        ))}
      </Select>
      <Select name="action" label="Loại sự kiện" value={filters.action ?? ""} onChange={submit}>
        <option value="">Loại sự kiện</option>
        {Object.entries(ACTION_LABELS).map(([value, label]) => (
          <option key={value} value={value}>
            {label}
          </option>
        ))}
      </Select>
      <Select name="days" label="Khoảng thời gian" value={String(filters.days)} onChange={submit} icon={<IconCalendar />}>
        {DAY_OPTIONS.map((days) => (
          <option key={days} value={days}>
            {days} ngày
          </option>
        ))}
      </Select>
    </form>
  );
}

function Select({ name, label, value, onChange, icon, children }: {
  name: string;
  label: string;
  value: string;
  onChange: () => void;
  icon?: ReactNode;
  children: ReactNode;
}) {
  return (
    <span className={icon ? "ad-btn ad-select with-icon" : "ad-btn ad-select"}>
      {icon ? <span className="ad-select-icon">{icon}</span> : null}
      <select name={name} aria-label={label} defaultValue={value} onChange={onChange}>
        {children}
      </select>
      <span className="ad-select-chevron">
        <IconChevronDown />
      </span>
    </span>
  );
}
