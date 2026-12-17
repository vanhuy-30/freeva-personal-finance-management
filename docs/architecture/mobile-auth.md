# Mobile auth và khóa thiết bị — MOB-P1-001

Client Flutter dùng contract `/api/v1` và quyết định email/session ở
[ADR 009](adr/009-email-auth-sessions.md). Không thêm refresh token. Giao diện theo [nhóm A](../brand/patterns/A-onboarding-auth.md) (`DS-P2-004`); mobile không còn gọi `email-step` (backend vẫn giữ).

## Luồng

- Splash → auth gate → lần đầu cài là Welcome ("Bắt đầu" → Tạo tài khoản Freeva: Google/Apple (đăng nhập thật khi cờ bật, không thì "Sắp có"), email; hoặc "Đăng nhập"), các lần sau là màn Đăng nhập (email + mật khẩu cùng một màn, "Quên mật khẩu?", Google/Apple, "Đăng ký"). Google/Apple hiện nút nhưng chỉ báo "Sắp có" (OAuth mobile chưa làm).
- Đăng ký email: email, mật khẩu, nhập lại, danh sách điều kiện tự tick, ô đồng ý Điều khoản và Chính sách (`/help/legal` mở được khi chưa đăng nhập). `POST /auth/register` nhận `termsAccepted: true`; backend ghi `User.termsAcceptedAt` và `termsVersion`. Email đã có tài khoản thì backend trả `409 EMAIL_TAKEN` (app báo "Email này đã có tài khoản"; email-step vốn đã cho biết điều này). Đăng ký thành công thì app đăng nhập ngay bằng mật khẩu vừa nhập; gặp lỗi mạng hoặc `EMAIL_TAKEN` (gửi lại sau timeout) app cũng thử đăng nhập một lần, vào được thì đi tiếp. Không giữ mật khẩu trong ViewModel sau bước đó.
- Sau đăng ký: stage `setup` = Xác nhận email (không bắt buộc, nút "Xong", "Gửi lại") → Mục tiêu → Thói quen → Ngân sách (mỗi câu "Để sau" được; trả lời gửi `PATCH /profile/onboarding`; số ngân sách `PUT /budgets/current` nếu chưa có, không thì giữ trên máy) → Thiết lập tài chính (mỗi loại ví một cái, tạo qua use case ví trực tiếp vì danh sách ví chỉ chạy khi đã mở khoá) → Đặt PIN → Nhập lại PIN → Face ID/vân tay (nếu máy có). Mọi bước có "Để sau". Backend cho login trước verify (ADR 009).
- "Quên mật khẩu" gửi link; sau khi gửi, màn nói "kiểm tra email". Link trong email mở trang web; nút "Mở Freeva" gọi `freeva://reset-password?token=…` (`MOB-P2-016`). `DeepLinkService` (`app_links`) giữ link trong bộ nhớ đến khi `AuthViewModel.ready`, `AuthLinkHandler` gọi `startReset(token)`. Đang đăng nhập, khóa PIN hoặc ở bước setup thì hỏi xác nhận rồi đăng xuất (đặt lại mật khẩu huỷ mọi phiên; cảnh báo nếu còn thay đổi chưa đồng bộ vì đăng xuất xoá hàng đợi). Trước khi hiện form, app gọi `POST /auth/reset-password/check` (không tiêu thụ token, `BE-P2-021`): token hết hạn, đã dùng hoặc bị thay thì mở ngay màn "Link đã hết hạn" (`AuthStep.resetExpired`, nút "Yêu cầu link mới") thay vì để người dùng gõ mật khẩu rồi mới báo lỗi; không kiểm tra được (mất mạng, server bận, bị giới hạn) thì vẫn mở form và lúc lưu server quyết định. Link sai định dạng báo "Link không hợp lệ"; link hết hạn/đã dùng thì màn mật khẩu mới có nút "Yêu cầu link mới". Link xác nhận email do trang web tự xác nhận, app không xử lý. `AuthLinkParser` nhận sẵn dạng `https://…/reset-password` cho Universal/App Links sau này.
- **PIN không bắt buộc.** Không có PIN thì app không khóa khi vào nền (vẫn che màn hình) và phiên khôi phục thẳng vào app; có PIN thì khởi động lại luôn khóa. Người đã bỏ qua đặt PIN ở Cá nhân → Bảo mật → "Đặt mã PIN". Đăng nhập lại vào thẳng app, không qua bước PIN.
- UI giữ logo/tokens Freeva, nền surface, input/CTA bo góc, back navigation, password visibility, loading/error, l10n vi/en. Google/Apple chưa hiện vì OAuth chưa triển khai; không đưa legal draft nội bộ thành điều khoản in-app.
- Token trong mail vẫn là 64 ký tự hex; UI không còn ô nhập mã (chốt 2026-10-23), link mở thẳng app: `MOB-P2-016`. Password 8–128 ký tự (`minPasswordLength`/`maxPasswordLength`, `BE-P2-014`), không trim; đăng ký và đặt lại cần thêm ít nhất một chữ và một số (`hasLetterAndDigit`, `DS-P2-004`), đăng nhập chỉ kiểm tra độ dài. Email trim/lowercase; email sai trả `invalidEmail` trước khi gọi API.
- Login nhận opaque Bearer, hạn tuyệt đối và session ID. Khởi động lại khóa nếu có PIN; chưa có PIN thì vào thẳng app.
- Home có list phiên, thu hồi một phiên/mọi phiên, logout và khóa ngay. Logout online phải thành công mới xóa local; lỗi mạng cho phép thử lại. `401` của request có Bearer xóa credential và yêu cầu login.
- Xóa tài khoản (`MOB-P2-011`): `DELETE /account` phải thành công mới xóa phiên và PIN local; lỗi mạng hoặc server từ chối thì giữ nguyên. Xuất dữ liệu lấy đúng body `GET /account/export`.
- Quên PIN xóa credential **trên thiết bị**, không giả định đã revoke server. UI nói rõ phiên server còn đến hạn hoặc được thu hồi sau khi login lại.

