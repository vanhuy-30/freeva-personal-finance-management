import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { EMPTY_FAQ, faqBody, faqProblem, moveItem, parseLegalMeta, placementSummary } from "./faq_admin.ts";

describe("WA-P7-E01 Nội dung", () => {
  it("summarises where an item shows", () => {
    assert.equal(placementSummary({ showInApp: true, showOnSupport: true, showOnHome: false }), "Hiện ở: App, trang Hỏi đáp trên web");
    assert.equal(placementSummary({ showInApp: false, showOnSupport: false, showOnHome: true }), "Hiện ở: trang chủ web");
    assert.equal(placementSummary({ showInApp: false, showOnSupport: false, showOnHome: false }), "Chưa chọn nơi hiện");
  });

  it("checks the form like the API does", () => {
    const ok = { ...EMPTY_FAQ, questionVi: "Hỏi?", answerVi: "Đáp." };
    assert.equal(faqProblem(ok, true), null);
    assert.equal(faqProblem({ ...ok, questionVi: "  " }, false), "Nhập câu hỏi.");
    assert.equal(faqProblem({ ...ok, answerVi: "" }, false), "Nhập câu trả lời.");
    assert.equal(faqProblem({ ...ok, answerEn: "x".repeat(2001) }, false), "Câu trả lời tối đa 2000 ký tự.");
    const nowhere = { ...ok, showInApp: false, showOnSupport: false };
    assert.equal(faqProblem(nowhere, false), null);
    assert.equal(faqProblem(nowhere, true), "Chọn ít nhất một nơi hiện để xuất bản.");
  });

  it("trims and sends empty English as null", () => {
    const body = faqBody({ ...EMPTY_FAQ, questionVi: " Hỏi? ", answerVi: "Đáp.", questionEn: "  ", answerEn: " Answer " }, true);
    assert.deepEqual(body, { ...EMPTY_FAQ, questionVi: "Hỏi?", answerVi: "Đáp.", questionEn: null, answerEn: "Answer", published: true });
  });

  it("moves an item", () => {
    assert.deepEqual(moveItem(["a", "b", "c", "d"], 0, 2), ["b", "c", "a", "d"]);
    assert.deepEqual(moveItem(["a", "b", "c"], 2, 0), ["c", "a", "b"]);
    assert.deepEqual(moveItem(["a", "b"], 1, 5), ["a", "b"]);
  });

  it("reads version and effective date from a legal file", () => {
    const md = "# ĐIỀU KHOẢN\n\n**Phiên bản:** 1.0  \n**Ngày có hiệu lực:** 01/01/2027 \n**Ngày cập nhật gần nhất:** 19/11/2026\n";
    assert.deepEqual(parseLegalMeta(md), { version: "1.0", effective: "01/01/2027" });
    assert.deepEqual(parseLegalMeta("# Không có"), { version: null, effective: null });
  });
});
