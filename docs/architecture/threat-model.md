# Threat model

Tài liệu sống — `SEC-P0-001`. Catalog kiểm soát: [security.md](security.md). Review trước phát hành: [security-review.md](../process/security-review.md).

Cập nhật khi thêm bề mặt (endpoint, client, bên thứ ba) hoặc trước gate phase. Không nhét payload exploit / PoC tấn công vào repo.

## Quy ước

- Phương pháp: **STRIDE** (Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege).
- Phase 0 và auth Phase 1 = as-built; phần Phase 1 còn lại = planned (task ID, chưa ship).
- Mitigation ghi control đã có **hoặc** task còn mở. Không bịa đối tác, region, hay IAP.
- Local compose không phải production.

## Actor

| Actor | Mô tả |
|---|---|
| End user | Chủ tài khoản trên Flutter. |
| Staff admin | Một người vận hành, một tài khoản email + mật khẩu riêng (`BE-P7-E03`) trên cùng API. Không phải user. |
| Attacker mạng | Không auth; quét API, giả origin, brute-force (P1). |
| Attacker thiết bị | Máy mất / mượn; đọc số dư, session trên client. |
| Staff độc hại / tài khoản staff lộ | Tra cứu PII ngoài nhu cầu hỗ trợ. |
| Developer local | Máy dev, credential compose. |
| CI | GitHub Actions; đọc repo, secret CI khi có. |

Ngoài P0/P1: bank partner (Phase 6). Crash staging: Sentry `INF-P1-001`.

## Trust boundaries

```mermaid
flowchart LR
  subgraph untrusted [Untrusted]
    Mobile[Flutter_device]
    Admin[Next_admin]
    Attacker[Network_attacker]
    CI[GitHub_Actions]
  end
  subgraph apiBoundary [API_trust]
    Nest[NestJS_API]
  end
  subgraph dataBoundary [Data_plane]
    PG[Postgres]
    Redis[Redis]
    Mail[Email_SMTP]
  end
  Mobile -->|"TLS_P1_Bearer"| Nest
  Admin -->|"TLS_staff_bearer"| Nest
  Attacker --> Nest
  CI --> Nest
  Nest --> PG
  Nest --> Redis
  Nest --> Mail
```

- Device / admin / internet → API: TLS (staging/prod). Local HTTP chấp nhận được.
- Cùng API cho mobile và admin; phân tách bằng role, không bằng host riêng.
- API → Postgres / Redis / SMTP: mạng nội bộ hoặc secret URL; không lộ ra client.
- Compose local (`:5434`, Redis không auth, Mailhog) **không** deploy ra internet.
- CI không trỏ prod DB ([environments.md](../infrastructure/environments.md)).

## Asset

Khớp [security.md](security.md) và [data-model.md](data-model.md).

| Asset | Ví dụ | Ghi chú |
|---|---|---|
| Dữ liệu tài chính | GD, số dư derived, ví, FX | Prisma đã có; CRUD Phase 1 |
| PII | `User.email`, tên (P1 hồ sơ) | Không log đầy đủ |
| Session / secret | Bearer, cookie, JWT, DB URL | Opaque session + hashed email token + encrypted outbox (`BE-P1-001`, `BE-P1-002`) |
| Device lock | PIN / biometric | Client, `MOB-P1-001` |
| Bank token | — | Phase 6; chưa có |

## Bề mặt Phase 0 (as-built)

Chỉ những gì đang chạy.

| Surface | Ghi chú |
|---|---|
| `GET /api/health` | Unauth. Trả `status`, `service`, `timestamp`, `database` up/down. |
| Nest `:4000` | Helmet, CORS `CORS_ORIGINS`, ValidationPipe whitelist + `forbidNonWhitelisted`. Prefix `/api`. |
| Compose Postgres `:5434` | User/password dev `freeva`/`freeva`. Chỉ local. |
| Redis `:6379` | Không AUTH trên compose. Chỉ local. |
| Mailhog `:1025` / `:8025` | Fake SMTP + UI. Không dùng prod. |
| Web admin `:3001` | Đăng nhập email + mật khẩu, token phiên chỉ trong cookie httpOnly 8 giờ; không lưu URL/local storage (`BE-P7-E03`). |
| `POST /api/admin/user-lookups` | Bearer phiên staff (`StaffAuthGuard`), trả hồ sơ tối thiểu, không dữ liệu tài chính. |
| Flutter shell | Splash + home. Chưa gọi API. |
| Logger Pino | Redact nested 1–2 cấp (`pino-redact.ts`). Checklist: [pii-log-checklist.md](pii-log-checklist.md) (`SEC-P0-003`). |
| Git / CI / `.env.example` | Secret không commit ([secrets.md](../infrastructure/secrets.md)). Prod secret manager TBD. |
| OpenAPI | Public trong repo; health, staff lookup và auth/session Phase 1. |
| Prisma schema | Bảng User/ví/GD đã migrate local; không có HTTP CRUD. |
| Audit schema/writer | `BE-P0-004`: schema đã kiểm chứng. `WA-P0-002`: writer hẹp `staff.user_lookup`, fail closed nếu ghi audit lỗi. Chưa writer event khác hoặc chống sửa/xóa. [ADR 008](adr/008-audit-event-schema.md). |

