// WA-P7-E01: Nội dung (board AdContent.dc.html). Pure, runs under `node --test`.

export type FaqItem = {
  id: string;
  questionVi: string;
  answerVi: string;
  questionEn: string | null;
  answerEn: string | null;
  showInApp: boolean;
  showOnSupport: boolean;
  showOnHome: boolean;
  published: boolean;
  sortOrder: number;
  updatedAt: string;
};

/** What the editor sends; empty English means "use the Vietnamese". */
export type FaqInput = Omit<FaqItem, "id" | "sortOrder" | "updatedAt">;

export const EMPTY_FAQ: FaqInput = {
  questionVi: "",
  answerVi: "",
  questionEn: null,
  answerEn: null,
  showInApp: true,
  showOnSupport: true,
  showOnHome: false,
  published: false,
};

export const PLACEMENTS = [
  { key: "showInApp", label: "App" },
  { key: "showOnSupport", label: "trang Hỏi đáp trên web" },
  { key: "showOnHome", label: "trang chủ web" },
] as const;

/** "Hiện ở: App, trang Hỏi đáp trên web" (board line next to the buttons). */
export function placementSummary(input: Pick<FaqInput, "showInApp" | "showOnSupport" | "showOnHome">): string {
  const places = PLACEMENTS.filter((place) => input[place.key]).map((place) => place.label);
  return places.length === 0 ? "Chưa chọn nơi hiện" : `Hiện ở: ${places.join(", ")}`;
}

export const LIMITS = { question: 200, answer: 2000 } as const;

/** First problem in the form, or null. Same limits as the API, said in plain words. */
export function faqProblem(input: FaqInput, publishing: boolean): string | null {
  if (!input.questionVi.trim()) return "Nhập câu hỏi.";
  if (!input.answerVi.trim()) return "Nhập câu trả lời.";
  if (input.questionVi.trim().length > LIMITS.question || (input.questionEn ?? "").trim().length > LIMITS.question) {
    return `Câu hỏi tối đa ${LIMITS.question} ký tự.`;
  }
  if (input.answerVi.trim().length > LIMITS.answer || (input.answerEn ?? "").trim().length > LIMITS.answer) {
    return `Câu trả lời tối đa ${LIMITS.answer} ký tự.`;
  }
  if (publishing && !input.showInApp && !input.showOnSupport && !input.showOnHome) return "Chọn ít nhất một nơi hiện để xuất bản.";
  return null;
}

/** Body for POST/PUT: trimmed, empty English sent as null. */
export function faqBody(input: FaqInput, published: boolean): FaqInput {
  const orNull = (value: string | null) => (value && value.trim() ? value.trim() : null);
  return {
    questionVi: input.questionVi.trim(),
    answerVi: input.answerVi.trim(),
    questionEn: orNull(input.questionEn),
    answerEn: orNull(input.answerEn),
    showInApp: input.showInApp,
    showOnSupport: input.showOnSupport,
    showOnHome: input.showOnHome,
    published,
  };
}

/** Moves the item at [from] to [to] (drag or arrow keys on the grip). */
export function moveItem<T>(items: T[], from: number, to: number): T[] {
  if (from === to || from < 0 || to < 0 || from >= items.length || to >= items.length) return items;
  const next = [...items];
  const [moved] = next.splice(from, 1);
  next.splice(to, 0, moved);
  return next;
}

export type LegalMeta = { version: string | null; effective: string | null };

/** Reads "**Phiên bản:** 1.0" and "**Ngày có hiệu lực:** 01/01/2027" from the top of a docs/legal file. */
export function parseLegalMeta(markdown: string): LegalMeta {
  const head = markdown.split("\n").slice(0, 15).join("\n");
  const pick = (label: string) => new RegExp(`\\*\\*${label}:\\*\\*\\s*([^\\s].*?)\\s*$`, "m").exec(head)?.[1] ?? null;
  return { version: pick("Phiên bản"), effective: pick("Ngày có hiệu lực") };
}
