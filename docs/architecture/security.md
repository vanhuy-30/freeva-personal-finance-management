# Security

Kiểm soát và nguyên tắc. Mô hình đe dọa sống: [threat-model.md](threat-model.md) (STRIDE, bề mặt Phase 0/1). Cập nhật threat model mỗi epic lớn hoặc khi thêm endpoint / client / bên thứ ba — xem [security-review.md](../process/security-review.md).

## Assets

Dữ liệu giao dịch, số dư, PII, session token, (sau này) bank token.

## Kiểm soát Phase 0/1

- TLS everywhere.
- Password hashing Argon2id; verify/reset token single-use; [ADR 009](adr/009-email-auth-sessions.md).
- Rate limit PostgreSQL theo IP/email, 429 + Retry-After; không trust forwarded IP mặc định.
- Opaque Bearer session 7 ngày, revoke DB; reset password thu hồi toàn bộ phiên.
- Helmet, CORS allowlist.
- Log redaction: email, token, amount, account numbers — checklist [pii-log-checklist.md](pii-log-checklist.md).
- App lock (PIN/biometrics) — client.
- Secrets chỉ env / secret manager, không git.

## Admin

Staff ≠ user. Mọi tra cứu PII audit. Least privilege.

Tài khoản (`BE-P7-E03`, thay token chung `STAFF_AUTH_TOKEN`/`STAFF_ACTOR_ID` của `WA-P0-002`): web admin có đúng một tài khoản email + mật khẩu, một người dùng. Bảng `StaffAccount` riêng, không phải `User`; mật khẩu chỉ lưu hash argon2id (cùng tham số với mật khẩu app). Tạo hoặc đổi email/mật khẩu chỉ bằng `pnpm --filter @freeva/api staff:account` chạy với quyền DB: script hỏi mật khẩu không hiện chữ (12–128 ký tự, có chữ và số), không nhận mật khẩu qua tham số dòng lệnh, đổi mật khẩu thì xoá mọi phiên, ghi `staff.account_create`/`staff.account_reset` (actor `system`). Không có API tạo tài khoản hay quên mật khẩu.

Đăng nhập: `POST /api/admin/sessions` `{email, password}`. Sai email hoặc sai mật khẩu đều trả 401 `STAFF_AUTH_INVALID` như nhau; email lạ vẫn chạy argon2 với hash giả nên thời gian không lộ email nào tồn tại. Chặn đoán: 5 lần mỗi email và 30 lần mỗi IP trong 15 phút (`AuthRateLimitGuard`, bộ đếm riêng với đăng nhập app), quá thì 429 kể cả đúng mật khẩu. Mỗi lần thử ghi `staff.sign_in` (thành công: actor là id tài khoản, trong cùng giao dịch với phiên; thất bại: actor `system`), không ghi email hay mật khẩu đã nhập.

Phiên: token ngẫu nhiên 32 byte, DB chỉ giữ SHA-256 (`StaffSession`), hết hạn sau 8 giờ, không gia hạn khi dùng. `StaffAuthGuard` ở mọi `/api/admin/*` kiểm phiên còn hạn, gắn id tài khoản làm người làm trong nhật ký. `DELETE /api/admin/sessions/current` xoá phiên và ghi `staff.sign_out`; token cũ hết dùng được ngay. Token phiên user không qua được guard admin và ngược lại.

