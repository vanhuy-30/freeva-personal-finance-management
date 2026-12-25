/** Single-use tokens from Freeva emails: 64 lowercase hex characters, carried in the URL fragment. */
const TOKEN = /^[a-f0-9]{64}$/;

/** Reads `token` from a fragment like `#token=…`; null when missing or malformed. */
export function tokenFromHash(hash: string): string | null {
  const raw = new URLSearchParams(hash.replace(/^#/, "")).get("token")?.trim().toLowerCase();
  return raw && TOKEN.test(raw) ? raw : null;
}

export type Lang = "vi" | "en";

/** The language of the email, from `lang` in the fragment; Vietnamese unless it says `en`. */
export function langFromHash(hash: string): Lang {
  return new URLSearchParams(hash.replace(/^#/, "")).get("lang") === "en" ? "en" : "vi";
}

/** `minh@gmail.com` → `mi•••@gmail.com`, same rule as the API. */
export function maskEmail(email: string): string {
  const at = email.lastIndexOf("@");
  if (at < 1) return "•••";
  const local = email.slice(0, at);
  return `${local.slice(0, Math.min(2, local.length - 1) || 1)}•••${email.slice(at)}`;
}
