# Hồ sơ tài chính — MOB-P1-002

Từ home chọn **Hồ sơ tài chính**. Hồ sơ thuộc tài khoản đang đăng nhập, lưu ở
`User` qua API; không dùng cài đặt toàn thiết bị hoặc dữ liệu giả.

## Phạm vi và hành vi

- Ngôn ngữ `vi`/`en`; `vi` mặc định. Locale toàn app đổi sau khi API xác nhận lưu.
- Tiền tệ mặc định chọn từ catalog `Currency` trên backend; không quy đổi hoặc
  sửa tiền tệ/số tiền của ví và giao dịch đã có. Database mới hiện chỉ seed `VND`
  khi đăng ký; tiền tệ khác chỉ xuất hiện khi đã được cấu hình trong catalog.
- Múi giờ IANA, mặc định `Asia/Ho_Chi_Minh`; danh sách có tìm kiếm, hỗ trợ `UTC`
  và giữ alias hợp lệ của hồ sơ hiện tại. Backend kiểm tra IANA bằng ICU của Node.
- Ngày bắt đầu tháng tài chính là số nguyên 1–28, mặc định 1. Chưa tính báo cáo
  hay biến đổi `occurredOn`; các use case giao dịch/báo cáo sẽ sử dụng hồ sơ này.
- Có loading, lỗi mạng, thử lại, lưu/hủy bản nháp và xác nhận thành công bằng vi/en.
  Lỗi lưu giữ bản nháp, không đổi locale thành công giả.
- Không thêm họ tên/avatar/quốc gia/định dạng ngày tùy chỉnh trong task bốn trường này.

## Contract và quyền riêng tư

**`emailVerifiedAt` (`BE-P2-017`):** ISO 8601 hoặc `null`, chỉ đọc (`PUT /profile` từ chối). Đổi duy nhất qua link trong email (`POST /auth/verify-email`). App đọc thành `Profile.emailVerified` (null khi server cũ không gửi). `POST /auth/email-verifications` luôn trả 202 nên không dùng để biết đã xác nhận hay chưa. Hồ sơ gửi lại bằng email lưu trên máy, tự đọc lại hồ sơ khi mở trang và khi quay lại app (`EmailVerificationController`).

**`declaredIncome` (`BE-P6-002`, thay `monthlyIncomeMinor`):** khoảng thu nhập user tự khai (không phải thu nhập thực tính từ giao dịch), tuỳ chọn. GET trả `{ minMinor, maxMinor, midpointMinor, currencyCode } | null` (chuỗi minor unit của `currencyCode`, tiền tệ lúc khai — `BE-P6-003`; `maxMinor` null là khoảng trên cùng; điểm giữa = (min + max) / 2, khoảng mở = min × 5/4), không quy đổi khi đổi tiền tệ. Lưu lúc onboarding qua `PATCH /api/v1/profile/onboarding` (`currencyCode` tuỳ chọn: đặt tiền tệ mặc định, phải có trong `/profile/options`, tăng `version`; `declaredIncome: { minMinor, maxMinor }` lưu theo `currencyCode` gửi kèm, không có thì theo tiền mặc định đang lưu; cùng `goals`: `track`, `budget`, `save`, `debt`, `assets`, `habits`, tối đa `onboarding.maxGoals`) hoặc sửa/xóa qua `PUT /api/v1/profile/declared-income` (lưu theo tiền mặc định hiện tại; `{ declaredIncome: null }` xóa). Số cũ đã nhập chuyển thành khoảng [x, x]. PUT `/profile` không nhận. Không ghi log, có trong export, xóa cùng tài khoản.

**`displayName` (`DS-P2-003`):** tên tuỳ chọn (≤ 60 ký tự) chỉ dùng cho lời chào ở
Tổng quan. GET luôn trả (null khi chưa đặt); PUT bỏ trường này thì giữ nguyên, chuỗi
trống hoặc null thì xoá. App hiện chỉ đọc; màn sửa tên thuộc nhóm G. Không ghi log.

`GET /api/v1/profile`, `PUT /api/v1/profile`, `GET /api/v1/profile/options`
đều dùng `UserBearer`/`AuthGuard`, lấy user ID từ session, `Cache-Control: no-store`.
PUT nhận đủ bốn trường và `version`; DTO từ chối field lạ, sai kiểu và giá trị
ngoài miền. Prisma update theo `(id, version)` và tăng version trong transaction;
lưu từ phiên bản cũ trả `409 PROFILE_CONFLICT`, UI yêu cầu tải lại trước khi sửa.
Không nhận user ID, email hay dữ liệu tiền trong body/response hồ sơ.

Mobile dùng feature data/domain/presentation, `Either`, use case, ViewModel và
abstract DI. `AuthorizedApi` dùng cùng instance auth repository để tái sử dụng
kiểm tra expiry/clear credential khi 401, không đưa token vào profile domain/UI.
401 đưa app về signed out kể cả khi một auth request khác đang chạy.

Profile chỉ được tải khi unlocked. Lock/logout xóa profile và bản nháp khỏi
ViewModel; epoch bỏ qua response cũ. Locale đã lưu giữ trong bộ nhớ khi khóa,
reset về vi khi đăng xuất. Khởi động mới dùng vi tới khi unlock/tải được hồ sơ.
Không cache hồ sơ offline; mất mạng hiển thị lỗi và cho tải lại. Picker mở inline
trong AuthGate để không để lại dialog/overlay phía trên privacy cover.

## Triển khai và kiểm chứng

Cần deploy backend có module profile **trước** bản mobile này. Không có migration
schema mới; tận dụng `User`, `Currency`, `version` hiện có.

- Flutter analyze sạch; 50 unit/widget tests pass, gồm validation, serialization số
  nguyên, save/reload/cancel, lỗi mạng/409/401, response đến muộn, đổi locale sau
  lưu, màn 320×480 với text scale 2 và privacy khi picker đang mở.
- 82 backend tests pass; HTTP tests kiểm tra auth, ownership, DTO, catalog, IANA và no-store.
- 14 PostgreSQL integration tests pass trong database `auth_test` riêng kiểm tra lưu thật,
  reload, hai request đồng thời (200/409), tài khoản khác và token đã revoke.
- API build pass.

## Xuất dữ liệu và xóa tài khoản — MOB-P2-011

- Hồ sơ có dòng "Xuất dữ liệu": lấy `GET /account/export`, ghi file `freeva-export-YYYYMMDD.json` đúng body API (không decode lại), mở share sheet (`share_plus`), rồi xóa file tạm. Đóng share sheet không phải lỗi.
- "Xoá tài khoản" (`MOB-P2-019`): một popup có cảnh báo, "Xuất dữ liệu trước", ô mật khẩu; `DELETE /account` gửi `{password}` (server cần mật khẩu hiện tại, `SEC-P6-002`), không cửa sổ chờ. Lỗi (sai mật khẩu, bị giới hạn 5 lần mỗi 15 phút, mất mạng) hiện dưới ô và popup ở lại, không xóa gì local. Phiên hết hạn thì về đăng nhập. Thành công thì xóa phiên, PIN và hàng đợi sync trên máy, về màn đăng nhập với "Đã xóa tài khoản." (`AuthNotice.accountDeleted`).
- Không log email, ghi chú hay số tiền.

