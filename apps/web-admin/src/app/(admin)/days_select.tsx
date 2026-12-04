"use client";

import { useRef } from "react";
import { OVERVIEW_DAYS } from "../../lib/overview_view";
import { IconCalendar, IconChevronDown } from "../icons";

// WA-P7-E01 · AdHome "30 ngày" on the new-users chart. A GET form, so the window lives in the URL.
export function DaysSelect({ days }: { days: number }) {
  const form = useRef<HTMLFormElement>(null);
  return (
    <form ref={form} method="get" action="/">
      <span className="ad-btn ad-select with-icon" style={{ height: 36 }}>
        <span className="ad-select-icon">
          <IconCalendar />
        </span>
        <select name="days" aria-label="Khoảng thời gian" defaultValue={String(days)} onChange={() => form.current?.requestSubmit()}>
          {OVERVIEW_DAYS.map((value) => (
            <option key={value} value={value}>
              {value} ngày
            </option>
          ))}
        </select>
        <span className="ad-select-chevron">
          <IconChevronDown />
        </span>
      </span>
    </form>
  );
}
