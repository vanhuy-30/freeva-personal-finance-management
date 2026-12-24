# Nhóm B — Tổng quan

Trạng thái: **chốt thiết kế 2026-10-21**, **đã code 2026-10-22** (`lib/features/home/`). Task: `DS-P2-003` (màn Tổng quan).
Canvas: trang **07 · Tổng quan, báo cáo, dự báo**, khối B. 
(<https://claude.ai/artifact/SmyaVvz57doJiAM6Kn678T>, riêng tư). Spec chung:
[design-system.md](../design-system.md). Lần đầu dùng và thứ tự theo mục đích ở
[A3-onboarding-three-questions.md](A3-onboarding-three-questions.md).

**B · 1c (`MOB-P6-017`, 2026-12-23):** còn việc thiết lập thì thẻ việc kế tiếp nằm dưới thẻ tài sản ròng, mỗi lần một việc (board `BHomePin`: chỉ còn PIN). Không còn bố cục riêng cho lần đầu: chưa có ví thì thẻ này thế chỗ thẻ số dư, mọi phần khác giữ nguyên. Khối tháng ghi "Khoảng n/ngày".

## PA 3 · Tài sản ròng + ô nhanh (`MOB-P6-005`, 2026-11-20)

Owner chọn PA 3 trong 5 phương án làm lại; các phương án còn lại và board cũ B9/B10 đã xoá khỏi canvas (2026-11-20). PA 3 là board `BHome` (B1). Board B1–B5, B7 và `InsHome` (nay xếp ở hàng B, tên "B · 9. Có điều đáng chú ý (S.1)") đã vẽ lại theo PA 3 với số liệu của golden; B6 (đang tải) và B8 (lỗi) không đổi. Thay màn 1 bên dưới; quy tắc của các trạng thái 2–8 giữ nguyên, trừ B4: không còn đưa thẻ lên trên theo mục tiêu "Quản lý khoản nợ", board đổi tên "Có thẻ tín dụng" (ô Thẻ một mình thì chiếm cả hàng).

Thứ tự: lời chào + tìm + chuông → thẻ **Tài sản ròng** (wash) → 4 nút nhanh (Ghi thu · Chuyển ví · Ví của tôi · Đầu tư) → lưới ô → Xem lại tháng trước (chỉ đầu tháng) → Đáng chú ý → Gần đây.

Màu theo nhóm ([palette](../palette.md#màu-theo-nhóm-chức-năng)): nút nhanh xanh dương, Đầu tư xanh ngọc; ô Sắp phải trả và Mục tiêu tím, Thẻ tín dụng xanh dương, Đầu tư xanh ngọc. Thanh Có: ví `role.progressSoft` + đầu tư `role.progress`; thanh Nợ `role.neutral`. Vòng ngân sách, vòng mục tiêu, thanh thẻ dùng `role.progress` khi chưa tới ngưỡng.

| Khối | Nội dung | Ghi chú |
|---|---|---|
| Thẻ Tài sản ròng | "Tài sản ròng", nút mắt, số `moneyDisplay`, tag "▲ 1,8% tháng này", hai ô **Có** / **Nợ** (số 17/600, thanh 6, dòng phụ "Đầu tư chiếm 92%" hoặc "Trong N ví" / "Bằng 27% tài sản" (nợ vượt tài sản vẫn ghi số thật, từ 10 lần ghi "Hơn 10 lần tài sản") hoặc "Chưa có khoản nợ") | Có = tài sản, Nợ = thẻ tín dụng + đi mượn + khoản vay chưa lưu trữ. Tag so với ngày cuối trước kỳ (lịch sử 30 ngày, tiền tệ hồ sơ); ghi bằng số tiền khi số đó ≤ 0 hoặc phần trăm quá lớn; ẩn khi làm tròn còn 0,0%, khi đang quy đổi sang tiền tệ khác, hoặc khi thiếu dữ liệu. Ẩn số dư che số lớn và hai ô, tag % vẫn hiện. Viên tiền tệ khác, dòng chưa quy đổi, "Xem tổng theo …" giữ như B3. Có mở Ví, Nợ mở Vay và nợ |
| Ô Tháng (rộng) | Vòng 88 (72 ở màn ≤ 340) % ngân sách đã dùng, chấm đen là hôm nay; "Tháng 11 còn" + tag trạng thái ngân sách ("Đúng nhịp"…), số còn lại 24/600, "Khoảng 480.000 mỗi ngày", "Đã chi … / …" | Mỗi ngày = còn lại / số ngày sau hôm nay (giống Dự báo chi), ẩn ở ngày cuối kỳ và khi đã vượt ("Tháng 11 vượt", số đỏ). Chưa có ngân sách: "Chi tháng 11", số đã chi, "Đặt ngân sách". Mở Ngân sách |
| Ô Sắp phải trả | Tổng đến cuối kỳ, "3 khoản đến 30/11", tag khoản gần nhất "Học phí còn 5 ngày" (vàng; đỏ "… quá hạn") | Gồm hóa đơn chưa trả (cả quá hạn), định kỳ chi từ hôm nay, kỳ trả khoản vay (`installmentMinor`), dư nợ thẻ có hạn trong kỳ. Chỉ tiền tệ chính. Ẩn khi không có khoản nào hoặc lịch/khoản vay tải lỗi. Mở Lịch |
| Ô Thẻ tín dụng | "78% đã dùng", thanh màu theo mức (như B4), "Thẻ chính · hạn 25/11" | Thẻ dùng nhiều nhất, rồi hạn gần nhất. Mở chi tiết thẻ |
| Ô Mục tiêu | Hai vòng 52 với % và tên | Hai mục tiêu đang góp đầu tiên; thay khối Mục tiêu cũ dưới thẻ số dư. Mở Mục tiêu |
| Ô Đầu tư | Đường 30 ngày, "+8,0%" xanh (lỗ: đỏ, "−"), "Lãi …" / "Lỗ …" | Từ `GET /investments/summary` và phần đầu tư của lịch sử tài sản ròng. Mở Đầu tư |

- Ô nhỏ cao tối thiểu 152, hai ô một hàng cao bằng nhau; ô nào không có dữ liệu thì bỏ, ô lẻ cuối chiếm cả hàng.
- Bỏ khối "Chi tháng" (phân bổ danh mục) và khối Thẻ tín dụng cũ; phân bổ chi xem ở Báo cáo. Dòng "Ví USD: chi … tháng này" của B3 cũng bỏ theo.
- Dữ liệu ô (lịch sử tài sản ròng, đầu tư, khoản vay, lịch) tải cùng lúc với Tổng quan, lỗi riêng từng phần chỉ làm ẩn ô đó.

## Nguyên tắc riêng cho nhóm này

- Loại màn **Tổng quan**: lời chào, thẻ số dư có lớp màu (chỗ duy nhất có wash), menu nhanh, khối tóm tắt.
- Thứ tự từ trên xuống: lời chào + tìm + chuông → thẻ số dư → 4 nút nhanh → khối theo mục tiêu (nếu có) → Chi tháng này → Gần đây.
- Lỗi một phần không chặn cả màn: lời chào, nút nhanh và nút + luôn dùng được.
- Chuông thông báo mở hộp thư in-app (`BE-P2-E05`).

## Các màn

| # | Màn | Nội dung | Ghi chú |
|---|---|---|---|
| 1 | Tổng quan | "Thứ Ba, 21/10" · "Chào Minh", nút tìm (mở C1.2), nút chuông. Thẻ số dư: "Tổng số dư · 4 ví", số `moneyDisplay`, nút mắt, hai ô Thu/Chi tháng. Nút nhanh: Ghi thu · Chuyển ví · Ví của tôi · Đầu tư. Khối "Chi tháng 10" (thanh phân bổ 4 màu dữ liệu + chú thích %). "Gần đây" 3 dòng + "Xem giao dịch" | Chạm khối chi mở Báo cáo; chạm dòng mở C1.5 |
| 2 | Ẩn số dư | Chỉ tổng số dư thành `••••••`, nút mắt gạch chéo. Thu/chi, khối chi, giao dịch vẫn hiện | Xem quy tắc ẩn số dư bên dưới |
| 3 | Nhiều tiền tệ | Số lớn là tổng các ví cùng tiền tệ hồ sơ ("Tổng số dư · 4 ví VND"). Tiền tệ khác thành viên nhỏ dưới số: "1.250,00 USD · 1 ví" (chạm mở danh sách ví). Khối chi tính theo tiền tệ hồ sơ, thêm một dòng "Ví USD: chi 35,00 USD tháng này" | Số lớn mặc định **không quy đổi**. Có tỷ giá người dùng nhập thì số lớn thành "Tổng quy đổi VND · N ví" (chỉ cộng tiền tệ đổi đúng minor unit), Thu/Chi tháng theo cùng cách; viên tiền tệ vẫn giữ số gốc. Tiền tệ thiếu tỷ giá hoặc lệch lẻ hiện dòng "USD: chưa có tỷ giá, chạm để nhập" và không vào tổng. Dòng "Xem tổng theo …" đổi tiền tệ hiển thị (lưu trên tài khoản). Chỉ hiển thị, xem [ADR 006](../../architecture/adr/006-money-and-fx.md). **Chỉ hiện khi dùng từ hai loại tiền** (ví kể cả ví ẩn, hoặc tiền trong báo cáo): một loại tiền thì không có tổng quy đổi, dòng chưa quy đổi, "Xem tổng theo …" (`MOB-P3-004`). Chưa có trên board: viên "Xem tổng theo", dòng chưa quy đổi, ô nhập tỷ giá |
| 4 | Mục tiêu quản lý nợ | Người dùng chọn "Quản lý khoản nợ" ở A1.2 → khối **Thẻ tín dụng** lên trên khối chi. Mỗi thẻ: tên, thanh đã dùng / hạn mức, "Đến hạn 25/10" | Thanh: < 70% `data.1`, 70–90% `amber.500`, > 90% `red.500`. Đến hạn trong 7 ngày: chip `status.warningBg` |
| 5 | Đầu tháng | Thu/chi = 0 (chữ `text.onWash`). Khối chi: thanh rỗng, "Chưa có khoản chi nào." và nút "Ghi chi" cùng một hàng. Thẻ "Xem lại tháng 10 · Chi … · Thu …" mở Báo cáo của tháng đó (`/reports?on=`, `MOB-P6-018`) | "Tháng" theo ngày bắt đầu kỳ trong hồ sơ |
| 6 | Đang tải | Lời chào, nút nhanh hiện thật; thẻ số dư giữ wash với khối skeleton trắng mờ; khối chi và Gần đây là skeleton `bg.skeleton` | Không hiện số 0 giả |
| 7 | Ngoại tuyến | Banner trong nội dung, nền `status.infoBg`: "Đang ngoại tuyến · Số liệu lúc 09:30. Vẫn ghi chi được." Dữ liệu đã lưu vẫn hiện; giao dịch chưa gửi có dòng phụ "Chờ đồng bộ" | Chi tiết hàng chờ, xung đột: nhóm H |
| 8 | Lỗi tải | Thẻ trắng thay chỗ thẻ số dư: icon lỗi, "Chưa tải được số dư", "Dữ liệu của bạn vẫn an toàn.", nút "Thử lại" (secondary) | Chỉ khi chưa có dữ liệu lưu; có dữ liệu thì dùng màn 7 |

## Quy tắc ẩn số dư

- Bật bằng nút mắt trên thẻ số dư hoặc công tắc trong Cài đặt; nhớ theo thiết bị.
- **Chỉ ẩn số dư**: tổng số dư, số dư các tiền tệ khác, số dư từng ví (danh sách ví, chi tiết ví, ô chọn ví). Thu/chi, báo cáo, số tiền giao dịch vẫn hiện.
- Hạn mức và "đã dùng" của thẻ tín dụng không phải số dư, vẫn hiện.
- Trình đọc màn hình đọc "số dư đã ẩn".
- Khác với khoá app: chưa mở khoá thì không hiện số tiền nào, kể cả ở màn chuyển app ([A-onboarding-auth.md](A-onboarding-auth.md)).

## Thành phần mới (bổ sung vào design system)

- **Viên tiền tệ phụ** trong thẻ số dư: cao 32, nền trắng 72%, số `titleM` + mã tiền tệ và số ví `label`, mũi tên.
- **Khối thẻ tín dụng:** thẻ trắng, mỗi thẻ một dòng tên + chip đến hạn, thanh tiến độ 8, dòng "Đã dùng … / Hạn mức …".
- **Banner ngoại tuyến:** nền `status.infoBg`, chữ `status.info`, icon mây gạch chéo, hai dòng.
- **Thẻ lỗi khối:** icon trong ô `status.dangerBg`, tiêu đề `titleL`, một dòng trấn an, nút secondary "Thử lại".
- **Skeleton trên wash:** khối trắng 72% thay cho `bg.skeleton` để giữ lớp màu.

## Trạng thái code

| Việc | Đã làm / còn chờ |
|---|---|
| Ẩn số dư chỉ ẩn số dư | Đã làm. Danh sách giao dịch và báo cáo không che số nữa. |
| Tên trong lời chào | Đã có `User.displayName` (API + mobile đọc). Chưa có tên thì "Chào bạn". Màn sửa tên: nhóm G. |
| Tổng số dư và "· N ví" | API net-worth bỏ ví đã ẩn; "N ví" đếm ví đang dùng theo tiền tệ. |
| Khối thẻ tín dụng | Hiện khi có ví thẻ tín dụng, dưới khối Chi. Khi nhóm A lưu mục tiêu "Quản lý khoản nợ" thì đưa lên trên. |
| Ngoại tuyến | Số liệu chỉ giữ trong bộ nhớ (không ghi số dư xuống máy), xoá khi khoá/đăng xuất. Mở app khi mất mạng thì ra thẻ lỗi (màn 8). |
| Chuông thông báo | Mở hộp thư `/notifications` (`BE-P2-E05`). Còn tin chưa đọc thì có chấm 8 màu primary. |
| Nút tìm, chạm dòng giao dịch | Tạm mở tab Giao dịch / màn sửa giao dịch hiện có; màn tìm và sheet chi tiết thuộc nhóm C. |

## Phụ thuộc khi làm code

| Việc | Ghi chú |
|---|---|
| Ẩn số dư chỉ ẩn số dư | `MOB-P1-009` hiện ẩn mọi số tiền (tổng quan, báo cáo, danh sách ví, danh sách giao dịch) — đổi theo quy tắc trên. |
| Khối theo mục tiêu | Cần lưu câu trả lời A1.2 vào hồ sơ (đã ghi ở nhóm A). |
| Số dư thẻ tín dụng, ngày đến hạn | Ví có `creditLimit`, `dueDay`; cần tính "đã dùng" và ngày đến hạn kế tiếp. |
| Thời điểm số liệu khi ngoại tuyến | Cần lưu thời điểm tải tổng quan gần nhất. |
| Chuông thông báo | Hộp thư in-app `BE-P2-E05`; push FCM `BE-P2-015`. |
| Copy l10n | Mọi chuỗi qua `S`, viết tiếng Việt trước. |
