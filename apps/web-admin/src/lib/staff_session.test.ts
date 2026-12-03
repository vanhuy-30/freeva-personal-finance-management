import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  STAFF_SESSION_MAX_AGE,
  clearedStaffCookieOptions,
  normalizeStaffToken,
  staffCookieOptions,
} from "./staff_session.ts";

describe("WA-P2-105 staff cookie", () => {
  it("is httpOnly, strict, site-wide and short-lived", () => {
    const options = staffCookieOptions({ NODE_ENV: "production" });
    assert.deepEqual(options, { httpOnly: true, secure: true, sameSite: "strict", path: "/", maxAge: 8 * 60 * 60 });
    assert.equal(STAFF_SESSION_MAX_AGE, 28800);
  });

  it("is Secure only in production so local http still works", () => {
    assert.equal(staffCookieOptions({ NODE_ENV: "development" }).secure, false);
    assert.equal(staffCookieOptions({}).secure, false);
  });

  it("clears with the same attributes and max-age 0", () => {
    assert.deepEqual(clearedStaffCookieOptions({ NODE_ENV: "production" }), {
      httpOnly: true,
      secure: true,
      sameSite: "strict",
      path: "/",
      maxAge: 0,
    });
  });
});

describe("WA-P2-105 staff token input", () => {
  const token = "a".repeat(32);

  it("trims and accepts a long printable token", () => {
    assert.equal(normalizeStaffToken(`  ${token}\n`), token);
    assert.equal(normalizeStaffToken("Zx9-_.~+/=" + "k".repeat(30)), "Zx9-_.~+/=" + "k".repeat(30));
  });

  it("rejects what the API would refuse anyway", () => {
    assert.equal(normalizeStaffToken(undefined), null);
    assert.equal(normalizeStaffToken(""), null);
    assert.equal(normalizeStaffToken("a".repeat(31)), null);
    assert.equal(normalizeStaffToken("a".repeat(513)), null);
    assert.equal(normalizeStaffToken(`${token} b`), null);
    assert.equal(normalizeStaffToken(`${token}é`), null);
  });
});
