import assert from "node:assert/strict";
import { test } from "node:test";
import { maskEmail, tokenFromHash } from "./link-token.ts";

const token = "a".repeat(64);

test("reads a valid token from the fragment only", () => {
  assert.equal(tokenFromHash(`#token=${token}`), token);
  assert.equal(tokenFromHash(`#token=${token.toUpperCase()}`), token);
  assert.equal(tokenFromHash(`token=${token}&x=1`), token);
  assert.equal(tokenFromHash("#token=abc"), null);
  assert.equal(tokenFromHash(""), null);
  assert.equal(tokenFromHash(`#token=${token}z`), null);
});

test("masks emails like the API", () => {
  assert.equal(maskEmail("minh@gmail.com"), "mi•••@gmail.com");
  assert.equal(maskEmail("ab@x.vn"), "a•••@x.vn");
  assert.equal(maskEmail("a@x.vn"), "a•••@x.vn");
  assert.equal(maskEmail("broken"), "•••");
});
