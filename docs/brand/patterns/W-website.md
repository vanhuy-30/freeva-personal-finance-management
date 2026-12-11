# Nhóm W — Website

Trạng thái: **chốt thiết kế** W1 2026-12-01, W2 2026-12-01, W3 2026-12-02; cả ba đổi sang token dự án 2026-12-02. W1 làm lại theo **W1 v2** (2026-12-10, mục dưới), thay phần trang chủ và nguyên tắc màu, font của trang công khai.
Canvas: trang **14 · Website** (id `web`), file `Web*.dc.html` (W1), `Ad*.dc.html` (W2), `App*.dc.html` (W3). Spec chung: [design-system.md](../design-system.md), màu: [palette.md](../palette.md).

| Khối | Tên miền | Ứng dụng | Nội dung |
|---|---|---|---|
| W1 | freeva.io.vn | `apps/web` (Next, mới) | Trang công khai: giới thiệu, văn bản pháp lý, hỗ trợ, xoá tài khoản và xác nhận email từ link |
| W2 | admin.freeva.io.vn | mở rộng `apps/web-admin` | Quản trị nội bộ |
| W3 | app.freeva.io.vn | sau này | Web app cho người dùng, mới thiết kế |

## Nguyên tắc chung

- *(Trang công khai `apps/web`: thay bằng mục **W1 v2** bên dưới; quy tắc này còn áp cho W2, W3.)* **Theo token dự án** (`packages/design-tokens/tokens.json`), không có bộ màu riêng cho web (owner sửa 2026-12-02: "web khác xa bộ color scheme của dự án"): ink `#22283A`, chữ phụ `#5C6378`, chú thích `#6B7288`, viền `#E4E7F0`, nền phụ `#F4F6FB`, nút và link `#3F67D1`, thu `#23795A`, cảnh báo `#7A5A00` / `#FBF4E0`. Inter 400–600.
- Nút, chip và mục điều hướng là viên thuốc; ô nhập bo 16, thẻ bo 24. Mục đang chọn (sidebar, chip lọc) nền ink chữ trắng.
- Biểu đồ theo thứ tự xanh → tím → xanh trời → `#C1C8E4` ("Khác"). Icon danh mục dùng tint token.
- Thẻ số dư dùng lớp màu mờ (wash), mỗi màn một chỗ. Thẻ tổng ngân sách là thẻ trắng phẳng.
- Logo chỉ ở đầu trang của W1. Màn sản phẩm (W2, W3) chỉ có chữ "Freeva".
- Số tiền chi giữ màu ink, không dùng đỏ.
- Chữ thân thiện ("nhé", "nhẹ đầu"), không cứng. Chưa lên cửa hàng thì ghi "Sắp ra mắt".
- Màn rộng 1440. Riêng trang chủ có thêm bản điện thoại 390.

## W1 v2 · Trang công khai theo hướng C (2026-12-10)

Thay nguyên tắc chung và màn 1, 1b của W1 cho trang công khai (`apps/web`). W2, W3 giữ như cũ. Spec: [website-v2-design.md](../../product/website-v2-design.md), câu chữ: [copy-guidelines.md](../copy-guidelines.md), canvas: trang **14 · Website**, khối W1 (dựng lại từ trang thật 11/12); hướng chọn ban đầu: board cũ `WebV2C.dc.html` (đã gỡ khỏi canvas 11/12, bản lưu ở `docs/brand/canvas-history/website-v2/`). Task `WA-P2-106`.

- Màu theo bảng gốc `#5680E9` `#84CEEB` `#5AB9EA` `#C1C8E4` `#8860D0`, lấy qua token primitive (`--blue-600`, `--cyan-300`, `--violet-600`…) mà `tokens.css` xuất ra; web không có hex riêng.
- Font Be Vietnam Pro 400–700 (app vẫn Inter).
- Ô màu cạnh rõ, bo 28; nút và chip viên thuốc. Không dùng nền loang màu, mờ (blur).
- Logo lockup ở đầu và chân trang.
- Trang chủ: header dính (Tính năng · Riêng tư · Hỏi đáp · Tải app), hero chữ trái và cụm năm ô màu phải, dải khoản thu chi chạy ngang, "Freeva có gì" năm thẻ đánh số, khối Riêng tư nền ink, Hỏi đáp, ô Tải app xanh, chân trang. Dưới 980 px một cột, menu ☰.
- Trang phụ giữ bố cục, đổi header, footer, font, màu; đầu trang Hỏi đáp và trang link email dùng nền xanh nhạt phẳng có lưới chấm.

## W1 · Trang công khai

