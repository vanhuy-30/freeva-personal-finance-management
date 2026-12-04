# Kế hoạch implement website (W1–W3)

Bản nháp ngày 2026-12-02, chưa đưa vào `tasks/`. Thiết kế: [W-website.md](../brand/patterns/W-website.md), board `docs/brand/canvas/Web*`, `Ad*`, `App*`.

## Hiện trạng

- `apps/web-admin`: Next 16 (App Router), Tailwind 4, `@freeva/design-tokens`, Sentry, deploy Vercel. Đang có hai trang: tra cứu người dùng và cờ/cấu hình. Đăng nhập bằng một tài khoản email + mật khẩu (`BE-P7-E03`, thay token chung `STAFF_AUTH_TOKEN`).
- Chưa có `apps/web`.
- API đang tự phục vụ hai trang HTML ngoài `/api` là `/verify-email` và `/reset-password` (`auth-link.controller.ts`, `BE-P2-021`). Link trong email lấy gốc từ `APP_LINK_BASE_URL`.
- Xoá tài khoản chỉ làm được trong app (`DELETE /api/v1/account`, cần đăng nhập). Chưa có luồng xoá qua email cho người không còn app.
- Văn bản pháp lý nằm ở `docs/legal/` (bản nháp, chờ luật sư).
- Universal/App Links chưa có vì chưa có domain.

## Thứ tự đề xuất

| Đợt | Nội dung | Gate | Vì sao trước/sau |
|---|---|---|---|
| 1 | W1 khung + trang chủ | v1 | Cần URL công khai cho store (trang giới thiệu, chính sách) |
| 2 | W1 pháp lý + hỗ trợ | v1 | Store bắt buộc có URL chính sách bảo mật |
| 3 | W1 xoá tài khoản qua web (cần API mới) | v1 | Google Play bắt buộc có URL xoá tài khoản |
| 4 | W1 trang link email + Universal/App Links | v1 | Thay trang HTML tạm của API, mở thẳng app từ email |
| 5 | W2 đổi giao diện các màn đã có API | — | Không chặn v1, làm nhanh vì API sẵn |
| 6 | W2 màn thiếu API (`WA-P7-E01`) | post-v1 | Theo backlog hiện tại |
| 7 | W3 web app | post-v1 | Cần phiên đăng nhập kiểu cookie, phạm vi lớn |

## Đợt 1 — `apps/web` và trang chủ (đề xuất `WA-P2-101`)

- Tạo `apps/web`: Next 16 App Router, Tailwind 4, TypeScript, cùng kiểu với `apps/web-admin` (không thêm thư viện UI).
- Màu lấy từ CSS variables của `@freeva/design-tokens`; font Inter qua `next/font`. Không hardcode hex: wash và gradient đầu trang đưa vào token hoặc một file CSS dùng biến token.
- Trang chủ đáp ứng một bố cục từ hai board: 1440 (`WebHome`) và 390 (`WebHomeMobile`). Breakpoint chính 768 và 1200.
- Thành phần dựng lại bằng React và CSS (không chụp ảnh): khung điện thoại, thẻ số dư wash, bàn phím số, chip danh mục, donut báo cáo, chồng thông báo, dải giao dịch chạy ngang.
- Chuyển động: dải chạy và hiệu ứng trượt lên tắt khi `prefers-reduced-motion`.
- FAQ dùng `<details>`; menu ☰ trên điện thoại.
- Trang tĩnh hoàn toàn (SSG), không gọi API.
- SEO: `metadata`, ảnh OG, `sitemap.xml`, `robots.txt`, `lang="vi"`.
- Nút tải app hiện "Sắp ra mắt" cho tới khi có link store (để trong một file cấu hình).
- Hạ tầng: project Vercel thứ hai, Root Directory `apps/web`; job CI `web` (lint, build, test) như `web-admin`.
- Xong khi: build tĩnh qua CI, Lighthouse mobile ≥ 90 (Performance và Accessibility), so ảnh bên cạnh board ở 1440 và 390 không lệch.

## Đợt 2 — Pháp lý và hỗ trợ (`WA-P2-102`)

- `/terms`, `/privacy`: dựng từ `docs/legal/*.md` lúc build, mục lục tự sinh từ tiêu đề. Ghi rõ ngày hiệu lực; chưa có bản luật sư thì không bật index của công cụ tìm kiếm.
- `/support`: câu hỏi thường gặp. Nội dung tạm lấy từ FAQ đang viết trong app (một nguồn chung; khi `WA-P7-E01` có API nội dung thì đổi sang đọc API).
- Xong khi: link từ app (Cá nhân → Điều khoản, Chính sách) trỏ được tới trang web; nội dung khớp bản trong repo.

