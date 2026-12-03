/** Freeva API origin for the few pages that call it (deletion, email links). CORS must list this site. */
export const apiBase = (process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:4000").replace(/\/+$/, "");

/** Site-wide settings. Store links stay null until the apps are published ("Sắp ra mắt"). */
export const site = {
  name: "Freeva",
  url: process.env.NEXT_PUBLIC_SITE_URL ?? "https://freeva.io.vn",
  description:
    "Ghi chi tiêu trong vài giây và luôn biết mình còn bao nhiêu để tiêu. Không cần liên kết ngân hàng.",
  appStoreUrl: null as string | null,
  playStoreUrl: null as string | null,
  supportEmail: process.env.NEXT_PUBLIC_SUPPORT_EMAIL ?? null,
  /** Legal texts are drafts awaiting a lawyer: keep them out of search engines until this flips. */
  legalFinal: false,
};

export const routes = {
  home: "/",
  features: "/#features",
  privacy: "/#privacy",
  download: "/#download",
  support: "/support",
  deleteAccount: "/delete-account",
  deleteSent: "/delete-account/sent",
  deleteConfirm: "/delete-account/confirm",
  verifyEmail: "/verify-email",
  resetPassword: "/reset-password",
  terms: "/terms",
  privacyPolicy: "/privacy",
} as const;