## Bề mặt Phase 1 (planned)

Các hàng dưới còn planned; auth/session đã triển khai được ghi riêng bên dưới.

| Surface | Task |
|---|---|
| Google/Apple OAuth (Should) | `BE-P1-003` |
| PIN / biometric lock app | `MOB-P1-001` |
| CRUD ví + số dư ban đầu | `BE-P1-004`, `MOB-P1-003` |
| CRUD GD thu/chi/transfer cân bằng | `BE-P1-005`, `MOB-P1-004`, `QA-P0-002` |
| Danh mục | `BE-P1-006`, `MOB-P1-005` |
| Báo cáo / search | `BE-P1-007`, `BE-P1-008` |
| Sync queue, idempotency `clientId` | `BE-P1-009` `POST /api/v1/sync`; hàng đợi mobile `MOB-P1-008` |
| Export JSON + xóa tài khoản | `BE-P1-010` `GET /api/v1/account/export`, `DELETE /api/v1/account` |
| Ẩn số dư khi nền; cảnh báo thiết bị mới (Should) | `MOB-P1-009` |
| Crash monitoring staging | `INF-P1-001` |
| Security test trước store | `SEC-P1-001` đã rà 2026-10-12 — [security-test-phase1.md](security-test-phase1.md) |
| Ghi audit thực tế cho export / xóa | `BE-P1-010` ghi `user.data_export` và `user.account_delete` fail closed; schema nền `BE-P0-004`; lookup staff `WA-P0-002` |

Auth user: Bearer (`/api/v1` khi gắn Phase 1). Admin dùng phiên opaque 8 giờ từ đăng nhập email + mật khẩu của một tài khoản staff (`BE-P7-E03`); mobile không nhúng API secret.

## STRIDE

