/**
 * Minimal Markdown → HTML for the legal texts in docs/legal (headings, paragraphs, lists, tables, bold, links).
 * The input is our own repo content, but everything is escaped anyway; no raw HTML passes through.
 */

export type TocItem = { id: string; title: string };
export type LegalDoc = { title: string; effective: string | null; updated: string | null; html: string; toc: TocItem[] };

function escape(text: string): string {
  return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

export function inline(text: string): string {
  let out = escape(text);
  out = out.replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>");
  out = out.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_m, label: string, href: string) => {
    const safe = /^(https?:|mailto:|\/|#)/.test(href) ? href : "#";
    return `<a href="${safe}">${label}</a>`;
  });
  return out;
}

const META = /^\*\*(Phiên bản|Ngày có hiệu lực|Ngày cập nhật gần nhất):\*\*\s*(.*?)\s*$/;

export function renderLegal(source: string): LegalDoc {
  const lines = source.replace(/\r\n/g, "\n").split("\n");
  const html: string[] = [];
  const toc: TocItem[] = [];
  let title = "";
  let effective: string | null = null;
  let updated: string | null = null;
  let para: string[] = [];
  let list: { ordered: boolean; items: string[] } | null = null;
  let table: string[][] | null = null;

  const flushPara = () => {
    if (para.length) html.push(`<p>${para.map((l) => inline(l.replace(/\s{2,}$/, ""))).join("<br>")}</p>`);
    para = [];
  };
  const flushList = () => {
    if (list) {
      const tag = list.ordered ? "ol" : "ul";
      html.push(`<${tag}>${list.items.map((i) => `<li>${inline(i)}</li>`).join("")}</${tag}>`);
    }
    list = null;
  };
  const flushTable = () => {
    if (table && table.length) {
      const [head, ...rows] = table;
      html.push(
        `<table><thead><tr>${head.map((c) => `<th>${inline(c)}</th>`).join("")}</tr></thead><tbody>${rows
          .map((r) => `<tr>${r.map((c) => `<td>${inline(c)}</td>`).join("")}</tr>`)
          .join("")}</tbody></table>`,
      );
    }
    table = null;
  };
  const flushAll = () => {
    flushPara();
    flushList();
    flushTable();
  };

  for (const raw of lines) {
    const line = raw.trimEnd();
    const meta = line.match(META);
    if (meta) {
      if (meta[1] === "Ngày có hiệu lực") effective = meta[2];
      if (meta[1] === "Ngày cập nhật gần nhất") updated = meta[2];
      continue;
    }
    if (!line.trim()) {
      flushAll();
      continue;
    }
    const heading = line.match(/^(#{1,4})\s+(.*)$/);
    if (heading) {
      flushAll();
      const level = heading[1].length;
      const text = heading[2].trim();
      if (level === 1) {
        title = text;
      } else if (level === 2) {
        const id = `m${toc.length + 1}`;
        toc.push({ id, title: text });
        html.push(`<h2 id="${id}">${inline(text)}</h2>`);
      } else {
        html.push(`<h3>${inline(text)}</h3>`);
      }
      continue;
    }
    if (line.trimStart().startsWith("|")) {
      flushPara();
      flushList();
      const cells = line.trim().replace(/^\||\|$/g, "").split("|").map((c) => c.trim());
      if (cells.every((c) => /^:?-{2,}:?$/.test(c))) continue;
      table = table ?? [];
      table.push(cells);
      continue;
    }
    const bullet = line.match(/^\s*[-*]\s+(.*)$/);
    const numbered = line.match(/^\s*\d+[.)]\s+(.*)$/);
    if (bullet || numbered) {
      flushPara();
      flushTable();
      const ordered = Boolean(numbered);
      if (!list || list.ordered !== ordered) {
        flushList();
        list = { ordered, items: [] };
      }
      list.items.push((bullet ?? numbered)![1]);
      continue;
    }
    if (list && /^\s{2,}\S/.test(raw)) {
      list.items[list.items.length - 1] += ` ${line.trim()}`;
      continue;
    }
    flushList();
    flushTable();
    para.push(line);
  }
  flushAll();
  return { title, effective, updated, html: html.join("\n"), toc };
}
