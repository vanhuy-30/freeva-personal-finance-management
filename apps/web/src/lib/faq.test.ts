import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { parseFaq } from "./faq.ts";

describe("WA-P7-E01 FAQ from the API", () => {
  it("reads question/answer pairs in order", () => {
    assert.deepEqual(parseFaq({ items: [{ id: "a", question: "Hỏi?", answer: "Đáp." }] }), [["Hỏi?", "Đáp."]]);
    assert.deepEqual(parseFaq({ items: [] }), []);
  });

  it("refuses anything else so the page falls back to its own list", () => {
    assert.equal(parseFaq(null), null);
    assert.equal(parseFaq({ items: "x" }), null);
    assert.equal(parseFaq({ items: [{ question: "Hỏi?" }] }), null);
  });
});