## Lưu trữ và giới hạn

Mỗi môi trường và API origin có key riêng trong Keychain/Android encrypted secure storage; chuyển backend không tái sử dụng session/PIN của backend khác. Record legacy không tự migrate, cần login lại một lần.

Một record versioned chứa token, expiry,
session ID, email đăng nhập, tên hiển thị (để chào ở màn Mở khoá, `DS-P2-004`), salt/hash PIN, bộ đếm sai và lựa chọn biometric. Không lưu password/PIN thô. Tên bị xoá cùng record khi đăng xuất hoặc quên thiết bị.
PBKDF2-HMAC-SHA256, 600.000 vòng, salt ngẫu nhiên 32 byte, output 32 byte; chạy isolate để
không chặn privacy cover/UI. So sánh hash không dừng sớm theo nội dung.

Bộ đếm được ghi **trước** kiểm tra PIN, không reset bằng restart/kill app. Sau 5 lần sai,
xóa credential local và yêu cầu email/password. PIN đúng reset counter; lỗi mạng kiểm tra
phiên không bị tính như PIN sai. Bộ nhớ lỗi không cho mở khóa. Cold start không truy cập
server trước PIN; thiết lập PIN và mọi lần mở khóa đều kiểm tra phiên bằng `GET /sessions`.
Vì vậy phiên bị revoke không mở được bằng PIN/biometric.

### Mở khóa khi mất mạng (3 ngày)

Sau khi PIN/biometric đúng, nếu `GET /sessions` lỗi **mạng** thì app vẫn mở khóa khi đủ cả
ba điều kiện (`AuthRepositoryImpl._offlineUnlockAllowed`, chỉ đọc bộ nhớ, không I/O):

1. Lần server xác nhận phiên gần nhất (`verifiedAt`) cách hiện tại **không quá 3 ngày**.
2. Hạn tuyệt đối của phiên (`expiresAt`) chưa qua.
3. Đồng hồ máy không chạy lùi: giờ máy không thấp hơn mốc lớn nhất từng thấy (`maxSeenAt`)
   quá **5 phút**.

Không đủ điều kiện thì không mở khóa và báo **"Cần kết nối mạng để mở khóa"**
(`AuthError.offlineRequired`): không tính là sai PIN, không tăng bộ đếm, không xóa gì, bàn
phím mở lại (nhập lại PIN sau khi có mạng). Face ID bị hủy vẫn im lặng, nhưng lỗi này luôn hiện.
Record cũ chưa có hai mốc cần mạng một lần, rồi được ghi mốc, không bị đăng xuất.

- `verifiedAt`, `maxSeenAt` nằm trong record phiên (Keychain/Keystore). Chúng đi kèm các lần
  `_save` sẵn có (mỗi lần thử PIN đã ghi bộ đếm), nên không thêm lần ghi nào ở đường mở khóa; sau
  mỗi 2xx của API app chỉ nâng `verifiedAt` trong bộ nhớ. Khi kiểm tra mạng thành công, hai mốc
  đặt lại bằng giờ máy (chữa đồng hồ từng bị chỉnh tiến).
- Chỉ khi đủ điều kiện offline, kiểm tra phiên dùng timeout **4 giây** rồi mở khóa offline, để
  mạng chập chờn không treo màn khóa gần 45 giây. Ngoài cửa sổ vẫn dùng timeout 45 giây như cũ.
- Hết hạn cứng (`_token()` xóa vault) vẫn dùng đồng hồ máy thô như trước. Chỉ điều kiện offline
  dùng `maxSeenAt`, nên đồng hồ lệch không đăng xuất ai.
