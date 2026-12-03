# @freeva/web

Trang công khai của Freeva (W1): trang chủ, Hỏi đáp, Xoá tài khoản, Điều khoản, Chính sách bảo mật.
Next.js App Router, port **3002**, toàn bộ trang render tĩnh, không gọi API.

Local: `pnpm --filter @freeva/web dev`. Kiểm tra: `lint`, `test`, `build` (cùng filter).

- Thiết kế: board `docs/brand/canvas/Web*.dc.html`, quy tắc trong `docs/brand/patterns/W-website.md`.
  Màu chỉ lấy từ `@freeva/design-tokens`; bản pha trong suốt dùng `color-mix` trong `src/app/globals.css`.
- Điều khoản và Chính sách bảo mật đọc thẳng từ `docs/legal/*.md` lúc build (`src/lib/legal.ts`).
  Sửa văn bản ở đó rồi build lại. Khi bản chính thức được duyệt, đặt `legalFinal: true` trong
  `src/lib/site.ts` để bỏ `noindex` và đưa hai trang vào sitemap.
- Biến môi trường (tuỳ chọn):
  - `NEXT_PUBLIC_SITE_URL`: domain chính thức, mặc định `https://freeva.vn`.
  - `NEXT_PUBLIC_SUPPORT_EMAIL`: email hỗ trợ. Chưa đặt thì footer, Hỏi đáp và Xoá tài khoản ẩn phần email.
- Nút App Store / Google Play hiện là "Sắp ra mắt"; điền `appStoreUrl` / `playStoreUrl` trong `src/lib/site.ts` khi có link.
- Hosting: Vercel, project riêng với root `apps/web` (`vercel.json`).
