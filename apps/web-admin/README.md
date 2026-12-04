# @freeva/web-admin

Next.js App Router, port **3001**. Theme từ `@freeva/design-tokens`.

Local: `cp .env.example .env.local` rồi `pnpm --filter @freeva/web-admin dev`.

Giao diện theo board W2 (`WA-P2-105`, `docs/brand/canvas/Ad*.dc.html`): đăng nhập `/login` bằng email + mật khẩu của tài khoản admin (`BE-P7-E03`; token phiên lưu cookie httpOnly 8 giờ, xem `docs/architecture/security.md`; tạo tài khoản: `pnpm --filter @freeva/api staff:account`, xem `backend/api/README.md`), rồi sidebar Tổng quan, Người dùng (`/users`), Cờ và cấu hình (`/config`, `WA-P5-001`), Góp ý, Gợi ý danh mục (`/suggestions`), Nội dung, Nhật ký. Màn chưa có API admin hiện "Sắp có".

Staging: Vercel — [docs/infrastructure/staging.md](../../docs/infrastructure/staging.md), `vercel.json`.

Brand asset (`WA-P1-001`): `src/app/icon.png` là bản sao nguyên vẹn của
[`docs/brand/freeva-app-icon.png`](../../docs/brand/freeva-app-icon.png) và
được Next.js phục vụ làm favicon; metadata icon trong `src/app/layout.tsx` trỏ
đến `/icon.png`. Khi thay asset gốc, copy lại file này. Admin không dùng logo, chỉ chữ "Freeva" như board W2.
