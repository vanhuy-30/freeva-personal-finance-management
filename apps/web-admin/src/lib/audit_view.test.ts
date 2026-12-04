import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { auditCsv, auditQuery, auditTime, outcomeLabel, parseAuditFilters, shortId, type AuditEvent } from "./audit_view.ts";

describe("WA-P7-E01 audit view", () => {
  it("reads filters and drops what the API would refuse", () => {
    assert.deepEqual(parseAuditFilters({}), { actorType: undefined, action: undefined, q: undefined, days: 7, page: 1 });
    assert.deepEqual(parseAuditFilters({ actorType: "staff", action: "staff.user_lock", q: " abc ", days: "30", page: "3" }), {
      actorType: "staff",
      action: "staff.user_lock",
      q: "abc",
      days: 30,
      page: 3,
    });
    const bad = parseAuditFilters({ actorType: "admin", action: "DROP TABLE", days: "5", page: "-1" });
    assert.equal(bad.actorType, undefined);
    assert.equal(bad.action, undefined);
    assert.equal(bad.days, 7);
    assert.equal(bad.page, 1);
  });

  it("builds links without defaults", () => {
    assert.equal(auditQuery({ days: 7, page: 1 }), "");
    assert.equal(auditQuery({ actorType: "user", days: 30, page: 2 }, { pageSize: 50 }), "actorType=user&days=30&page=2&pageSize=50");
  });

  it("prints ids, times and results like the board", () => {
    assert.equal(shortId("8f3c2a1e-7b44-4d0c-9a51-2e6f0b9d1c37"), "8f3c2a1e…1c37");
    assert.equal(shortId(null), "—");
    assert.equal(auditTime("2026-11-30T07:02:11Z"), "30/11 14:02:11");
    assert.deepEqual(outcomeLabel({ action: "staff.user_lookup", outcome: "failure" }), { text: "Không tìm thấy", tone: "neutral" });
    assert.deepEqual(outcomeLabel({ action: "staff.sign_in", outcome: "failure" }), { text: "Không thành công", tone: "danger" });
  });

  it("exports CSV with a BOM, quoted cells and no formula injection", () => {
    const event: AuditEvent = {
      id: "e",
      occurredAt: "2026-11-30T07:02:11.000Z",
      actorType: "staff",
      actorId: "11111111-1111-4111-8111-111111111111",
      action: "staff.user_lock",
      targetType: "=cmd",
      targetId: null,
      outcome: "success",
    };
    const csv = auditCsv([event]);
    assert.ok(csv.startsWith("﻿\"Thời gian (UTC)\""));
    assert.match(csv, /"Khoá tài khoản","staff\.user_lock","'=cmd","","Thành công"\r\n$/);
  });
});
