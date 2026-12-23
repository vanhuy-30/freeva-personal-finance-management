# Nhóm G — Cá nhân và cài đặt

Trạng thái: **chốt thiết kế 2026-10-21**, đã code 2026-10-23 (G1 + G2); bỏ dòng Định dạng ngày (2026-10-23). Task: `DS-P2-003` (màn Cá nhân/Cài đặt/Giới thiệu/Đăng nhập/Khoá).
Canvas: trang **12 · Cá nhân, dữ liệu, đồng bộ**, khối G. 
(<https://claude.ai/artifact/SmyaVvz57doJiAM6Kn678T>, riêng tư). Spec chung:
[design-system.md](../design-system.md).

## Nguyên tắc riêng cho nhóm này

- **Hồ sơ = thông tin về bạn** (ảnh, tên, email). **Thiết lập tài chính = cách bạn quản lý tiền** (ví, danh mục, nhãn, tiền tệ, ngân sách, tháng tính từ, mục tiêu). **Ứng dụng = cách app chạy** (giao diện, ngôn ngữ, định dạng ngày, múi giờ, thông báo, ẩn số dư, bảo mật). Mỗi thiết lập chỉ có một chỗ sửa.
- Không thu thập dữ liệu app không dùng (thu nhập chính, ngày sinh, giới tính, số điện thoại, địa chỉ).
- Mỗi tài khoản một cách đăng nhập; không có "liên kết Google/Apple".
- Cá nhân là màn gốc của tab (có bottom nav); mọi màn khác trong nhóm không có bottom nav.
- Bật/tắt có hiệu lực ngay, không cần nút lưu. Hành động nguy hiểm (đăng xuất, thu hồi, xoá tài khoản) chữ đỏ, ở cuối, luôn hỏi lại.
- Chip trạng thái và nút hành động luôn cùng dòng với nội dung (nowrap, rút gọn dòng phụ).

## Các màn

| # | Màn | Nội dung | Ghi chú |
|---|---|---|---|
| 1 | Cá nhân | "Cá nhân". Thẻ hồ sơ (avatar chữ cái, tên, email che). **Tài sản** (4 ô một hàng, icon + tên): Ví của tôi · Tài sản ròng · Đầu tư · Vay và nợ. **Kế hoạch** (4 ô): Ngân sách · Mục tiêu · Định kỳ · Lịch. **Thiết lập:** Danh mục · Nhãn · Thu nhập và kỳ tính · Gợi ý tự động. **Ứng dụng:** Giao diện · Ngôn ngữ · Thông báo · Bảo mật (múi giờ theo máy; ẩn số dư bật/tắt ở Tổng quan). **Dữ liệu và hỗ trợ:** Nhập từ app khác · Xuất dữ liệu · Câu hỏi thường gặp · Góp ý · Điều khoản và quyền riêng tư. "Đăng xuất" (đỏ), "Phiên bản 0.0.1" | Ô Tài sản/Kế hoạch không có số phụ; máy hẹp hoặc chữ lớn thì 2 cột. Giá trị hiện tại ở bên phải mỗi dòng; ô Tài sản màu tiền (Đầu tư màu đầu tư), ô Kế hoạch màu kế hoạch, mọi dòng icon xám ([palette](../palette.md#màu-theo-nhóm-chức-năng)) |
| 2 | Hồ sơ | Avatar 96 + nút máy ảnh. Tên hiển thị. Email (đã xác nhận) · "Đổi"; chưa xác nhận (board 2c, thiết kế lại 2026-11-28): nhãn "Email" kèm chip vàng "Chưa xác thực", dưới ô một nút "Xác thực email" (không có dòng giải thích và không có nút "!": email chỉ dùng cho đặt lại mật khẩu và xác nhận, chưa đủ để cần giải thích; sau khi gửi: "Đã gửi link. Kiểm tra email rồi quay lại đây.", nút ẩn 60 giây; bị giới hạn thì "Thử lại sau n phút nhé."; mất mạng thì báo lỗi, nút còn) (app hiện còn ghi "Gửi link xác thực" kèm dòng giải thích, cần đổi theo board). Về app từ trình duyệt thì dòng tự cập nhật. Dòng "Xuất dữ liệu" (icon tải xuống, một dòng phụ; chưa có trên board, thêm ở `MOB-P2-011`). "Xoá tài khoản" (đỏ). "Lưu thay đổi" | Chạm nút máy ảnh mở sheet "Đổi ảnh đại diện" (2b): Chụp ảnh mới · Chọn ảnh từ thư viện; chỉ khi đã có ảnh mới thêm "Xoá ảnh đại diện" (đỏ). Board 2b vẽ trường hợp chưa có ảnh nên không có dòng xoá |
| 3 | Giao diện (sheet) | 3 thẻ chọn có ảnh thu nhỏ: Sáng · Tối · Theo máy (mặc định khi mới cài) | Đổi ngay khi chọn |
| 4 | Bảo mật | **Mở khoá:** Khoá bằng mã PIN, Mở bằng Face ID (công tắc), Đổi mã PIN. **Đăng nhập:** Phiên đăng nhập (số), Đổi mật khẩu | Face ID khoá khi chưa có PIN, kèm lý do ngắn |
| 5 | Phiên đăng nhập | Mỗi dòng một thiết bị (`BE-P6-001`): tên máy ("iPhone 15 Pro"), máy này có chip "Đang dùng"; máy khác có nút "Đăng xuất" (viền đỏ). Phiên cũ chưa có tên máy: "Máy này" / "Thiết bị không rõ". "Đăng xuất khỏi mọi thiết bị" (máy này vẫn đăng nhập) | Dòng phụ "iOS 18.1 · Đăng nhập 02/10" (máy này) hoặc "Android 14 · 3 giờ trước" (lần dùng gần nhất) |
| 12 | Xóa tài khoản (popup) | Xem bảng phụ thuộc: "Xoá tài khoản". 12b: sai mật khẩu | Boards `MeDeleteAccount`, `MeDeleteAccountError` (x 1380, 1840, y 1814) |
| 6 | Đăng xuất (popup) | "Đăng xuất khỏi máy này?" · "Dữ liệu vẫn nằm trong tài khoản của bạn." · Huỷ / Đăng xuất (đỏ) | |
| 7 | Nhãn | Ô tìm, danh sách nhãn + số giao dịch, nút + tạo nhãn. Chạm nhãn mở danh sách giao dịch đã lọc | |
| 8 | Góp ý | "Bạn muốn nói gì với Freeva?" Thẻ chọn một dòng: Lỗi · Ý tưởng · Lời khen. "Về phần nào?": Ghi chi · Báo cáo · Ví · Danh mục · Giao diện · Khác. Ô nội dung (nhãn đổi theo loại, đếm ký tự). Ảnh chụp màn hình (ảnh nhỏ có nút bỏ + ô thêm). Công tắc "Trả lời tôi qua email". "Gửi góp ý" | Modal |
| 9 | Đã gửi góp ý | Minh hoạ nét vẽ tay máy bay giấy, "Cảm ơn bạn!", "Freeva sẽ đọc và trả lời qua email.", "Xong" (ink) | Khi tắt trả lời qua email thì bỏ vế sau |
| 10 | Câu hỏi thường gặp | Ô tìm, danh sách mở/thu (một câu mở), thẻ cuối "Chưa thấy câu trả lời? · Gửi góp ý cho Freeva" | |
| 11 | Thông báo | **Nhắc nhở:** Nhắc ghi chi (mỗi ngày, giờ chọn được), Tổng kết chi tiêu (mỗi tuần/tháng). **Cảnh báo:** Ngân sách sắp hết (80% và 100%), Thẻ tín dụng đến hạn (trước 3 ngày), Máy mới đăng nhập | Công tắc có hiệu lực ngay; giá trị chạm để đổi (`text.link`) |

## Trường và mục đích

| Trường | Nằm ở | Dùng để |
|---|---|---|
| Ảnh đại diện (ảnh hoặc chữ cái) | Hồ sơ | Nhận diện ở Cá nhân, màn Mở khoá |
| Tên hiển thị | Hồ sơ | Lời chào "Chào Minh" |
| Email | Hồ sơ | Đăng nhập, khôi phục, trả lời góp ý |
| Ngân sách tháng | Thiết lập tài chính | Khối ngân sách ([F-reports.md](F-reports.md)), cảnh báo |
| Mục tiêu (tối đa 2) | Thiết lập tài chính | Thứ tự khối trên Tổng quan ([B-overview.md](B-overview.md)) |
| Tiền tệ mặc định, Tháng tính từ | Thiết lập tài chính | Ví mới; kỳ tháng của báo cáo |
| Ngôn ngữ | Ứng dụng | Hiển thị ngày giờ, chữ |

## Thành phần mới (bổ sung vào design system)

- **Dòng cài đặt có giá trị:** icon 32, nhãn, giá trị `text.secondary` bên phải, mũi tên.
- **Dòng có hành động chữ:** tiêu đề + dòng phụ một dòng, hành động `text.link` ("Đổi") bên phải.
- **Dòng công tắc có giá trị chạm được:** dòng phụ chứa giá trị `text.link` (giờ nhắc, ngưỡng %).
- **Avatar có nút sửa:** tròn 84, nút máy ảnh 34 nền ink viền màu nền.
- **Thẻ chọn giao diện có ảnh thu nhỏ.**
- **Ô đính kèm ảnh:** ảnh 56×72 bo 12 có nút bỏ, ô thêm viền đứt.
- **Màn cảm ơn:** minh hoạ nét vẽ tay, tiêu đề `headline`, một dòng, nút ink.

## Phụ thuộc khi làm code

| Việc | Ghi chú |
|---|---|
| Hồ sơ | Thêm tên hiển thị, ảnh đại diện (lưu trữ ảnh) vào profile API; mục tiêu lưu từ onboarding. |
| Ngân sách tháng | `BE-P2-E02`. |
| Thông báo | Hộp thư và công tắc `BE-P2-E05`; giờ yên theo timezone hồ sơ. Push FCM `BE-P2-015`. |
| Đổi email | API đổi email có xác nhận lại qua thư. |
| Đổi mật khẩu khi đang đăng nhập | API mới (Phase 1 chỉ có đặt lại qua email). |
| Xoá tài khoản | Một popup (board 12, `MOB-P2-019`): "Xóa tài khoản?" · "Mọi dữ liệu của bạn sẽ bị xóa ngay và không khôi phục được." · liên kết "Xuất dữ liệu trước" (mở màn xuất, popup đóng) · dòng "Cần xác nhận mật khẩu để xoá tài khoản" · ô mật khẩu có nút mắt · Huỷ / Xóa vĩnh viễn (đỏ, tắt khi ô trống hoặc đang gửi). Xoá ngay, không thời gian chờ. Lỗi hiện ngay dưới ô và popup ở lại, dữ liệu còn nguyên: sai mật khẩu "Mật khẩu hiện tại chưa đúng." (board 12b), bị giới hạn "Thử lại sau n phút nhé.", mất mạng "Chưa xóa được. Dữ liệu của bạn vẫn còn nguyên.". Đang gửi thì không đóng được. Phiên hết hạn thì về đăng nhập với lỗi hết phiên. Xong thì về đăng nhập với "Đã xóa tài khoản.". Màn nhỏ hoặc chữ lớn: hai nút xếp dọc, Xóa trước. Tài khoản chỉ đăng nhập OAuth (server cần phiên mới ≤ 10 phút, `SEC-P6-002`) chưa vẽ: Google/Apple trên mobile còn "Sắp có" và hồ sơ chưa có cờ có mật khẩu. |
| Góp ý | API nhận nội dung, loại, chủ đề, ảnh, đồng ý liên hệ; Phase 1 chỉ sao chép. Ảnh có thể chứa số dư: nhắc trước khi gửi. |
| Nhãn | API mới có danh sách và tạo; cần đổi tên, xoá, số giao dịch mỗi nhãn. |
| Phiên đăng nhập | API không có tên máy; hiện "Máy này" / "Phiên khác". |
| Copy l10n | Thay chuỗi dài (`profileCurrencyHint`, `profileFiscalHint`, `feedbackHelp`, `authForgetHelp`…) bằng chữ ngắn ở trên; bỏ "(nháp)" khỏi tên mục pháp lý khi có bản chính thức. |
