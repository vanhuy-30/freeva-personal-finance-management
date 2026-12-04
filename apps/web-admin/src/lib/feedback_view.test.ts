import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  appVersionLabel,
  feedbackCsv,
  feedbackQuery,
  maskEmail,
  parseFeedbackFilters,
  replyHref,
  sentAgo,
  sentAt,
  type FeedbackItem,
} from "./feedback_view.ts";

describe("WA-P7-E01 feedback view", () => {
  it("reads filters, defaults to not handled, drops what the API would refuse", () => {
    assert.deepEqual(parseFeedbackFilters({}), { kind: undefined, topic: undefined, status: "open", page: 1, id: undefined });
    const id = "8F3C2A1E-7B44-4C1D-9A2B-2E6F0B9D1C37";
    assert.deepEqual(parseFeedbackFilters({ kind: "bug", topic: "wallets", status: "all", page: "2", id }), {
      kind: "bug",
      topic: "wallets",
      status: "all",
      page: 2,
      id: id.toLowerCase(),
    });
    const bad = parseFeedbackFilters({ kind: "spam", topic: "x", status: "seen", page: "0", id: "nope" });
    assert.deepEqual(bad, { kind: undefined, topic: undefined, status: "open", page: 1, id: undefined });
  });

  it("leaves defaults out of the query", () => {
    assert.equal(feedbackQuery({ status: "open", page: 1 }), "");
    assert.equal(feedbackQuery({ kind: "idea", status: "handled", page: 3 }, { pageSize: 50, id: undefined }), "kind=idea&status=handled&page=3&pageSize=50");
  });

  it("prints times like the board, in Vietnam time", () => {
    const now = new Date("2026-11-30T07:00:00Z"); // 14:00 in Vietnam
    assert.equal(sentAgo("2026-11-30T06:59:40Z", now), "Vừa xong");
    assert.equal(sentAgo("2026-11-30T06:48:00Z", now), "12 phút trước");
    assert.equal(sentAgo("2026-11-30T04:00:00Z", now), "3 giờ trước");
    assert.equal(sentAgo("2026-11-29T10:00:00Z", now), "Hôm qua");
    assert.equal(sentAgo("2026-11-28T10:00:00Z", now), "28/11");
    assert.equal(sentAgo("2025-11-28T10:00:00Z", now), "28/11/2025");
    assert.equal(sentAt("2026-11-30T06:48:00Z"), "30/11 13:48");
  });

  it("formats version, masks email, builds the reply link", () => {
    assert.equal(appVersionLabel("1.0.0+12"), "1.0.0 (12)");
    assert.equal(appVersionLabel("1.0.0"), "1.0.0");
    assert.equal(maskEmail("lan.nguyen@gmail.com"), "lan.ng•••@gmail.com");
    assert.equal(maskEmail("ab@x.vn"), "a•••@x.vn");
    assert.ok(replyHref("lan+a@gmail.com").startsWith("mailto:lan%2Ba@gmail.com?subject="));
  });

  it("writes a CSV without email, with formula cells defused", () => {
    const item: FeedbackItem = {
      id: "f1",
      kind: "bug",
      topic: "record",
      message: '=HYPERLINK("x") "quoted"',
      allowReply: true,
      appVersion: "1.0.0+12",
      createdAt: "2026-11-30T06:48:00.000Z",
      handledAt: null,
    };
    const csv = feedbackCsv([item]);
    assert.ok(csv.startsWith("﻿"));
    assert.ok(csv.includes(`"'=HYPERLINK(""x"") ""quoted"""`));
    assert.ok(csv.includes('"Lỗi","Ghi chi"'));
  });
});
