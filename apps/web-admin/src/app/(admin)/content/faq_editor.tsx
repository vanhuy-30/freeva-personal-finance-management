"use client";

import { useRef, useState, useTransition, type CSSProperties, type ReactNode } from "react";
import { EMPTY_FAQ, LIMITS, PLACEMENTS, faqProblem, moveItem, placementSummary, type FaqInput, type FaqItem } from "../../../lib/faq_admin";
import { formatCount } from "../../../lib/format";
import { IconGrip, IconPlus } from "../../icons";
import { CardTitle, Chip } from "../../ui";
import { deleteFaq, reorderFaq, saveFaq } from "./faq_actions";

// WA-P7-E01 · board AdContent.dc.html: question list (drag to reorder, "Nháp" chip, "Thêm câu hỏi")
// and the editor ("Hiện ở", "Xoá", "Lưu và xuất bản", preview). English and the place checkboxes
// are the owner's additions (2026-12-04).

type Selected = { kind: "item"; id: string } | { kind: "new" } | null;

const toInput = (item: FaqItem): FaqInput => ({
  questionVi: item.questionVi,
  answerVi: item.answerVi,
  questionEn: item.questionEn,
  answerEn: item.answerEn,
  showInApp: item.showInApp,
  showOnSupport: item.showOnSupport,
  showOnHome: item.showOnHome,
  published: item.published,
});

const same = (a: FaqInput, b: FaqInput) => JSON.stringify(a) === JSON.stringify(b);

