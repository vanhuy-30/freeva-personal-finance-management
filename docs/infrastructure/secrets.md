# Secrets

- Không commit `.env`. Dùng `.env.example` làm template.
- Local: file `.env` gitignored.
- CI: GitHub Actions secrets khi cần (chưa bắt buộc Phase 0).
- Staging: secret trên dashboard **Render** / **Vercel** — [staging.md](staging.md). Không commit token staff, `DATABASE_URL` (kể cả chuỗi kết nối Neon) hay `SENTRY_DSN`.
- Prod: secret manager / hoster (TBD tới Store). Rotate DB password, JWT, store keys.
- Mobile: không nhúng API secret; chỉ public URL + cert pinning sau này (`SEC-P1`).
- Web admin (`BE-P7-E03`): không còn secret trong env. Một tài khoản email + mật khẩu trong DB (chỉ hash argon2id), đặt bằng `pnpm --filter @freeva/api staff:account`. Mật khẩu không ghi vào repo, chat hay env; nghi lộ thì chạy lại script để đổi (mọi phiên cũ bị đăng xuất).
- Push FCM (`BE-P2-015`): `FCM_SERVICE_ACCOUNT_JSON` hoặc `FCM_SERVICE_ACCOUNT_BASE64` chỉ trên dashboard host / secret CI, không commit; để trống thì push tắt. Mobile dùng `google-services.json` / `GoogleService-Info.plist` (gitignore), không nhúng khóa service account.