- Sau mở khóa offline, request có mạng đầu tiên nhận 401 nếu phiên đã bị thu hồi và đi theo
  luồng `sessionExpired` hiện có (đăng xuất, xóa hàng đợi vì không phải hết hạn tự nhiên).
- Giới hạn: người kiểm soát hoàn toàn đồng hồ (đóng băng giờ máy từ đầu) không bị phát hiện nếu
  chưa có server làm mốc giờ; cần biết PIN và chỉ thấy hàng đợi chưa gửi vì app chưa lưu dữ liệu
  tài chính trên máy. `maxSeenAt` chỉ nâng ở lần mở khóa/lưu, không ở mỗi lần vào foreground
  (tránh ghi Keychain thường xuyên). Cache đọc nếu có sau này phải xem lại ngưỡng 3 ngày.

Biometric là lựa chọn sau khi có PIN; chỉ hiển thị khi phần cứng có enrollment và đã bật
cho credential đó. Bật cần xác thực hệ điều hành thành công. Dùng `biometricOnly`, không
fallback passcode hệ điều hành; hủy/lỗi/không hỗ trợ vẫn có PIN. PIN luôn là fallback.

## Lifecycle và quyền riêng tư

- Auth gate không dựng home khi signed out, đang thiết lập lần đầu (`setup`) hoặc locked. Route protected mới phải dùng gate tương tự.
- Inactive/paused/hidden khóa và che UI ngay; kết quả unlock cũ không mở lại sau khi chuyển nền. Inactive do prompt biometric chỉ che, không hủy chính prompt đó; paused vẫn vô hiệu hóa kết quả mở khóa.
- Android: `FlutterFragmentActivity`, `USE_BIOMETRIC`, `FLAG_SECURE` chặn ảnh chụp/recents, tắt backup app để credential không restore sang máy khác.
- iOS: native cover opaque khi resign active; Face ID usage description; Keychain `unlocked_this_device`, entitlement access group giới hạn theo bundle ID. iOS không chặn screenshot chủ động lúc app foreground.
- Không log request/response, password, token, email hay PIN. Lỗi hiển thị qua mã l10n; không phản chiếu payload server.
- HTTP chỉ chấp nhận HTTPS và không theo redirect để tránh chuyển credential sang host khác.

Khóa này bảo vệ UI trên thiết bị bình thường, không phải bảo đảm chống thiết bị root/jailbreak,
runtime instrumentation hoặc rollback secure storage bởi kẻ có quyền hệ điều hành.
`local_auth` xác nhận biometric của thiết bị, không ràng buộc token bằng hardware key và
không phát hiện riêng việc thay đổi tập biometric enrollment. `SEC-P1-001` ghi residual này trong [security-test-phase1.md](security-test-phase1.md); không gắn token vào hardware key.

## Cấu hình và kiểm chứng

Màn khoá: Face ID/vân tay tự mở một lần khi vào màn (nếu đã bật), huỷ thì về bàn phím không báo lỗi; ô trái-dưới bàn phím gọi lại. Nhập đủ 6 số hoặc đang xác thực thì 6 chấm chạy sóng và bàn phím mờ, khoá cho tới khi có kết quả; sai PIN thì chấm xoá và bàn phím mở lại.

Xem [mobile README](../../apps/mobile/README.md#auth--mob-p1-001). Unit/widget tests kiểm tra
contract transport, validation, PIN/restart/expiry, opt-in/cancel biometric, revoke/logout,
lifecycle và kết quả unlock đến muộn. Native Face ID/fingerprint, Keychain/Keystore và
recents cần smoke test trên thiết bị thực trước phát hành.

Kết quả local: `flutter analyze` sạch, 33 tests pass; Android `:app:assembleDebug`
(JDK 17) và iOS simulator build pass. Cold launch trên iPhone 17 Pro simulator
(iOS 26) đã hiển thị login tiếng Việt, không lỗi Keychain sau khi thêm entitlement.

### Email-step và quyền riêng tư

Endpoint nhận email đã trim/lowercase, trả duy nhất `{nextStep: login|register}`,
`Cache-Control: no-store`. Dùng rate guard PostgreSQL hiện có: 30/IP và 5/email
mỗi operation/15 phút, `429 + Retry-After`; không trả user ID, password hash hoặc
verification state. Luồng email-first được yêu cầu **cố ý tiết lộ sự tồn tại của account**;
rate limit chỉ giảm lạm dụng, không loại bỏ enumeration. ADR 009/threat model đã cập nhật.
Discovery không cấp quyền và không thay credential; đăng ký trùng vẫn không ghi đè.
Backend phải deploy endpoint mới trước khi phát hành mobile dùng luồng này.

Bổ sung kiểm chứng: 41 backend unit tests và 13 HTTP/PostgreSQL integration tests pass,
gồm normalization, response tối thiểu/no-store, rate limit email-step và auth regression.
