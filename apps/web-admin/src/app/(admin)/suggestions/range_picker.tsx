"use client";

import { useRouter } from "next/navigation";
import { IconCalendar, IconChevronDown } from "../../icons";
import { RANGE_DAYS } from "./suggestion_stats";

// Board pill "14 ngày ▾": a native select laid over the pill so keyboard and screen readers work.
export function RangePicker({ days }: { days: number }) {
  const router = useRouter();
  return (
    <label className="ad-btn relative">
      <IconCalendar />
      {days} ngày
      <IconChevronDown />
      <select
        aria-label="Khoảng thời gian"
        value={days}
        onChange={(event) => router.push(`/suggestions?days=${event.target.value}`)}
        className="absolute inset-0 cursor-pointer opacity-0"
      >
        {RANGE_DAYS.map((value) => (
          <option key={value} value={value}>
            {value} ngày
          </option>
        ))}
      </select>
    </label>
  );
}
