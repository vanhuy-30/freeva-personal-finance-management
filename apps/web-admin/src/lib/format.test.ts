import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { formatCount, formatDateTime, relativeDay, shortDay } from "./format.ts";

describe("WA-P2-105 formatting", () => {
  it("prints times in Vietnam time", () => {
    assert.equal(formatDateTime("2026-10-12T01:41:00Z"), "12/10/2026 08:41");
    assert.equal(formatDateTime("2026-10-12T17:05:00Z"), "13/10/2026 00:05");
    assert.equal(formatDateTime("nope"), "—");
  });

  it("names today and yesterday by the Vietnam calendar", () => {
    const now = new Date("2026-12-03T02:00:00Z"); // 09:00 on 03/12 in Vietnam
    assert.equal(relativeDay("2026-12-02T18:00:00Z", now), "Hôm nay"); // 01:00 on 03/12
    assert.equal(relativeDay("2026-12-02T16:00:00Z", now), "Hôm qua"); // 23:00 on 02/12
    assert.equal(relativeDay("2026-11-11T03:00:00Z", now), "11/11");
    assert.equal(relativeDay("2025-11-11T03:00:00Z", now), "11/11/2025");
  });

  it("groups counts with dots and shortens days", () => {
    assert.equal(formatCount(0), "0");
    assert.equal(formatCount(820), "820");
    assert.equal(formatCount(11050), "11.050");
    assert.equal(formatCount(1234567), "1.234.567");
    assert.equal(shortDay("2026-11-30"), "30/11");
  });
});