| ID | Cat | Surface | Threat | Mitigation |
|---|---|---|---|---|
| T-S01 | S | API P1 | Giả danh user (credential stuffing, session đánh cắp) | Đã có Argon2id, email verification độc lập với login, DB session 7 ngày, revoke tức thời ở request tiếp theo, reset thu hồi toàn bộ. [ADR 009](adr/009-email-auth-sessions.md). |
| T-S02 | S | Mobile | Mở app trên máy người khác | `MOB-P1-001` PIN/biometric. P0: chưa lock. |
| T-S03 | S | Admin | Đoán / đánh cắp mật khẩu hoặc phiên admin | `BE-P7-E03`: mật khẩu argon2id ≥12 ký tự đặt bằng script, không có API tạo tài khoản hay quên mật khẩu. Đăng nhập chặn 5 lần/email, 30 lần/IP mỗi 15 phút; email lạ và sai mật khẩu trả lỗi như nhau, thời gian như nhau. Phiên 8 giờ, DB chỉ giữ SHA-256, đăng xuất xoá phiên; đổi mật khẩu bằng script xoá mọi phiên. Cookie httpOnly, SameSite=Strict, Secure. Chưa có 2FA. |
| T-T01 | T | CRUD GD P1 | Sửa số tiền / transfer lệch / IDOR `userId` | Isolation theo `userId`. Transfer hai leg cân bằng — `BE-P1-005`, `QA-P0-002`. ValidationPipe đã chặn field lạ P0. |
| T-T02 | T | Sync P1 | Trùng hoặc ghi đè GD khi offline | `POST /api/v1/sync`: unique `(userId, clientId)`, conflict version không ghi đè, `review` khi amount khác, gợi ý trùng 10 phút. Hàng đợi mobile `MOB-P1-008` gộp mutation và retry theo `clientId`. [sync.md](sync.md), [mobile-sync.md](mobile-sync.md). |
| T-T03 | T | Compose | Đổi data local nếu port bind máy | Chấp nhận local. Không bind compose ra internet; không trỏ local vào prod DB. |
| T-R01 | R | API / admin | Thao tác PII không truy vết | Auth success register/verify/login/reset/revoke ghi audit trong cùng transaction. Lookup staff ghi `staff.user_lookup` cho success/không tìm thấy và không trả PII nếu audit fail (`WA-P0-002`). Export và xóa tài khoản ghi `user.data_export` / `user.account_delete` trong cùng transaction, fail closed (`BE-P1-010`). Bảng chưa append-only. |
| T-R02 | R | Export / xóa TK | User phủ nhận yêu cầu xóa / xuất | `BE-P1-010` ghi success trên schema `BE-P0-004` trước khi trả snapshot hoặc xóa hàng user. UUID audit còn sau khi user biến mất. |
| T-I01 | I | `GET /api/health` | Lộ DB up/down (recon) | Chấp nhận P0 (ops local). Review ẩn chi tiết trước staging công khai. |
| T-I02 | I | Logger | Email, token, số tiền, số TK trong log | Pino nested paths (`BE-P0-003`, `pino-redact.ts`). Checklist [pii-log-checklist.md](pii-log-checklist.md) (`SEC-P0-003`). Không nội suy PII vào message. |
| T-I03 | I | Analytics | PII trong event | Catalog cấm email/số dư/số TK — `MOB-P0-004`. |
| T-I04 | I | Mobile | Số dư lộ khi app nền / screenshot | `MOB-P1-009`: cover/khóa khi nền và `FLAG_SECURE` Android giữ nguyên; nút mắt che số đang đọc. iOS vẫn không chặn screenshot lúc app đang mở nếu số đang hiện. |
| T-I05 | I | Export | File xuất chứa PII trên thiết bị mất | API trả JSON chỉ cho session của owner và `no-store` (`BE-P1-010`). File nằm trên thiết bị vẫn phụ thuộc app lock. Privacy: [privacy-compliance.md](privacy-compliance.md). |
| T-D01 | D | `GET /api/health` | Flood health / mở connection DB | P0: chấp nhận local. P1 staging: rate limit / tách liveness không đụng DB nếu cần. |
| T-D02 | D | Login P1 | Brute-force / OTP spam | Đã có atomic PostgreSQL rate limit 30/IP + 5/email/operation/15 phút, trước hash/validation; Retry-After, storage lỗi fail closed. |
| T-E01 | E | Admin | Staff thấy dữ liệu user hoặc dashboard KD | Endpoint staff chỉ exact lookup, response hồ sơ tối thiểu, không số dư/GD/list tổng; **không** dashboard kinh doanh P0. Chỉ một tài khoản admin, không phân vai trò (chủ dự án chốt 2026-12-04). |
| T-E02 | E | API P1 | User A đọc/ghi resource user B | Mọi query user-owned lọc `userId`. OpenAPI + guard Phase 1. |

## Ngoài phạm vi P0/P1

- Kết nối ngân hàng / bank token (Phase 6; cần DPA + threat model RBAC).
- AI / OCR (Phase 8). Cờ và cấu hình sửa từ web admin (Phase 5): quyền staff, audit trước/sau.
- CRDT; sync MVP = queue + last-write-wins ([sync.md](sync.md)).
- Pentest nội bộ bằng payload trong git ([security-review.md](../process/security-review.md)).
- Web consumer (không phải admin).

## Rủi ro dư

