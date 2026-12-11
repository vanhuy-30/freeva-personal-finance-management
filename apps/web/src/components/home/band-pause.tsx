"use client";
import { useState } from "react";
import { Icon } from "../icon";

/** Visible pause control for the moving chip band (WCAG 2.2.2); marks the band with data-paused for the CSS. */
export function BandPause() {
  const [paused, setPaused] = useState(false);
  const toggle = (e: React.MouseEvent<HTMLButtonElement>) => {
    const band = e.currentTarget.closest(".band");
    band?.toggleAttribute("data-paused", !paused);
    setPaused(!paused);
  };
  return (
    <div className="wrap band-ctl">
      <button type="button" className="band-pause" onClick={toggle}>
        <Icon name={paused ? "play" : "pause"} size={14} />
        {paused ? "Chạy tiếp" : "Tạm dừng"}
      </button>
    </div>
  );
}