export function FaqEditor({ initial }: { initial: FaqItem[] }) {
  const [items, setItems] = useState(initial);
  const [selected, setSelected] = useState<Selected>(initial[0] ? { kind: "item", id: initial[0].id } : null);
  const current = selected?.kind === "item" ? items.find((item) => item.id === selected.id) ?? null : null;
  const saved = current ? toInput(current) : EMPTY_FAQ;
  const [form, setForm] = useState<FaqInput>(saved);
  const [message, setMessage] = useState<{ tone: "error" | "ok"; text: string } | null>(null);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [dragFrom, setDragFrom] = useState<number | null>(null);
  const [pending, start] = useTransition();
  const dirty = selected !== null && !same(form, saved);
  // Reorders go out one at a time, each with the latest order, so quick arrow presses cannot land
  // on the server out of order. `confirmed` is the last order the server accepted.
  const confirmed = useRef(initial);
  const wanted = useRef<FaqItem[] | null>(null);
  const sending = useRef(false);

  const select = (next: Selected) => {
    if (dirty && !window.confirm("Bỏ thay đổi chưa lưu?")) return;
    const item = next?.kind === "item" ? items.find((i) => i.id === next.id) : null;
    setSelected(next);
    setForm(item ? toInput(item) : EMPTY_FAQ);
    setMessage(null);
    setConfirmDelete(false);
  };

  const save = (published: boolean) => {
    const problem = faqProblem(form, published);
    if (problem) return setMessage({ tone: "error", text: problem });
    start(async () => {
      const result = await saveFaq(current?.id ?? null, form, published);
      if (result.status === "error" || !result.item) {
        setMessage({ tone: "error", text: result.status === "error" ? result.message : "Chưa lưu được. Thử lại sau nhé." });
        return;
      }
      const item = result.item;
      setItems((list) => {
        const next = list.some((i) => i.id === item.id) ? list.map((i) => (i.id === item.id ? item : i)) : [...list, item];
        confirmed.current = next;
        return next;
      });
      setSelected({ kind: "item", id: item.id });
      setForm(toInput(item));
      setMessage({ tone: "ok", text: published ? "Đã xuất bản. App và web cập nhật trong vài phút." : "Đã lưu nháp. Người dùng chưa thấy câu này." });
    });
  };

  const remove = () => {
    if (!current) return;
    start(async () => {
      const result = await deleteFaq(current.id);
      if (result.status === "error") {
        setMessage({ tone: "error", text: result.message });
        return;
      }
      const rest = items.filter((i) => i.id !== current.id);
      confirmed.current = rest;
      setItems(rest);
      setSelected(rest[0] ? { kind: "item", id: rest[0].id } : null);
      setForm(rest[0] ? toInput(rest[0]) : EMPTY_FAQ);
      setConfirmDelete(false);
      setMessage({ tone: "ok", text: "Đã xoá câu hỏi." });
    });
  };

  const flush = async () => {
    if (sending.current) return;
    sending.current = true;
    while (wanted.current) {
      const next = wanted.current;
      wanted.current = null;
      const result = await reorderFaq(next.map((i) => i.id));
      if (result.status === "error") {
        wanted.current = null;
        setItems(confirmed.current);
        setMessage({ tone: "error", text: result.message });
        break;
      }
      confirmed.current = next;
    }
    sending.current = false;
  };
  const move = (from: number, to: number) => {
    const next = moveItem(items, from, to);
    if (next === items) return;
    setItems(next);
    wanted.current = next;
    void flush();
  };

  const set = <K extends keyof FaqInput>(key: K, value: FaqInput[K]) => setForm((f) => ({ ...f, [key]: value }));

  return (
    <div className="flex flex-wrap items-start" style={{ gap: 16 }}>
      <section className="ad-card" style={{ padding: 24, minWidth: "min(100%, 300px)", flex: "1 1 0" }}>
        <CardTitle aside={<Chip tone="neutral">{formatCount(items.length)} câu</Chip>}>Câu hỏi thường gặp</CardTitle>
        <ol className="flex flex-col" style={{ gap: 2, margin: 0, padding: 0, listStyle: "none" }} aria-label="Câu hỏi, kéo để đổi thứ tự">
          {items.map((item, index) => {
            const active = selected?.kind === "item" && selected.id === item.id;
            return (
              <li
                key={item.id}
                draggable
                onDragStart={() => setDragFrom(index)}
                onDragOver={(event) => event.preventDefault()}
                onDrop={() => {
                  if (dragFrom !== null) move(dragFrom, index);
                  setDragFrom(null);
                }}
                onDragEnd={() => setDragFrom(null)}
                className="flex items-center"
                style={{
                  gap: 10,
                  padding: "12px 14px",
                  borderRadius: 12,
                  background: active ? "var(--color-tint-blue)" : undefined,
                  opacity: dragFrom === index ? 0.5 : 1,
                }}
              >
                <button
                  type="button"
                  aria-label={`Đổi thứ tự “${item.questionVi}”, dùng phím mũi tên lên xuống`}
                  onKeyDown={(event) => {
                    if (event.key === "ArrowUp") {
                      event.preventDefault();
                      move(index, index - 1);
                    }
                    if (event.key === "ArrowDown") {
                      event.preventDefault();
                      move(index, index + 1);
                    }
                  }}
                  className="flex"
                  style={{ color: "var(--color-text-disabled)", background: "none", border: "none", padding: 0, cursor: "grab" }}
                >
                  <IconGrip />
                </button>
                <button
                  type="button"
                  onClick={() => select({ kind: "item", id: item.id })}
                  style={{
                    flexGrow: 1,
                    textAlign: "left",
                    background: "none",
                    border: "none",
                    padding: 0,
                    fontSize: 14,
                    fontWeight: active ? 600 : 500,
                    color: "var(--color-text-primary)",
                    cursor: "pointer",
                  }}
                >
                  {item.questionVi}
                </button>
                {item.published ? null : <Chip tone="warning">Nháp</Chip>}
              </li>
            );
          })}
        </ol>
        <button
          type="button"
          className="ad-btn"
          onClick={() => select({ kind: "new" })}
          style={{ marginTop: 12, width: "100%", justifyContent: "center" }}
        >
          <IconPlus />
          Thêm câu hỏi
        </button>
      </section>

      <section className="ad-card" style={{ padding: 24, minWidth: "min(100%, 420px)", flex: "1.6 1 0" }}>
        <CardTitle>{selected?.kind === "new" ? "Câu hỏi mới" : "Sửa câu hỏi"}</CardTitle>
        {selected === null ? (
          <p style={{ margin: 0, fontSize: 14, color: "var(--color-text-secondary)" }}>Chưa có câu hỏi nào. Bấm Thêm câu hỏi để bắt đầu.</p>
        ) : (
          <div className="flex flex-col" style={{ gap: 16 }}>
            <Field label="Câu hỏi">
              <input className="ad-field" value={form.questionVi} maxLength={LIMITS.question} onChange={(e) => set("questionVi", e.target.value)} style={{ width: "100%" }} />
            </Field>
            <Field label="Trả lời">
              <textarea
                className="ad-field"
                value={form.answerVi}
                maxLength={LIMITS.answer}
                onChange={(e) => set("answerVi", e.target.value)}
                style={{ width: "100%", minHeight: 120, borderRadius: 12, lineHeight: "22px" }}
              />
            </Field>
            <details style={{ borderRadius: 14, background: "var(--color-bg-subtle)", padding: "12px 14px" }} open={Boolean(form.questionEn || form.answerEn)}>
              <summary style={{ fontSize: 13, fontWeight: 600, cursor: "pointer" }}>Tiếng Anh cho app (để trống thì dùng tiếng Việt)</summary>
              <div className="flex flex-col" style={{ gap: 12, marginTop: 12 }}>
                <Field label="Question">
                  <input
                    className="ad-field"
                    value={form.questionEn ?? ""}
                    maxLength={LIMITS.question}
                    onChange={(e) => set("questionEn", e.target.value)}
                    style={{ width: "100%" }}
                    lang="en"
                  />
                </Field>
                <Field label="Answer">
                  <textarea
                    className="ad-field"
                    value={form.answerEn ?? ""}
                    maxLength={LIMITS.answer}
                    onChange={(e) => set("answerEn", e.target.value)}
                    style={{ width: "100%", minHeight: 96, borderRadius: 12, lineHeight: "22px" }}
                    lang="en"
                  />
                </Field>
              </div>
            </details>
            <fieldset className="flex flex-wrap" style={{ gap: 16, border: "none", margin: 0, padding: 0 }}>
              <legend style={{ fontSize: 13, fontWeight: 600, marginBottom: 8 }}>Hiện ở</legend>
              {PLACEMENTS.map((place) => (
                <label key={place.key} className="flex items-center" style={{ gap: 8, fontSize: 14 }}>
                  <input type="checkbox" checked={form[place.key]} onChange={(e) => set(place.key, e.target.checked)} />
                  {place.label.charAt(0).toUpperCase() + place.label.slice(1)}
                </label>
              ))}
            </fieldset>
            {confirmDelete && current ? (
              <div className="flex flex-col" style={{ gap: 12, padding: 14, borderRadius: 16, background: "var(--color-bg-subtle)" }}>
                <span style={{ fontSize: 14, lineHeight: "20px" }}>Xoá câu này khỏi app và web? Không lấy lại được.</span>
                <span className="flex flex-wrap" style={{ gap: 8 }}>
                  <button type="button" className="ad-btn danger" disabled={pending} onClick={remove} autoFocus>
                    {pending ? "Đang xoá…" : "Xoá câu hỏi"}
                  </button>
                  <button type="button" className="ad-btn" disabled={pending} onClick={() => setConfirmDelete(false)}>
                    Huỷ
                  </button>
                </span>
              </div>
            ) : (
              <div className="flex flex-wrap items-center" style={{ gap: 10 }}>
                <span style={{ fontSize: 13, color: "var(--color-text-disabled)" }}>{placementSummary(form)}</span>
                <span className="flex flex-wrap" style={{ marginLeft: "auto", gap: 10 }}>
                  {current ? (
                    <button type="button" className="ad-btn danger" disabled={pending} onClick={() => setConfirmDelete(true)}>
                      Xoá
                    </button>
                  ) : null}
                  <button type="button" className="ad-btn" disabled={pending} onClick={() => save(false)}>
                    {current?.published ? "Chuyển về nháp" : "Lưu nháp"}
                  </button>
                  <button type="button" className="ad-btn pri" disabled={pending} onClick={() => save(true)}>
                    {pending ? "Đang lưu…" : "Lưu và xuất bản"}
                  </button>
                </span>
              </div>
            )}
            {message ? (
              <span
                role={message.tone === "error" ? "alert" : "status"}
                style={{ fontSize: 13, color: message.tone === "error" ? "var(--color-status-danger)" : "var(--color-status-success)" }}
              >
                {message.text}
              </span>
            ) : null}
            <div className="flex flex-col" style={{ ...previewStyle, gap: 8 }}>
              <span style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>Xem trước</span>
              <span style={{ fontSize: 15, fontWeight: 600 }}>{form.questionVi || "Câu hỏi"}</span>
              <span style={{ fontSize: 14, lineHeight: "22px", color: "var(--color-text-secondary)", whiteSpace: "pre-wrap" }}>{form.answerVi || "Câu trả lời"}</span>
            </div>
          </div>
        )}
      </section>
    </div>
  );
}

const previewStyle: CSSProperties = { borderRadius: 16, border: "1px dashed var(--color-border-default)", padding: 16 };

function Field({ label, children }: { label: string; children: ReactNode }) {
  return (
    <label className="flex flex-col" style={{ gap: 8 }}>
      <span style={{ fontSize: 13, fontWeight: 600 }}>{label}</span>
      {children}
    </label>
  );
}
