"use client";

import { useState, useTransition } from "react";
import { setFeedbackHandled } from "./feedback_actions";

export function HandledButton({ id, handled }: { id: string; handled: boolean }) {
  const [pending, start] = useTransition();
  const [error, setError] = useState<string | null>(null);
  return (
    <>
      <button
        type="button"
        className="ad-btn"
        disabled={pending}
        onClick={() =>
          start(async () => {
            const result = await setFeedbackHandled(id, !handled);
            setError(result.status === "error" ? result.message : null);
          })
        }
      >
        {handled ? "Chuyển về chưa xử lý" : "Đánh dấu đã xử lý"}
      </button>
      {error ? (
        <span role="alert" style={{ flexBasis: "100%", fontSize: 13, color: "var(--color-status-danger)" }}>
          {error}
        </span>
      ) : null}
    </>
  );
}