Phiên web admin (`WA-P2-105`, cập nhật `BE-P7-E03`): `/login` nhập email + mật khẩu; server action gọi `POST /api/admin/sessions`, nhận token rồi lưu vào cookie `freeva_admin_staff`: `httpOnly`, `SameSite=Strict`, `path=/`, `Secure` ở production, `max-age` 8 giờ như phiên API (`apps/web-admin/src/lib/staff_session.ts`). Mật khẩu chỉ đi qua server action một lần, không lưu. JS trên trang không đọc được cookie; token không vào URL, log, Sentry (scrubber bỏ cookie/header của request) hay props gửi xuống client. Mọi server action và trang server đọc token từ cookie (`lib/staff_api.ts`, không có `"use server"` để không thành endpoint). `src/proxy.ts` chuyển trang về `/login` khi chưa có cookie; layout hỏi `GET /api/admin/sessions/current`, phiên đã hết thì về `/login`; action gặp 401 thì xoá cookie. Đăng xuất gọi API xoá phiên rồi xoá cookie. Đây chỉ là cổng trang, API vẫn kiểm phiên ở mọi lệnh gọi.

Thao tác admin (`WA-P7-E01`):
- Nhật ký `AuditEvent` chỉ ghi thêm: trigger `audit_event_append_only` chặn UPDATE, DELETE, TRUNCATE (SQLSTATE 42501). Lối tắt duy nhất là `set_config('freeva.audit_purge','on', true)` trong cùng giao dịch, chỉ test dùng (`test/support/audit-purge.ts`); code ứng dụng không bao giờ bật.
- Đọc nhật ký: `GET /api/admin/audit-events` (lọc người làm, sự kiện, 1/7/30/90 ngày, tìm theo UUID hoặc khoá sự kiện), `no-store`. Dòng chỉ có id và khoá sự kiện, không có nội dung người dùng. CSV xuất từ web admin chặn công thức (ô bắt đầu `= + - @`).
- Tra cứu ghi `staff.user_lookup` với cách tìm (`user_email`/`user_id`), không ghi giá trị đã tìm. `GET /api/admin/user-lookups` trả 10 lần tra cứu gần nhất, không có email/UUID đã tìm.
- `DELETE /api/admin/users/{id}/sessions`: xoá mọi phiên, audit `staff.user_sign_out_all`.
- `PUT|DELETE /api/admin/users/{id}/lock`: khoá đặt `User.lockedAt` (giữ thời điểm khoá đầu), xoá mọi phiên, audit `staff.user_lock`/`staff.user_unlock`, cùng khoá dòng user với đăng nhập. Tài khoản khoá: đúng mật khẩu nhận 403 `ACCOUNT_LOCKED`, sai mật khẩu vẫn 401 (không lộ trạng thái khoá khi chưa chứng minh mật khẩu); OAuth cũng 403; tạo phiên bị từ chối nếu khoá xảy ra giữa chừng. Dữ liệu giữ nguyên, mở khoá là dùng lại được.
- Góp ý: `GET /api/admin/feedback` trả nội dung góp ý, không email, không mã người dùng. `GET /api/admin/feedback/{id}` chỉ trả email người gửi khi họ chọn "Muốn được trả lời", và ghi `staff.feedback_view` trong cùng giao dịch; web admin hiện email đã che, nút "Trả lời qua email" mở mail với địa chỉ thật. Đánh dấu đã xử lý / mở lại ghi `staff.feedback_handle` / `staff.feedback_reopen`. CSV góp ý không có email.
- Tổng quan: `GET /api/admin/overview` chỉ trả số đếm (người dùng, mới 7 ngày, hoạt động 30 ngày, giao dịch hôm nay/hôm qua, người dùng mới mỗi ngày) và 3 thay đổi cấu hình gần nhất. Không số tiền, ghi chú, email hay id.
- Nội dung: `GET /api/v1/faq?placement=app|web_support|web_home&locale=vi|en` công khai, không cần phiên, chỉ trả câu đã xuất bản (`public, max-age=60`). Sửa qua `/api/admin/faq` (thêm, sửa, xuất bản, xếp thứ tự, xoá), mỗi thay đổi ghi `staff.faq_*` trong cùng giao dịch. Văn bản pháp lý không sửa qua admin: sửa trong `docs/legal` qua review, admin chỉ xem phiên bản và ngày hiệu lực.

Báo cáo lỗ hổng: `security@` TBD trong DECISIONS-OPEN.