| # | Màn | Nội dung |
|---|---|---|
| 1 | Trang chủ | Đầu trang thẻ lớn nền xanh `#3F67D1 → #5680E9 → #5AB9EA` (ánh tím), lưới mờ, hai điện thoại vẽ đúng app (thẻ Tổng số dư wash, ô Thu/Chi, Ngân sách, giao dịch theo tint danh mục, thanh điều hướng ink có nút + xanh). Dải giao dịch chạy ngang. Khối "Ghi xong trước khi cà phê kịp nguội" (số "10 giây", ba bước: gõ số có nút 000, chạm danh mục, "Đã lưu" có Hoàn tác và số còn tiêu được). Khối Báo cáo có chú thích. Bento: "Nhắc đúng lúc, không làm phiền" (chồng ba thông báo), Mọi ví một chỗ, Ngân sách vừa sức (thanh vàng), Mục tiêu, Tài sản ròng (wash). Khối Quyền riêng tư nền ink "Tiền của bạn, chuyện riêng của bạn". FAQ. Thẻ CTA xanh "Bắt đầu từ ly cà phê sáng nay". Chân trang |
| 1b | Trang chủ · điện thoại | Bản 390, cùng thứ tự khối với bản máy tính (làm lại 2026-12-02): đầu trang xanh một điện thoại và hai thẻ nổi, dải giao dịch, khối "10 giây" ba thẻ xếp dọc, Báo cáo (điện thoại rồi bốn ý), bento xếp dọc, Quyền riêng tư, FAQ, CTA, chân trang. Menu ☰ thay thanh điều hướng |
| 2 | Điều khoản sử dụng | Ngày hiệu lực và cập nhật, mục lục 18 mục, văn bản dài |
| 3 | Chính sách bảo mật | Cùng bố cục màn 2 |
| 4 | Hỗ trợ | "Chúng tôi giúp được gì?", câu hỏi thường gặp theo cách dùng app |
| 5 | Xoá tài khoản | Ba bước xoá trong app (nhanh nhất); không còn app thì nhập email nhận link xác nhận; danh sách những gì bị xoá; nhắc xuất dữ liệu trước |
| 5b | · đã gửi email | Thẻ viền, quầng xanh nhạt |
| 5c | · xác nhận (từ link email) | "Xoá tài khoản này?", email che một phần, Xoá vĩnh viễn · Giữ tài khoản |
| 5d | · đã xoá | |
| 6 | Xác nhận email | Nút "Xác nhận email", "Link chỉ dùng được một lần." |

Màn thông báo (5b–6): nền trắng, thẻ có viền, quầng xanh nhạt.

## W2 · Admin

Khung: sidebar trái, nội dung bên phải. Đăng nhập bằng staff access token dùng chung. Chỗ thiếu API vẽ đủ màn và ghi dải vàng ngay trên board.

| # | Màn | Thiếu API (dải vàng trên board) |
|---|---|---|
| 1 | Đăng nhập | Nền phải wash, lưới mờ |
| 2 | Tổng quan | Không (số đếm và biểu đồ có từ `WA-P7-E01`). Bỏ thẻ "Không gặp lỗi" (Sentry) theo chủ dự án |
| 3 | Người dùng | Không (khoá, đăng xuất mọi thiết bị, tra cứu gần đây có từ `WA-P7-E01`). Xoá tài khoản: hướng dẫn tự xoá trong app hoặc trang web xoá tài khoản |
| 4, 4b | Cờ và cấu hình, sửa giá trị (popup) | Có API |
| 5 | Góp ý | Không (danh sách, chi tiết, đã xử lý có từ `WA-P7-E01`). Bỏ dòng "Thiết bị": app chưa gửi |
| 6 | Gợi ý danh mục | Có API |
| 7 | Nội dung | Không (FAQ có từ `WA-P7-E01`). Văn bản pháp lý chỉ xem, sửa trong repo theo chủ dự án, nên bỏ nút Sửa |
| 8 | Nhật ký | Không (API đọc và chống sửa/xoá có từ `WA-P7-E01`) |

## W3 · Web app

Khung `app_shell`: sidebar với nút "Ghi giao dịch" (phím N), Tổng quan, Giao dịch, Báo cáo, Ví, Ngân sách, Mục tiêu; nhóm "Thêm": Định kỳ, Cho mượn và đi mượn, Đầu tư, Nhập và xuất; Cài đặt ở đáy. Thanh trên: ô tìm (phím /), chọn tháng, nút mắt (ẩn số dư), chuông.

| # | Màn | Nội dung |
|---|---|---|
| 1 | Đăng nhập | "Dùng chung tài khoản với app Freeva nhé." Bên phải: "Ghi trên máy tính, xem lại trên điện thoại", thẻ số dư và dòng "Vừa ghi trên điện thoại" |
| 2 | Tổng quan | Thẻ tài sản ròng wash (88.420.000 ₫), tháng này Thu/Chi, ngân sách, giao dịch gần đây |
| 3 | Giao dịch | Chip lọc, danh sách theo ngày có tổng ngày |
| 3b | · ghi giao dịch (popup) | Popup trên màn Giao dịch |
| 4 | Báo cáo | Biểu đồ Chi/Thu (Thu màu tím), bảng danh mục có % và so tháng trước |
| 5 | Ví | Tổng số dư, danh sách theo loại (thẻ tín dụng có dư nợ · hạn mức), Ví đã ẩn; bên phải chi tiết ví: Đối soát số dư, Vào/Ra tháng này, giao dịch của ví |
| 6 | Ngân sách | Thẻ tổng phẳng, thanh từng danh mục có mốc 80% / 100% |
| 7 | Mục tiêu | Đã để dành, Cần mỗi tháng, Gần xong nhất; thẻ mục tiêu có vòng tiến độ, ngày đạt, Thêm tiền; bảng Lần góp gần đây |
| 8 | Nhập và xuất | Nhập CSV theo các bước như nhóm O, thẻ xuất nằm ngang bên dưới |
| 9 | Cài đặt | Mục bên trái: Hồ sơ, Thiết lập tài chính, Ứng dụng, Phiên đăng nhập, Dữ liệu và quyền riêng tư; Đăng xuất |

## Còn lại (chưa yêu cầu)

- W3: các màn Định kỳ, Cho mượn và đi mượn, Đầu tư, Tạo tài khoản; đối chiếu từng màn với API; viền ví đang chọn ở màn Ví đổi sang ink.
