import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  STAFF_SESSION_MAX_AGE,
  clearedStaffCookieOptions,
  normalizeStaffToken,
  readSignIn,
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

describe("BE-P7-E03 session token in the cookie", () => {
  it("accepts only the API's 64-hex session token", () => {
    const token = "0123456789abcdef".repeat(4);
    assert.equal(normalizeStaffToken(token), token);
    assert.equal(normalizeStaffToken(undefined), null);
    assert.equal(normalizeStaffToken(""), null);
    assert.equal(normalizeStaffToken(token.slice(1)), null);
    assert.equal(normalizeStaffToken(token.toUpperCase()), null);
    assert.equal(normalizeStaffToken(`${token} `), null);
  });
});

describe("BE-P7-E03 sign-in form input", () => {
  it("trims and lower-cases the email and keeps the password as typed", () => {
    assert.deepEqual(readSignIn("  Owner@Example.com ", " pass word "), { email: "owner@example.com", password: " pass word " });
  });

  it("refuses what the API would refuse anyway", () => {
    assert.equal(readSignIn(null, "x"), null);
    assert.equal(readSignIn("not-an-email", "x"), null);
    assert.equal(readSignIn("a@b.c", ""), null);
    assert.equal(readSignIn("a@b.c", "x".repeat(129)), null);
    assert.equal(readSignIn(`${"a".repeat(251)}@b.c`, "x"), null);
  });
});
