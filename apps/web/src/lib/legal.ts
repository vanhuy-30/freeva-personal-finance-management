import { readFileSync } from "node:fs";
import path from "node:path";
import { renderLegal, type LegalDoc } from "./markdown";

/** Legal texts live in docs/legal (single source, same files the app and lawyer review use). Read at build time. */
export function loadLegal(name: "terms-of-service" | "privacy-policy"): LegalDoc {
  const file = path.join(process.cwd(), "..", "..", "docs", "legal", `${name}.md`);
  return renderLegal(readFileSync(file, "utf8"));
}
