# Staging

Môi trường trước phát hành: **API trên Render**, **Postgres trên Neon**, **web-admin trên Vercel**.

| Thành phần | Host | Ghi chú |
|---|---|---|
| Nest API (`@freeva/api`) | [Render](https://render.com) Web Service | Blueprint [render.yaml](../../render.yaml) (chỉ service API, không tạo DB) |
| Postgres | [Neon](https://neon.tech) (từ 2026-12) | Chỉ data thử / seed. Chuỗi kết nối là `DATABASE_URL` đặt tay trên dashboard Render |
| Web admin (`@freeva/web-admin`) | [Vercel](https://vercel.com) | Root Directory `apps/web-admin` + [vercel.json](../../apps/web-admin/vercel.json) |
| Web công khai (`@freeva/web`) | Vercel | Root Directory `apps/web` + [vercel.json](../../apps/web/vercel.json); domain `freeva.io.vn`. Không có bản web staging riêng (đã dừng 2026-12-11) |
| Mobile | Không deploy store staging trong task này | Trỏ `API_BASE` thủ công khi cần |

**Không** dùng staging làm production. **Vendor hosting production** (không ràng buộc region) chốt khi chuẩn bị release Store — [DECISIONS-OPEN](../project-state/DECISIONS-OPEN.md) #4 / #5.

Render hiện không có region Việt Nam; Blueprint dùng `singapore` (gần VN). Từ 2026-12-04 production không còn bắt buộc đặt ở Việt Nam (DECISIONS-OPEN #5).

Redis: chưa runtime-dependent ở P0 — không provision trên staging.

## Điều kiện hoàn thành (`INF-P0-004`)

Verified 2026-09-21 — task **done**.

- [x] Blueprint Render tạo được service (lúc đó kèm DB Render, nay đã chuyển sang Neon); `GET /api/health` → 200, `database` = up.
- [x] Vercel deploy admin; trang health hiển thị status từ API staging.
- [x] `CORS_ORIGINS` = URL Vercel; `NEXT_PUBLIC_API_BASE_URL` = URL Render (HTTPS, không slash cuối).
- [ ] Tài khoản web admin (`BE-P7-E03`): sau khi deploy chạy migration, từ máy local chạy `DATABASE_URL='<chuỗi kết nối Neon>' pnpm --filter @freeva/api staff:account -- --email <email>` (gói free không có Shell). Biến chỉ đặt cho lệnh đó, không ghi vào `.env`. Xoá `STAFF_AUTH_TOKEN` / `STAFF_ACTOR_ID` cũ khỏi dashboard.
- [x] URL staging ghi vào [STATUS](../project-state/STATUS.md).

| Thành phần | URL staging |
|---|---|
| API | https://freeva-api-staging.onrender.com |
| Web admin | https://freeva-personal-finance-management.vercel.app |

**Database của `freeva-api`:** Postgres chạy trên Neon, không dùng Render PostgreSQL. DB free của Render bị xoá sau khoảng 30 ngày và không có backup nên không còn dùng cho app thử. Blueprint không tạo DB; `DATABASE_URL` là chuỗi kết nối Neon, đặt tay trên dashboard. Migrate vẫn chạy trong `startCommand`.

**API cho app thử (TestFlight):** từ 2026-12-13 app iOS gọi service Render **`freeva-api`** (`https://freeva-api.onrender.com`), không phải `freeva-api-staging` (đang bị Render tạm ngưng). Service `freeva-api` không nằm trong [render.yaml](../../render.yaml); biến môi trường đặt trên dashboard của chính service đó. Các biến đăng nhập Apple bên dưới đặt trên `freeva-api`. Cách build bản TestFlight: [apps/mobile/README.md](../../apps/mobile/README.md#testflight).

## Provision Render (API)

1. Tài khoản Render → **New** → **Blueprint** → chọn repo, file `render.yaml`.
2. Tạo service theo Blueprint.
3. Dashboard API → Environment:
   - `DATABASE_URL` = chuỗi kết nối Neon.
   - `CORS_ORIGINS` = `https://<vercel-admin-host>` (bước Vercel có host).
4. Deploy; mở `https://<api-host>/api/health`.
5. Migrate chạy trong `startCommand` (`prisma migrate deploy`). Lỗi migrate → xem log Render, không chạy migrate prod từ máy local vào staging trừ khi cố ý.

Free plan có thể sleep — health lần đầu chậm là bình thường.

## Provision Vercel (admin)

1. Import repo trên Vercel.
2. **Root Directory:** `apps/web-admin` (bật include files ngoài root nếu UI hỏi — cần `@freeva/design-tokens`).
3. Framework: Next.js; dùng `installCommand` / `buildCommand` trong `vercel.json`.
4. Env:
   - `NEXT_PUBLIC_API_BASE_URL` = `https://<render-api-host>` (không `/api` đuôi; app gọi `/api/health`).
5. Deploy Preview hoặc Production project riêng tên `freeva-admin-staging`.
6. Copy URL → cập nhật `CORS_ORIGINS` trên Render → redeploy API nếu cần.

Staff token cho form lookup: nhập tay trên UI khi gọi API; không nhúng vào build Vercel.

## Biến môi trường (checklist)

| Biến | Ở đâu | Ghi chú |
|---|---|---|
| `DATABASE_URL` | Render | Chuỗi kết nối Neon, đặt tay (Blueprint không gắn DB) |
| `PORT` | Render | Platform set; app đọc `process.env.PORT` |
| `CORS_ORIGINS` | Render | Origin Vercel của admin và của web `apps/web`, cách nhau dấu phẩy (web gọi API cho xoá tài khoản và trang link email) |
| `NODE_ENV` | Render | `staging` |
| `TRUST_PROXY_HOPS` | Render | `SEC-P6-002`. Số proxy trước API (Blueprint đặt `1`). Rate limit auth theo IP client thay vì IP proxy. Đặt lớn hơn số hop thật thì client giả được IP; kiểm tra lại khi đổi hạ tầng |
| `NEXT_PUBLIC_API_BASE_URL` | Vercel (admin và web) | Public URL API |
| `NEXT_PUBLIC_SITE_URL` | Vercel (web) | `https://freeva.io.vn` |
| `ANDROID_CERT_SHA256` | Vercel (web) | Fingerprint SHA-256 chứng chỉ ký Android (Play App Signing, thêm key upload khi test), cách nhau dấu phẩy. Trống thì `assetlinks.json` rỗng, link không mở thẳng app Android |
| `SENTRY_DSN` | Render và Vercel (server) | `INF-P1-001`. Đã đặt trên Render (`freeva-api`). Không commit. Trống = không gửi crash |
| `NEXT_PUBLIC_SENTRY_DSN` | Vercel | Chỉ crash trình duyệt admin. Write key, vẫn không commit |
| `APPLE_OAUTH_CLIENT_IDS` | Render (`freeva-api`) | `com.vanhuy.freeva`. Trống = tắt đăng nhập Apple (`MOB-P6-006`) |
| `GOOGLE_OAUTH_SERVER_CLIENT_ID`, `GOOGLE_OAUTH_CLIENT_SECRET` | Render (`freeva-api`) | `MOB-P6-008`. Client Web của Google Cloud (Credentials → client Web → Client secret); để huỷ quyền Google khi xoá tài khoản. Không commit. |
| `APPLE_SIGN_IN_TEAM_ID`, `APPLE_SIGN_IN_KEY_ID`, `APPLE_SIGN_IN_PRIVATE_KEY_BASE64` | Render (`freeva-api`) | `BE-P6-004`. Khoá `.p8` để huỷ token Apple khi xoá tài khoản; cách tạo ở [Sign in with Apple](#sign-in-with-apple-be-p6-004). Không commit. Trống = vẫn đăng nhập được, không lưu và không huỷ token |

Template local: [backend/api/.env.example](../../backend/api/.env.example), [apps/web-admin/.env.example](../../apps/web-admin/.env.example).

## Bảo mật staging

- Không seed PII user thật; chỉ tài khoản thử.
- Health public chấp nhận P0; trước khi public rộng xem [threat-model.md](../architecture/threat-model.md).
- Không commit secret; rotate khi nghi lộ — [secrets.md](secrets.md).

## CD

Chưa bắt buộc GitHub Actions deploy. Render/Vercel gắn git `main` là đủ. CI vẫn là [ci-cd.md](ci-cd.md).

Vercel còn hai project: **web-admin** và **web** (trang chính). Mỗi project có `ignoreCommand` trong `vercel.json`: chỉ build khi commit đổi thư mục app đó, `packages/` hoặc file lockfile/workspace ở gốc; còn lại Vercel bỏ qua (“Canceled by Ignored Build Step”). Lệnh này thay cho Ignored Build Step đặt trên dashboard.

## Phase 1 auth configuration

`BE-P1-001` / `BE-P1-002` / `MOB-P1-001`: trước deploy đặt `AUTH_SECRET_KEY` (64 hex, giữ ổn định), `MAIL_PROVIDER=resend`, `MAIL_FROM="Freeva <onboarding@resend.dev>"`, `SMTP_PORT=2465` và secret `RESEND_API_KEY`. Blueprint có preset nhưng service hiện hữu vẫn cần kiểm tra Environment sau sync. Domain `freeva.io.vn` đã xác minh trên Resend và `MAIL_FROM` dùng địa chỉ thuộc domain đó, và mail đã gửi thành công; xem [cấu hình và checklist E2E](email.md).

SMTP staging bắt buộc TLS; migrate trước start. Free instance ngủ làm outbox gửi chậm; job giữ đến expiry và retry khi app chạy. Rate limit lấy socket IP mặc định, có thể gom nhiều user sau proxy; kiểm chứng trusted proxy topology trước thay cấu hình. Xem [ADR 009](../architecture/adr/009-email-auth-sessions.md).

## Sign in with Apple (`BE-P6-004`)

Apple yêu cầu app có xoá tài khoản thì phải huỷ token Sign in with Apple của người đó. Server cần khoá `.p8` để làm việc này.

1. developer.apple.com → Certificates, Identifiers & Profiles → **Keys** → **+**.
2. Đặt tên (ví dụ `Freeva Sign in with Apple`), tick **Sign in with Apple** → **Configure** → Primary App ID `com.vanhuy.freeva` → Save → Continue → Register.
3. **Download** file `AuthKey_<KEYID>.p8`. Apple chỉ cho tải một lần: cất bản sao ở nơi an toàn (trình quản lý mật khẩu). Không để trong repo.
4. Ghi lại **Key ID** (10 ký tự, trên trang khoá) và **Team ID** (trang Membership của team chứa app Freeva, `2JR7MV87X6`).
5. Trên máy: `base64 -i AuthKey_<KEYID>.p8 | tr -d '\n' | pbcopy` (chép vào clipboard, không in ra màn hình).
6. Render → service **`freeva-api`** → Environment: `APPLE_SIGN_IN_TEAM_ID`, `APPLE_SIGN_IN_KEY_ID`, `APPLE_SIGN_IN_PRIVATE_KEY_BASE64` (dán từ bước 5). Save → service deploy lại.

Sau đó mỗi lần đăng nhập Apple, server đổi mã một lần của Apple lấy refresh token, mã hoá bằng `AUTH_SECRET_KEY` rồi lưu; xoá tài khoản (từ app hay link email) thì gửi Apple huỷ token. Tài khoản Apple đăng nhập trước khi có khoá chỉ có token từ lần đăng nhập kế tiếp. Đổi `AUTH_SECRET_KEY` làm token đã lưu không đọc được (lần đăng nhập sau sẽ lưu lại). Lộ khoá: revoke khoá trên trang Keys, tạo khoá mới, thay ba biến.

## Crash monitoring (`INF-P1-001`)

Sentry tắt khi thiếu DSN. Đặt `SENTRY_DSN` trên Render và trên Vercel (biến server, không `NEXT_PUBLIC_`) sau khi tạo project staging. Crash trình duyệt admin cần thêm `NEXT_PUBLIC_SENTRY_DSN`. Mobile không ghi DSN vào `config/staging.json`; truyền `--dart-define=SENTRY_DSN=...` lúc build.

Smoke chỉ chạy khi cố ý. Không có DSN thì lệnh in `sentry smoke skipped` và thoát 0.

```sh
SENTRY_DSN='<dsn>' SENTRY_SMOKE=1 pnpm --filter @freeva/api sentry:smoke
SENTRY_DSN='<dsn>' SENTRY_SMOKE=1 pnpm --filter @freeva/web-admin sentry:smoke
```

Mobile, từ `apps/mobile`, một lần khởi động rồi bỏ cờ:

```sh
fvm flutter run --dart-define-from-file=config/staging.json \
  --dart-define=SENTRY_DSN='<dsn>' \
  --dart-define=SENTRY_SMOKE=true
```

Event cố định là `freeva.sentry.smoke`, không kèm user hay request. Không upload source map. Chi tiết: [ADR 011](../architecture/adr/011-sentry-crash-monitoring.md).
