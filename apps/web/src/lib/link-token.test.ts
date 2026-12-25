import assert from "node:assert/strict";
import { test } from "node:test";
import { linkCopy } from "./link-copy.ts";
import { langFromHash, maskEmail, tokenFromHash } from "./link-token.ts";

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

test("reads the email's language from the fragment, Vietnamese otherwise", () => {
  assert.equal(langFromHash(`#token=${token}&lang=en`), "en");
  assert.equal(langFromHash(`#token=${token}`), "vi");
  assert.equal(langFromHash(`#token=${token}&lang=fr`), "vi");
  assert.equal(langFromHash(""), "vi");
});

test("English link pages have no Vietnamese left", () => {
  assert.doesNotMatch(JSON.stringify(linkCopy.en), /[àáảãạăâđèéêìíòóôơùúưỳý]/i);
});
