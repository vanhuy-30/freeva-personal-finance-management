import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { downloadLink, mainNav } from "./nav.ts";

describe("WA-P2-106 main navigation", () => {
  it("lists the three sections in order and no Công cụ", () => {
    assert.deepEqual(
      mainNav.map((l) => [l.label, l.href]),
      [
        ["Tính năng", "/#features"],
        ["Riêng tư", "/#privacy"],
        ["Hỏi đáp", "/support"],
      ],
    );
  });

  it("points Tải app at the download block", () => {
    assert.deepEqual(downloadLink, { href: "/#download", label: "Tải app" });
  });
});