| Mục | Xử lý |
|---|---|
| `GET /api/health` unauth + `database` | Chấp nhận P0. Cắt hoặc tách endpoint trước staging public. |
| Redis compose không AUTH | Chỉ local. Prod: AUTH + không expose port. |
| Staging Render/Vercel | Stack chốt; provision `INF-P0-004`. Staging Singapore (Render); prod không ràng buộc region (2026-12-04). |
| Region dữ liệu | DECISIONS-OPEN #5: bỏ ràng buộc Việt Nam (2026-12-04). Dữ liệu có thể nằm ngoài Việt Nam: giữ TLS và backup mã hoá. |
| Crash SaaS (Sentry staging) | SDK `INF-P1-001` / ADR 011. Tắt khi không có DSN. Event live chờ DSN dashboard. |
| `security@` TBD | DECISIONS-OPEN #10. |
| Sync trùng GD | Server queue `BE-P1-009` và hàng đợi offline mobile `MOB-P1-008`. RISKS R2. |
| PDPD / store reject | RISKS R3 — API export/xóa `BE-P1-010` đã có; UI app vẫn còn trước store. Draft ToS/privacy `PRD-P0-002`. |
| Audit chưa bảo vệ sửa/xóa | Writer `staff.user_lookup`, auth success, `user.data_export` và `user.account_delete` đã có. Bảng vẫn chưa append-only; quyền DB/integrity control chưa có. |
| Web admin một tài khoản, chưa 2FA | `BE-P7-E03`: một người, email + mật khẩu, phiên có hạn và thu hồi được, chặn đoán. Lộ mật khẩu thì chạy lại script đổi mật khẩu (xoá mọi phiên). Thêm người hoặc 2FA là task sau. |
| UUID audit có thể liên kết người dùng | Không FK/cascade. `BE-P1-010` giữ UUID sau khi xóa tài khoản để không phủ nhận yêu cầu; không thêm job retention. Xem ADR 008. |

## Cách cập nhật

1. Thêm hàng surface (P0 as-built hoặc P1+ planned).
2. Thêm hoặc sửa ID STRIDE; gắn mitigation / task.
3. Nếu control catalog đổi: sửa [security.md](security.md). Field log mới: [pii-log-checklist.md](pii-log-checklist.md) + `pino-redact.ts`.
4. PR `SEC-*` / auth / export / xóa TK ghi rõ đã rà threat model ([pr-review.md](../process/pr-review.md)).

## Auth Phase 1 — as-built (BE-P1-001, BE-P1-002)

- `/api/v1/auth/*`: register/login, request/consume email verification và password reset, logout. Input JSON, token không nằm trong URL; register/request email giữ generic accepted response; `email-step` là ngoại lệ cố ý tiết lộ account existence cho UX email-first.
- `/api/v1/sessions`: Bearer guard, list/revoke own sessions; user ID lấy từ DB session, không nhận qua body. Staff token không được chấp nhận.
- Password Argon2id, email/session token ngẫu nhiên 256 bit, DB chỉ hash. Email outbox mã hóa AES-GCM bằng env key, SMTP TLS ngoài local/test. Outbox claim có lease, retry hữu hạn theo expiry; không log lỗi chứa recipient/token.
- Reset/verify/session creation dùng transaction + User row lock. Token purpose/expiry/single-use kiểm tra trong transaction; login recheck hash chống race với reset. Audit lỗi thì rollback mutation.
- Cleanup xóa dữ liệu auth hết hạn. HTTP serializer bỏ query/body/headers để tránh PII do client gửi sai; redact thêm tokenHash/encryptedToken.
- Residual: `email-step` cho phép enumeration account dù có rate limit; email timing/traffic enumeration, distributed abuse cần edge controls; failed login chưa audit riêng. SMTP at-least-once có thể gửi trùng; free staging ngủ gây chậm. Sau proxy, IP bucket có thể chia sẻ; chưa tự trust forwarded headers. Legacy account không có credential cần quy trình riêng; auth audit chưa append-only. Review `SEC-P1-001` ghi các mục này còn lại trong [security-test-phase1.md](security-test-phase1.md).
- Cập nhật `MOB-P1-001` 2026-09-23: Resend là provider email staging qua SMTP TLS. Provider nhận recipient và nội dung token để chuyển thư; không gửi dữ liệu tài chính. Sender `onboarding@resend.dev` chỉ thử với email tài khoản Resend. Cần review retention/region/vendor trước production; test SMTP local chưa chứng minh delivery Resend. [Runbook](../infrastructure/email.md).
- Dependency audit 2026-09-21: `pnpm audit --prod --audit-level high` báo 4 high ở dependency hiện hữu deepmerge-ts (Prisma tooling) và multer (Nest platform), cộng 2 moderate/1 low. Hai task auth không nâng major Prisma hoặc thay dependency nền. Kết quả và phần đã vá: `SEC-P1-001`. Không có advisory cho argon2/nodemailer trong kết quả này.

## Bổ sung mobile auth — MOB-P1-001

Client đã có email auth, secure storage, PIN/biometric và quản lý phiên.
[Thiết kế mobile auth](mobile-auth.md) ghi rõ lifecycle, KDF, bộ đếm bền vững,
kiểm tra revoke trước unlock, HTTPS và residual cho thiết bị bị can thiệp.
Không coi app lock là authorization server. Native enrollment/lockout/recents cần
smoke test thiết bị trước store; biometric hiện chưa ràng buộc hardware key.

