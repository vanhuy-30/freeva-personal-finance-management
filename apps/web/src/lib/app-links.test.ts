import assert from "node:assert/strict";
import { test } from "node:test";
import { appleAppSiteAssociation, assetLinks } from "./app-links.ts";

const fp = Array.from({ length: 32 }, () => "AB").join(":");

test("iOS opens only the reset link in the app", () => {
  const details = appleAppSiteAssociation().applinks.details;
  assert.deepEqual(details[0].appIDs, ["K6PQF8DYGA.com.vanhuy.freeva"]);
  assert.deepEqual(details[0].components.map((c) => c["/"]), ["/reset-password"]);
});

test("Android lists only well-formed fingerprints, or nothing", () => {
  assert.deepEqual(assetLinks(""), []);
  assert.deepEqual(assetLinks("nope"), []);
  const [entry] = assetLinks(` ${fp.toLowerCase()} , bad`);
  assert.equal(entry.target.package_name, "com.vanhuy.freeva");
  assert.deepEqual(entry.target.sha256_cert_fingerprints, [fp]);
});
