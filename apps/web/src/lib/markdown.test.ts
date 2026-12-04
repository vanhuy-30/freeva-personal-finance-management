import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { inline, renderLegal } from "./markdown.ts";

test("escapes HTML and keeps bold and safe links", () => {
  assert.equal(inline("<b>x</b> **đậm**"), "&lt;b&gt;x&lt;/b&gt; <strong>đậm</strong>");
  assert.equal(inline("[a](https://freeva.vn)"), '<a href="https://freeva.vn">a</a>');
  assert.equal(inline("[a](javascript:alert(1))"), '<a href="#">a</a>)');
});

test("reads title, dates and table of contents", () => {
  const doc = renderLegal(
    [
      "# ĐIỀU KHOẢN",
      "",
      "**Phiên bản:** 1.0  ",
      "**Ngày có hiệu lực:** 01/01/2027  ",
      "**Ngày cập nhật gần nhất:** 19/11/2026",
      "",
      "Mở đầu.",
      "",
      "## 1. Một",
      "- **A:** a",
      "- B",
      "",
      "### 1.1. Con",
      "1. x",
      "2. y",
      "",
      "| Cột | Giá trị |",
      "|---|---|",
      "| a | b |",
    ].join("\n"),
  );
  assert.equal(doc.title, "ĐIỀU KHOẢN");
  assert.equal(doc.effective, "01/01/2027");
  assert.equal(doc.updated, "19/11/2026");
  assert.deepEqual(doc.toc, [{ id: "m1", title: "1. Một" }]);
  assert.match(doc.html, /<p>Mở đầu.<\/p>/);
  assert.match(doc.html, /<ul><li><strong>A:<\/strong> a<\/li><li>B<\/li><\/ul>/);
  assert.match(doc.html, /<ol><li>x<\/li><li>y<\/li><\/ol>/);
  assert.match(doc.html, /<th>Cột<\/th>/);
  assert.doesNotMatch(doc.html, /Phiên bản/);
});

test("renders both real legal documents", () => {
  for (const name of ["terms-of-service", "privacy-policy"]) {
    const doc = renderLegal(readFileSync(new URL(`../../../../docs/legal/${name}.md`, import.meta.url), "utf8"));
    assert.ok(doc.title.length > 0, name);
    assert.ok(doc.toc.length >= 10, name);
    assert.ok(doc.effective, name);
    assert.doesNotMatch(doc.html, /<script/i);
  }
});
