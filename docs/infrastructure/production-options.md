# Hạ tầng production — lựa chọn và lộ trình

Chốt 2026-12-17 (owner): **phương án 3** cho production giai đoạn đầu. Khi có nhiều người dùng và cần mở rộng thì chuyển sang phương án 4 hoặc 5. Chi phí là ước tính (USD/tháng), kiểm tra lại trang giá của từng nhà trước khi mua. Liên quan: [DECISIONS-OPEN](../project-state/DECISIONS-OPEN.md) #4 / #5, [staging.md](staging.md).

## Đã chọn: phương án 3

| Thành phần | Nhà cung cấp | Ước tính |
|---|---|---|
| API (NestJS + worker trong tiến trình) | [Fly.io](https://fly.io), máy nhỏ chạy liên tục, region Singapore | 3–7 |
| Postgres | [Neon](https://neon.tech), project riêng cho production | 0 (gói free) |
| Web công khai và web admin | [Cloudflare Pages](https://pages.cloudflare.com) (dùng thương mại được; Vercel Hobby chỉ cho phi thương mại) | 0 |
| Mail | Resend, domain `freeva.io.vn` đã xác minh | 0 |
| Crash | Sentry | 0 |
| Backup | GitHub Actions `pg_dump` hằng ngày ra nơi tách khỏi Neon | 0 |

Tổng khoảng 5–12. API luôn chạy nên không còn cold start; các worker (định kỳ, push, mail) chạy đúng giờ.

Việc cần làm khi triển khai (chưa làm):
- Viết `Dockerfile` và `fly.toml` cho `@freeva/api`; chạy `prisma migrate deploy` trước khi start.
- Tách production khỏi `freeva-api` đang phục vụ TestFlight: service, DB Neon, `AUTH_SECRET_KEY`, `RESEND_API_KEY`, `SENTRY_DSN` riêng.
- `TRUST_PROXY_HOPS` theo số proxy thật của Fly.io; kiểm tra trước khi mở rộng (rate limit theo IP).
- Chuyển web (`apps/web`, `apps/web-admin`) từ Vercel sang Cloudflare Pages: kiểm tra build Next.js, biến môi trường, `CORS_ORIGINS`, `assetlinks.json` và `apple-app-site-association` (Universal Links).
- Region Neon gần Singapore để độ trễ DB thấp.
- Thử khôi phục từ backup ít nhất một lần; thêm monitor uptime cho `/api/health`.
- Cổng SMTP: kiểm chứng kết nối Resend (2465) trên Fly.io.

## Lộ trình mở rộng

| Phương án | Khi nào chuyển | Ước tính |
|---|---|---|
| 4. Một VPS chạy tất cả (Docker/Coolify) | Chi phí PaaS đáng kể, cần Redis hoặc công cụ nội bộ cạnh API, và có người vận hành server | 6–15 |
| 5. Cloud lớn (Cloud Run + Cloud SQL hoặc tương đương) | Có doanh thu hoặc đội ngũ, cần scale, SLA, hoặc AI/OCR | 40–80 |

Đóng gói API bằng Docker từ đầu để việc chuyển nhà cung cấp chỉ là đổi nơi chạy container. Nâng Neon lên gói trả phí khi gần giới hạn dung lượng hoặc cần khôi phục theo thời điểm dài hơn.

## Các phương án đã xét, không chọn

- **1.** Render Starter + Neon free + Vercel Hobby (7–10): gần như không phải sửa gì, nhưng Vercel Hobby vướng điều khoản thương mại.
- **2.** Render Starter + Neon trả phí + Vercel Pro (35–50): ổn định hơn, nhưng đắt khi chưa có người dùng.
