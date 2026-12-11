import type { Metadata } from "next";
import { Be_Vietnam_Pro } from "next/font/google";
import { site } from "@/lib/site";
import "./globals.css";

const font = Be_Vietnam_Pro({ variable: "--font-site", subsets: ["latin", "latin-ext", "vietnamese"], weight: ["400", "500", "600", "700"] });
const title = "Freeva · Biết mình đã tiêu gì, còn bao nhiêu";

export const metadata: Metadata = {
  metadataBase: new URL(site.url),
  title: { default: title, template: "%s · Freeva" },
  description: site.description,
  openGraph: { type: "website", locale: "vi_VN", siteName: site.name, title, description: site.description },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="vi" className={font.variable}>
      <body>
        <a className="skip-link" href="#main">
          Đi tới nội dung chính
        </a>
        <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>{children}</div>
      </body>
    </html>
  );
}
