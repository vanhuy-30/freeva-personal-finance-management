import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { easeOutCubic, formatVnd } from "./count.ts";

describe("WA-P2-106 count-up helpers", () => {
  it("eases out and clamps", () => {
    assert.equal(easeOutCubic(0), 0);
    assert.equal(easeOutCubic(1), 1);
    assert.equal(easeOutCubic(2), 1);
    assert.equal(easeOutCubic(-1), 0);
    assert.ok(easeOutCubic(0.5) > 0.5);
  });

  it("groups thousands the Vietnamese way", () => {
    assert.equal(formatVnd(4131000), "4.131.000");
    assert.equal(formatVnd(0), "0");
  });
});