## BE-P1-003 — Google / Apple ID-token exchange

Bề mặt mới: `POST /api/v1/auth/oauth/challenges`, `POST /api/v1/auth/oauth/login`, outbound JWKS và bảng OAuthIdentity/OAuthChallenge. [ADR 010](adr/010-google-apple-oauth.md).

- Spoofing/token substitution: RS256 + JWKS cố định, issuer/audience/azp/expiry/iat/nonce; provider thiếu config fail closed.
- Replay/login mix-up: challenge server gắn provider, expiry 5 phút; consume atomically cùng session. Client phải gắn challenge vào đúng attempt, dùng state/PKCE theo provider SDK.
- Account takeover qua email: không tự link/merge; subject là khóa ổn định, email verified chỉ dùng lúc tạo user mới. Email trùng bị từ chối.
- DoS/JWKS outage: IP rate limit dùng DB, giới hạn JWT 16 KiB, JWKS timeout/cache/cooldown; 503 khi unavailable. Edge abuse và proxy topology vẫn cần review trước production.
- Disclosure: không log JWT/challenge/nonce/subject, không lưu provider name/avatar; provider token chỉ lưu refresh token Apple và Google, mã hoá AES-GCM bằng `AUTH_SECRET_KEY`, để huỷ khi xoá tài khoản (`BE-P6-004`); audit chỉ UUID/action. Google/Apple là bên xác thực thứ ba.
- Residual: chưa live provider smoke; mobile có Apple từ `MOB-P6-006`, Google từ `MOB-P6-008` (Google huỷ quyền khi xoá tài khoản cần client secret của client Web trên server; thiếu thì đăng nhập vẫn chạy nhưng không huỷ). Mã 409 `OAUTH_EMAIL_IN_USE` chỉ trả khi provider đã xác minh email của người gọi, nên không dùng để dò email. Xoá tài khoản huỷ token Apple sau khi commit (`BE-P6-004`); huỷ lỗi chỉ ghi log (không token), không thử lại; tài khoản Apple chưa đăng nhập lại từ khi có khoá `.p8` thì không có token để huỷ. Khoá `.p8` chỉ ở biến môi trường host; provider consent revoke không tự thu hồi Freeva session, chưa linking/recovery OAuth-only. Session hết hạn 7 ngày và có API revoke.

Dependency audit 2026-09-24 được `SEC-P1-001` rà lại ngày 2026-10-12. Không advisory JOSE. Chi tiết vá và residual: [security-test-phase1.md](security-test-phase1.md).

## BE-P1-010 — Export JSON và xóa tài khoản

Bề mặt: `GET /api/v1/account/export`, `DELETE /api/v1/account`. [Thiết kế](account-privacy.md). Đã rà T-R01, T-R02, T-I05.

- Authorization: Bearer session, owner từ session, không body `userId`. Không đòi mật khẩu vì OAuth có thể không có hash.
- Export: snapshot của đúng owner, `no-store`, không log email/ghi chú/số tiền. Audit `user.data_export` cùng transaction; lỗi audit không trả dữ liệu.
- Xóa: xóa dữ liệu sở hữu rồi user trong một transaction; cascade session/token/mail/OAuth. Audit `user.account_delete` trước khi xóa hàng user; lỗi audit thì rollback. UUID audit được giữ. Không grace period trên ứng dụng.
- Residual: file JSON trên thiết bị vẫn phụ thuộc app lock; bảng audit chưa append-only; CSV và UI mobile chưa có; bản nháp retention 30 ngày chưa chốt.

## SEC-P1-001 — Security test trước store

Review 2026-10-12: [security-test-phase1.md](security-test-phase1.md). Helmet, CORS allowlist và ValidationPipe đi qua `configureHttp`. Payload auth không hợp lệ vẫn bị rate limit theo IP. Bearer user và staff token không đổi vai.

`pnpm audit --prod` sau vá còn 1 high: `deepmerge-ts@7.1.5` trong `@prisma/config`. Bản vá là major 8; không nâng Prisma. Flutter outdated không có advisory; không nâng major mobile.

Residual giữ nguyên: enumeration `email-step`, edge/WAF, biometric không gắn hardware key, smoke thiết bị thật, audit chưa append-only, cert pinning.
