# Ẩn số dư và cảnh báo phiên — MOB-P1-009

Không đổi API. Khóa app và màn che khi vào nền vẫn thuộc [mobile-auth.md](mobile-auth.md).

## Ẩn số dư

Hai lớp, cùng kiểu app ngân hàng:

- App switcher / recents: AuthGate khóa và che UI; Android `FLAG_SECURE`; iOS cover khi resign active. Không thay bằng việc chỉ che widget số tiền, vì tên ví và ghi chú vẫn có thể lọt vào snapshot.
- Một trạng thái chung toàn app (nút mắt ở Tổng quan, công tắc trong Cài đặt), MOB-P6-015. **Che**: số dư, tài sản, nợ, thẻ, vay, trả góp, đầu tư, mục tiêu, khoản thu (cả số suy ra từ thu), khoản sắp phải trả, màn Ngân sách và ô tháng ở Tổng quan (`MOB-P6-026`), mọi số tiền trong hộp thư thông báo (`MOB-P6-025`). **Vẫn hiện**: khoản chi, số ngân sách và tổng chi ở các màn khác, phần trăm, nhãn nhịp chi, ngày, số đang nhập. Chuỗi che `••••••`, trình đọc màn hình đọc "Đã ẩn". Mã: `BalancesHiddenScope`, `maskMoney`; `MoneyDisplay` mặc định che trừ chi và chuyển khoản; số chi cần luôn hiện thì truyền `sensitive: false`. Mặc định hiện số. Cờ `balancesHidden` nằm trong preference thiết bị `freeva.preferences.v1`, cùng bản ghi theme. Đăng xuất không xóa preference.

iOS không chặn screenshot lúc app đang mở. Nút mắt là cách giảm lộ số trong ảnh đó. Android đã chặn screenshot bằng `FLAG_SECURE`.

## Cảnh báo phiên mới

Sau khi vào trạng thái đã mở khóa, app gọi `GET /api/v1/sessions` và so với các id đã thấy trên máy. Id lưu secure storage, key `freeva.seen-sessions.v1` tách theo môi trường và API origin, cùng đường xóa credential khi đăng xuất, quên máy, thu hồi phiên hiện tại hoặc hết hạn. Khóa PIN không xóa danh sách.

- Chưa từng thấy id nào: ghi nhớ mọi phiên đang active, không báo.
- Có id không phải phiên hiện tại và chưa nằm trong danh sách: báo một lần, rồi ghi nhớ mọi id đang active.
- Lỗi mạng hoặc dữ liệu đã thấy bị hỏng: không báo, không ghi đè danh sách.
- Phiên bị thu hồi chỉ biến mất khỏi lần ghi sau, không tạo báo.

Banner trên Home dẫn tới phần quản lý phiên. Thông báo cục bộ chỉ khi người dùng còn bật **Cảnh báo phiên mới** (mặc định bật). Quyền thông báo được xin đúng lúc cảnh báo đầu tiên, không xin lúc mở app. Từ chối quyền thì banner vẫn hiện và không hỏi lại. Đồng ý lần đầu phát `notifications_opt_in`, không kèm property.

Nội dung chỉ nói có phiên đăng nhập khác. Không email, số dư, tên thiết bị, token hay id phiên. Không có payload gắn vào thông báo.

ADR 009 không lưu IP, user agent hay tên thiết bị, nên câu chữ không gọi đây là “thiết bị mới”. Máy đang bị đăng nhập nơi khác chỉ biết khi app được mở khóa lần sau. Push (FCM, `BE-P2-015`) chỉ dành cho hộp thư E05, không cho cảnh báo phiên: loại này vẫn so id phiên trên máy. Push chỉ mang chữ ngưỡng/ngày, không số dư, email, tên rule hay id phiên; token FCM gắn một phiên và bị xóa khi đăng xuất hoặc xóa tài khoản. Quyền thông báo vẫn xin khi người dùng bật một loại, không xin lúc mở app.

iOS không có khóa Info.plist cho nội dung hộp thoại quyền thông báo cục bộ. Câu giải thích nằm ở công tắc Cài đặt và ở banner.

## Kiểm chứng

Từ `apps/mobile`:

```sh
fvm flutter gen-l10n
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter test
```

`flutter analyze` sạch; toàn bộ 130 Flutter tests pass (13 tests mới), gồm bản preference cũ vẫn hiện số, che số đang đọc nhưng không che ô đang gõ, seed phiên không báo, phiên lạ báo một lần, phiên hiện tại không báo, lỗi mạng không đổi danh sách đã thấy, đăng xuất xóa danh sách, và nội dung thông báo không có số tiền hay email.

