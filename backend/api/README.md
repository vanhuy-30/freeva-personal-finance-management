# @freeva/api

NestJS + Prisma. Phase 0: `GET /api/health`.

```bash
cp .env.example .env
# from repo root
make up
pnpm --filter @freeva/api prisma:generate
pnpm --filter @freeva/api prisma:migrate
make api
```

Money helpers: `src/core/money`. Schema: ADR 007 / `prisma/schema.prisma`.

Staging (Render): [docs/infrastructure/staging.md](../../docs/infrastructure/staging.md), Blueprint `render.yaml` ở root. Migrate: `prisma:migrate:deploy`.

## Tài khoản web admin (BE-P7-E03)

Web admin có đúng một tài khoản (email + mật khẩu), lưu trong bảng `StaffAccount`. Tạo lần đầu, hoặc đổi email/mật khẩu (đăng xuất mọi phiên cũ), bằng:

```sh
pnpm --filter @freeva/api staff:account -- --email you@example.com
```

Script hỏi mật khẩu hai lần, không hiện chữ (12–128 ký tự, có chữ và số), cần `DATABASE_URL` trỏ đúng DB đã migrate. Staging trên Render: chạy từ máy local với `DATABASE_URL` là External Database URL, xem [staging.md](../../docs/infrastructure/staging.md). Đăng nhập qua `POST /api/admin/sessions`; mọi endpoint `/api/admin/*` cần Bearer phiên đó.

## Email auth / sessions — BE-P1-001, BE-P1-002

Thiết kế: [ADR 009](../../docs/architecture/adr/009-email-auth-sessions.md). Contract: [OpenAPI](../../packages/api-contracts/openapi.yaml).

1. Apply migrations (`pnpm --filter @freeva/api prisma:migrate:deploy`). Migration thêm auth tables, chuẩn hóa email và seed VND nếu chưa có; dừng nếu legacy email collision.
2. Đặt `AUTH_SECRET_KEY` bằng kết quả `openssl rand -hex 32` trong `.env` local hoặc secret manager. Giữ cùng key cho mọi API instance, không commit.
3. Đặt `MAIL_PROVIDER=smtp`, `SMTP_HOST`, `SMTP_PORT`, `MAIL_FROM`; `SMTP_USER` + `SMTP_PASSWORD` nếu server yêu cầu. Staging dùng `MAIL_PROVIDER=resend`, `MAIL_FROM="Freeva <onboarding@resend.dev>"`, `SMTP_PORT=2465` và secret `RESEND_API_KEY`; xem [runbook email](../../docs/infrastructure/email.md). Local Compose Mailhog: localhost:1025, UI localhost:8025. Staging/prod bắt buộc TLS, không dùng Mailhog. App fail startup nếu thiếu key/SMTP config.
4. Register → login ngay; có thể lấy mã trong email để verify sau. Login không tự đánh dấu email đã xác thực. Email được gửi bởi outbox worker mỗi 5 giây; token không xuất hiện trong HTTP response hoặc log. SMTP lỗi sẽ retry mỗi phút tới expiry; đọc cảnh báo chung trong log để theo dõi lỗi gửi.
5. Login trả opaque Bearer 7 ngày, không refresh. `GET /api/v1/sessions` liệt kê phiên; `DELETE /api/v1/sessions/{sessionId}` thu hồi một phiên, `DELETE /api/v1/sessions` thu hồi tất cả; `POST /api/v1/auth/logout` thu hồi hiện tại. Reset password thu hồi mọi phiên atomically.

Rate limit `/auth/*`: mỗi operation 30/IP + 5/email/15 phút, cả request thành công, HTTP 429 + `Retry-After`. Không trust X-Forwarded-For mặc định. Sau reverse proxy phải kiểm chứng trusted proxy trước khi thay cấu hình, xem ADR 009.

Tests: `pnpm --filter @freeva/api test`, `pnpm --filter @freeva/api build`; PostgreSQL integration và migration upgrade: [test README](test/README.md#auth--be-p1-001-be-p1-002).

## Google / Apple OAuth — BE-P1-003

Apply migration rồi đặt `GOOGLE_OAUTH_CLIENT_IDS` / `APPLE_OAUTH_CLIENT_IDS` (danh sách client ID phân cách dấu phẩy). Provider để trống bị vô hiệu hóa; email auth vẫn hoạt động. API cần HTTPS outbound đến Google/Apple JWKS cố định. Không cần client secret cho luồng ID token này.

Client gọi `POST /api/v1/auth/oauth/challenges` với provider, truyền `nonce` nhận được vào native provider SDK, sau đó gửi `{provider, challengeToken, idToken}` đến `POST /api/v1/auth/oauth/login`. Nonce trong JWT phải bằng chính xác `nonce` server trả; nếu SDK tự SHA-256 raw nonce thì truyền `challengeToken` cho SDK. Challenge hết hạn sau 5 phút và chỉ dùng một lần. Session trả về dùng list/revoke/logout hiện có.

Không tự liên kết email trùng; user đó tiếp tục dùng phương thức đăng nhập cũ (409 `OAUTH_EMAIL_IN_USE`, chỉ trả sau khi provider đã xác minh email). Tạo tài khoản mới cần `termsAccepted: true` (lưu thời điểm + phiên bản điều khoản), thiếu thì 409 `OAUTH_TERMS_REQUIRED` và không tạo gì. Gửi kèm `device` như đăng nhập mật khẩu; response có `created`. Cờ `apple_sign_in`/`google_sign_in` có trong `GET /app-config/public`, chỉ true khi bật 100% (MOB-P6-006). OAuth-only account chưa có email/password recovery; không gọi register để đặt password. Thu hồi token Apple/Google khi xoá tài khoản: app gửi `authorizationCode` (Apple: mã của sheet; Google: server auth code), server đổi lấy refresh token (mã hoá, cột `OAuthIdentity.refreshTokenEncrypted`) rồi huỷ khi xoá; Apple cần `APPLE_SIGN_IN_TEAM_ID`, `APPLE_SIGN_IN_KEY_ID`, `APPLE_SIGN_IN_PRIVATE_KEY_BASE64`; Google cần `GOOGLE_OAUTH_SERVER_CLIENT_ID` (client Web) và `GOOGLE_OAUTH_CLIENT_SECRET`; thiếu thì đăng nhập vẫn chạy, không giữ và không huỷ token ([cách lấy](../../docs/infrastructure/staging.md#sign-in-with-apple-be-p6-004), BE-P6-004). UI mobile Google làm ở `MOB-P6-008` (token audience là client Web); explicit linking/unlinking, provider consent revocation notification và live provider smoke cần công việc tiếp theo. Xem [ADR 010](../../docs/architecture/adr/010-google-apple-oauth.md).

## Financial accounts — BE-P1-004

CRUD ví tại `/api/v1/financial-accounts`, dùng Bearer session hiện có; tiền JSON là string integer. Có cấu hình thẻ, sắp xếp, lưu trữ/khôi phục và số dư derived; cập nhật yêu cầu version. Không có migration/env mới. Xem [hành vi API](../../docs/architecture/financial-accounts.md), [OpenAPI](../../packages/api-contracts/openapi.yaml) và [kiểm thử](test/README.md#financial-accounts--be-p1-004).

## Export và xóa tài khoản — BE-P1-010

`GET /api/v1/account/export` trả snapshot JSON của owner. `DELETE /api/v1/account` xóa ngay user và dữ liệu tài chính; audit giữ UUID. Không migration/env mới. Xem [hành vi](../../docs/architecture/account-privacy.md) và [kiểm thử](test/README.md#export-và-xóa-tài-khoản--be-p1-010).
