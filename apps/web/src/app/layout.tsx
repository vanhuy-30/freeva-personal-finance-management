import type { Metadata } from "next";
import { Inter } from "next/font/google";
import { site } from "@/lib/site";
import "./globals.css";

const inter = Inter({ variable: "--font-inter", subsets: ["latin", "latin-ext", "vietnamese"], weight: ["400", "500", "600"] });

export const metadata: Metadata = {
  metadataBase: new URL(site.url),
  title: { default: "Freeva · Tiêu thoải mái, cuối tháng vẫn dư", template: "%s · Freeva" },
  description: site.description,
  openGraph: { type: "website", locale: "vi_VN", siteName: site.name, title: "Freeva · Tiêu thoải mái, cuối tháng vẫn dư", description: site.description },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="vi" className={inter.variable}>
      <body>
        <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>{children}</div>
      </body>
    </html>
  );
}
