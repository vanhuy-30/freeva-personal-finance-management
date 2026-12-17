# Quyết định còn mở

Đề xuất — chưa phải cam kết pháp lý/vận hành.

| # | Câu hỏi | Đề xuất hiện tại | Status |
|---|---|---|---|
| 1 | Nền tảng phát hành | iOS + Android (Flutter). Web consumer sau. Admin = Next nội bộ. | Chốt stack; web user chưa |
| 2 | Thị trường / pháp lý | Việt Nam, PDPD. Không cần luật sư (owner, 2026-12-04: app làm chơi, thử nghiệm). | Chốt 2026-12-04 |
| 3 | Offline MVP | Queue giao dịch `POST /api/v1/sync`, optimistic version, không ghi đè, không CRDT (`BE-P1-009`) | Chốt 2026-10-09 |
| 4 | Backend self vs managed | Local = Compose. **Staging / app thử** = Render (API) + Neon (Postgres, từ 2026-12) + Vercel (web-admin). **Production** giai đoạn đầu = Fly.io (API) + Neon (Postgres) + Cloudflare Pages (web); mở rộng thì VPS hoặc cloud lớn — [production-options.md](../infrastructure/production-options.md). Không ràng buộc region (#5). | Staging chốt 2026-09-18; prod chốt 2026-12-17 |
| 5 | Region dữ liệu | **Bỏ ràng buộc Việt Nam** (2026-12-04, owner): production chọn hosting theo chi phí, không bắt buộc đặt ở Việt Nam. Bản chốt 2026-09-18 (production primary Việt Nam) không còn hiệu lực. | Chốt lại 2026-12-04 |
| 6 | Nguồn FX / giá / bank | FX tay ở MVP; partner Phase 6. Đề xuất đầy đủ và 8 câu cần chốt: [ADR 015](../architecture/adr/015-investment-foreign-currency-and-auto-prices.md) | Mở |
| 7 | Free vs Premium | Core miễn phí; thu phí mở rộng Phase 7 | Đề xuất |
| 8 | Quy mô đội / QA / budget | Solo/small; process nhẹ | Mở |
| 9 | Crash tooling | **Sentry** cho staging (`INF-P1-001`, ADR 011). SDK tắt khi không có DSN. DSN đặt trên Render/Vercel và `--dart-define` mobile; không commit. Event live chờ project Sentry. | Chốt vendor staging 2026-10-12; DSN vận hành còn mở |
| 10 | Security contact | email TBD | Mở |
| 11 | Push provider | **Firebase Cloud Messaging** (`BE-P2-015`, ADR 013). Push tắt khi thiếu `FCM_SERVICE_ACCOUNT_*`. Cần owner tạo project Firebase, tải `google-services.json` / `GoogleService-Info.plist` (gitignore), upload APNs key, đặt service account trên host. | Chốt vendor 2026-10-30; project Firebase còn mở |
| 12 | Hướng AI | Chưa chốt AI chạy trên máy hay dịch vụ ngoài. Phần cần AI (OCR, Ask Freeva) gom về Phase 8, ADR ở `PRD-P8-E01`. | Mở (2026-11-11) |
| 13 | Cấu hình sản phẩm | Số và cấu hình mang nghĩa sản phẩm (ngưỡng, giới hạn, danh sách, bật/tắt) nằm ở server, sửa trên web admin; app không hardcode (`BE-P5-E08`, `WA-P5-001`, `BE-P5-001`). | Chốt 2026-11-11 |
| 14 | Nhập sao kê ngân hàng | Không làm (`BE-P5-E01` wont). Nhập CSV từ app khác giữ nguyên. | Chốt 2026-11-11 |