## Đợt 3 — Xoá tài khoản qua web (`BE-P2-102` + `WA-P2-103`)

API mới (OpenAPI trước):

- `POST /api/v1/account/deletion-requests` `{ email }`: luôn trả 202 dù email có hay không (không lộ tài khoản), giới hạn tần suất theo IP và email, gửi email có link `…/delete-account/confirm#token=…` (token ở fragment như link xác nhận email).
- `POST /api/v1/account/deletion-requests/confirm` `{ token }`: token dùng một lần, hết hạn ngắn; xoá bằng đúng use case của `DELETE /api/v1/account` (cùng transaction, cùng audit `user.account_delete`).
- Không log email hay token.

Web: các màn W1 · 5 (hướng dẫn trong app và ô email), 5b (đã gửi), 5c (xác nhận, email che một phần), 5d (đã xoá), cộng trạng thái link hết hạn.

Xong khi: test tích hợp cho cả hai endpoint (email không tồn tại, token hết hạn, token dùng lại, giới hạn tần suất); điền URL `/delete-account` vào hồ sơ Google Play.

## Đợt 4 — Trang link email và mở app (`WA-P2-104` + `BE-P2-104` + `MOB`)

- Chuyển `/verify-email` và `/reset-password` từ API sang `apps/web` (W1 · 6, board A2 · 10–10c và A2 · 11). Đổi `APP_LINK_BASE_URL` sang domain web; giữ trang của API thêm một thời gian để link cũ trong email vẫn chạy, rồi gỡ.
- `apps/web` phục vụ `/.well-known/apple-app-site-association` và `/.well-known/assetlinks.json`; mobile thêm Associated Domains và intent filter để link mở thẳng app.
- Xong khi: link xác nhận và đặt lại mở được trên trình duyệt thật lẫn mở thẳng app trên iOS và Android.

## Đợt 5 — Admin: giao diện mới cho màn đã có API (`WA-P2-105`)

- Khung sidebar theo W2, token dự án, mục chọn nền ink.
- Làm lại: Đăng nhập (vẫn token chung), Người dùng (tra cứu), Cờ và cấu hình + popup sửa, Gợi ý danh mục (`/admin/category-suggestions`).
- Các mục chưa có API (Tổng quan, Góp ý, Nội dung, Nhật ký) hiện trong sidebar với trạng thái "Sắp có", không dựng số giả.
- Xong khi: các test hiện có của `web-admin` vẫn qua; so ảnh với board `Ad*`.

## Đợt 6 — Admin: màn thiếu API (thuộc `WA-P7-E01` / `BE-P7-E02`, post-v1)

- API admin: số liệu Tổng quan, danh sách và trạng thái góp ý, nội dung FAQ và pháp lý có phiên bản, đọc nhật ký (và chống sửa/xoá bảng audit), khoá tài khoản và đăng xuất từ xa.
- Trước production: thay token chung bằng tài khoản staff thật (phiên, thu hồi, vai trò).

## Đợt 7 — Web app (post-v1, epic mới đề xuất `WA-P7-E03`)

- Cần quyết định trước: phiên trên web (cookie httpOnly + CSRF thay Bearer), CORS cho `app.freeva.io.vn`, có dùng chung code gọi API với admin không.
- Màn theo W3 (Đăng nhập, Tổng quan, Giao dịch + popup ghi, Báo cáo, Ví, Ngân sách, Mục tiêu, Nhập và xuất, Cài đặt); thiết kế còn thiếu Định kỳ, Cho mượn và đi mượn, Đầu tư, Tạo tài khoản.
- Chỉ online, không hàng đợi offline như mobile.

## Cần chủ dự án chốt

1. ~~Domain~~: chốt `freeva.io.vn` (2026-12-03). Đường dẫn tiếng Anh (chủ dự án chốt 2026-12-03): `/terms`, `/privacy`, `/support`, `/delete-account` (`/sent`, `/confirm`), `/verify-email`, `/reset-password`.
2. Hosting `apps/web`: Vercel như admin (đề xuất), hay chờ quyết định hosting production ở Việt Nam (DECISIONS-OPEN #4/#5).
3. Văn bản pháp lý: đăng bản nháp hiện tại (ghi "bản nháp") hay chờ luật sư.
4. Thứ tự: làm đợt 1–4 (W1) trước rồi mới tới admin như trên, hay đổi.
