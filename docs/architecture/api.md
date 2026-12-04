# API

- Base: `/api`. Version prefix khi breaking: `/api/v1` (bắt đầu gắn từ Phase 1 auth).
- Public scaffold: `GET /api/health`.
- Admin P0: `POST /api/admin/user-lookups`, Bearer staff, body chứa chính xác một trong `userId` / `email`; không đặt PII trong query string.
- Source of truth: [packages/api-contracts/openapi.yaml](../../packages/api-contracts/openapi.yaml).
- Error envelope:

```json
{ "error": { "code": "VALIDATION_ERROR", "message": "…", "details": [] } }
```

- Money fields: string integer `amountMinor` + `currency`. Báo cáo dùng cùng dạng string cho `*Minor`, có thể vượt int64, không quy đổi FX trong báo cáo kỳ; khối `converted` chỉ để hiển thị: [reports.md](reports.md) (`BE-P1-007`, `BE-P2-013`). Tỷ giá người dùng nhập: `GET /fx-rates`, `PUT|DELETE /fx-rates/{from}/{to}`; tiền tệ hiển thị: `PUT /profile/display-currency`.
- `Idempotency-Key` UUID bắt buộc cho POST tạo giao dịch, trùng `legs[0].clientId`; unique owner/clientId cho mỗi leg. [CRUD transactions](transactions.md).
- `POST /api/v1/sync` áp hàng đợi create/update/delete giao dịch, idempotent theo `clientId`, conflict không ghi đè. [Sync](sync.md) (`BE-P1-009`).
- `GET /api/v1/account/export` và `DELETE /api/v1/account`: snapshot JSON và xóa tài khoản ngay, audit fail closed. [Account privacy](account-privacy.md) (`BE-P1-010`).
- Auth user: opaque Bearer 7 ngày (`/api/v1/auth`, `/api/v1/sessions`), xem [ADR 009](adr/009-email-auth-sessions.md). Mỗi thiết bị một phiên: app gửi `device` khi đăng nhập, đăng nhập lại cùng `device.id` thì phiên cũ của máy đó bị xoá (BE-P6-001). Admin (`BE-P7-E03`): một tài khoản email + mật khẩu, `POST /api/admin/sessions` trả phiên opaque 8 giờ; mọi `/api/admin/*` cần Bearer phiên đó, đăng xuất là phiên hết dùng được.

Workflow: sửa OpenAPI → PR cùng Nest DTO → client cập nhật.
