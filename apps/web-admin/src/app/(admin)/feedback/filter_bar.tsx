"use client";

import { useRef, type ReactNode } from "react";
import { STATUS_LABELS, TOPIC_LABELS, type FeedbackFilters } from "../../../lib/feedback_view";
import { IconChevronDown } from "../../icons";

// WA-P7-E01 · board AdFeedback.dc.html: "Chủ đề" and status menus. A plain GET form, so the
// filters live in the URL; a menu change submits it right away. The kind tab rides along.

export function FeedbackFilterBar({ filters }: { filters: FeedbackFilters }) {
  const form = useRef<HTMLFormElement>(null);
  const submit = () => form.current?.requestSubmit();
  return (
    <form ref={form} method="get" action="/feedback" className="flex flex-wrap items-center" style={{ gap: 10, marginLeft: "auto" }}>
      {filters.kind ? <input type="hidden" name="kind" value={filters.kind} /> : null}
      <Select name="topic" label="Chủ đề" value={filters.topic ?? ""} onChange={submit}>
        <option value="">Chủ đề</option>
        {Object.entries(TOPIC_LABELS).map(([value, label]) => (
          <option key={value} value={value}>
            {label}
          </option>
        ))}
      </Select>
      <Select name="status" label="Trạng thái" value={filters.status} onChange={submit}>
        {Object.entries(STATUS_LABELS).map(([value, label]) => (
          <option key={value} value={value}>
            {label}
          </option>
        ))}
      </Select>
    </form>
  );
}

function Select({ name, label, value, onChange, children }: {
  name: string;
  label: string;
  value: string;
  onChange: () => void;
  children: ReactNode;
}) {
  return (
    <span className="ad-btn ad-select" style={{ height: 36 }}>
      <select name={name} aria-label={label} defaultValue={value} onChange={onChange}>
        {children}
      </select>
      <span className="ad-select-chevron">
        <IconChevronDown />
      </span>
    </span>
  );
}
