import { readFile } from "node:fs/promises";
import path from "node:path";
import { parseLegalMeta, type LegalMeta } from "../../../lib/faq_admin";

// WA-P7-E01: legal texts stay in docs/legal (owner, 2026-12-04): edited in the repo with review,
// shown here read-only. next.config.ts traces these files into the /content function.

/** Same switch as `site.legalFinal` in apps/web: flip both when the lawyer signs off. */
export const LEGAL_FINAL = false;

export const LEGAL_DOCS = [
  { file: "terms-of-service", title: "Điều khoản sử dụng", webPath: "/terms" },
  { file: "privacy-policy", title: "Chính sách bảo mật", webPath: "/privacy" },
] as const;

export async function readLegalMeta(file: (typeof LEGAL_DOCS)[number]["file"]): Promise<LegalMeta> {
  try {
    const text = await readFile(path.join(process.cwd(), "..", "..", "docs", "legal", `${file}.md`), "utf8");
    return parseLegalMeta(text);
  } catch {
    return { version: null, effective: null };
  }
}
