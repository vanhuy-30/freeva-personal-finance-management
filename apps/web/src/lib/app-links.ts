/**
 * Universal Links (iOS) and App Links (Android) for the email links (BE-P2-104 / WA-P2-104).
 * Only `/reset-password` opens the app: email verification and account deletion finish on the web.
 */
export const IOS_APP_ID = "K6PQF8DYGA.com.vanhuy.freeva";
export const ANDROID_PACKAGE = "com.vanhuy.freeva";
export const APP_LINK_PATHS = ["/reset-password"];

export function appleAppSiteAssociation() {
  return {
    applinks: {
      details: [{ appIDs: [IOS_APP_ID], components: APP_LINK_PATHS.map((path) => ({ "/": path, comment: "Email link: new password" })) }],
    },
  };
}

/**
 * SHA-256 fingerprints of the Android signing certificates (Play App Signing key, plus the upload
 * or debug key when testing), comma separated, from `ANDROID_CERT_SHA256`. Without them the file
 * lists nothing and Android simply keeps opening the link in the browser.
 */
export function assetLinks(fingerprints = process.env.ANDROID_CERT_SHA256 ?? "") {
  const list = fingerprints
    .split(",")
    .map((f) => f.trim().toUpperCase())
    .filter((f) => /^([0-9A-F]{2}:){31}[0-9A-F]{2}$/.test(f));
  if (list.length === 0) return [];
  return [
    {
      relation: ["delegate_permission/common.handle_all_urls"],
      target: { namespace: "android_app", package_name: ANDROID_PACKAGE, sha256_cert_fingerprints: list },
    },
  ];
}
