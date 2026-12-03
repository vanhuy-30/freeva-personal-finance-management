/** Site-wide settings. Store links stay null until the apps are published ("Sắp ra mắt"). */
export const site = {
  name: "Freeva",
  url: process.env.NEXT_PUBLIC_SITE_URL ?? "https://freeva.vn",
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
  features: "/#tinh-nang",
  privacy: "/#rieng-tu",
  download: "/#tai-app",
  support: "/hoi-dap",
  deleteAccount: "/xoa-tai-khoan",
  terms: "/dieu-khoan",
  privacyPolicy: "/chinh-sach-bao-mat",
} as const;
