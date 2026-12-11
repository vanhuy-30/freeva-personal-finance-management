# Website v2 · Trang công khai theo hướng C

Task: `WA-P2-106`. Branch: `refactor/web-home-redesign`. Ngày: 2026-12-10.
Canvas: trang **14 · Website**, khối W1 (dựng lại từ trang thật 11/12). Bản hướng C ban đầu (hero và "Freeva có gì"): board cũ `WebV2C.dc.html` (đã gỡ khỏi canvas 11/12, bản lưu ở `docs/brand/canvas-history/website-v2/`). Câu chữ: [copy-guidelines.md](../brand/copy-guidelines.md).

## Vì sao làm

Trang `freeva.io.vn` (W1, làm 03/12) chủ dự án thấy còn đơn giản, câu chữ đọc lên giống AI viết. Trang chủ phải trông chỉn chu và có điểm nhấn, vì đây là chỗ người ta biết tới app trước khi app lên cửa hàng.

Câu chuyện của Freeva, theo chủ dự án: người Việt ngày càng quan tâm tới tiền nhưng thiếu công cụ và kiến thức để quản lý bài bản. Freeva muốn là công cụ quản lý tài chính cá nhân hữu ích nhất, hướng tới tự do tài chính. Phần kiến thức và cộng đồng là chuyện sau, trang này chưa nói tới.

## Mục tiêu

- Trang chủ sáng, sạch, có chiều sâu, chuyển cảnh mượt giữa các phần.
- Câu chữ theo [copy-guidelines.md](../brand/copy-guidelines.md): nói thẳng app làm gì, không câu sáo.
- Dùng logo lockup gốc (`docs/brand/freeva-logo-lockup.png`).
- Màu bám bảng gốc của dự án: `#5680E9` `#84CEEB` `#5AB9EA` `#C1C8E4` `#8860D0`.

## Không làm trong đợt này

- Máy tính "Bao giờ bạn tự do tài chính?" và mục "Công cụ" trên menu (chủ dự án 2026-12-10: để đợt sau).
- Ô đăng ký email "Nhận tin khi ra mắt" (chủ dự án gạt).
- Mục Kiến thức, Cộng đồng.
- Bản tiếng Anh.

## Không được thành (anti-goals)

- Nền loang màu, mờ (blur) kiểu hướng A: chủ dự án không ưng.
- Trang trắng một khối màu kiểu hướng B: quá đơn giản.
- Câu tình huống than thở + chơi chữ, câu đối xứng, câu sáo (xem guideline).
- Hứa tính năng chưa có, nói app đã lên cửa hàng.
- Trang chỉ đẹp trên máy tính: điện thoại 375 phải đọc và dùng tốt.

## Các hướng đã cân nhắc

| Hướng | Mô tả | Kết quả |
|---|---|---|
| A · Trời sáng | Nền loang xanh trời → tím mờ, điện thoại giữa, vòng chấm xoay, thẻ kính | Chủ dự án không ưng phần nền pha màu |
| B · Trang trắng, khối màu | Trắng, chữ lớn trái, một khối gradient chứa điện thoại; phần tính năng ghim khung bên phải đổi theo cuộn | Quá đơn giản |
| **C · Khối màu rõ nét** | Không blur. Hero là cụm ô màu cạnh rõ, mỗi ô một mảnh giao diện app; dải khoản thu chi chạy ngang; lưới tính năng đánh số | **Chốt 2026-12-10** |

Về cách làm: chủ dự án chọn làm bản thử vừa trên canvas vừa code thật để so, rồi code cả trang trực tiếp (hiệu ứng cuộn chỉ đánh giá được trên trang thật).

## Thiết kế đã chốt

### Nhận diện

- Font **Be Vietnam Pro** 400/500/600/700 cho cả trang web công khai (app vẫn Inter).
- Màu chữ chính ink `#22283A` (token `ink.900`), chữ phụ `#5C6378` (`ink.500`), chú thích `#6B7288` (`ink.450`), viền `#E4E7F0` (`ink.200`).
- Nút chính nền `#3F67D1` (`blue.600`), chữ trắng, viên thuốc cao 54. Nút phụ viền nhạt nền trắng. Nút "Tải app" ở header nền ink.
- Ô màu dùng: `blue.600` `#3F67D1` (chữ trắng), `cyan.300` `#84CEEB` (chữ ink), `violet.600` `#7048B8` (chữ trắng), `blue.50` `#EEF2FD`, `cyan.50` `#EDF7FD`, `violet.50` `#F4F0FB`, trắng có viền. Không dùng `#5680E9`/`#8860D0` làm nền dưới chữ nhỏ (tương phản không đủ), chỉ cho thanh, vòng, biểu đồ.
- Bo góc: ô và thẻ 28, chip và nút viên thuốc.
- Logo: lockup PNG, cao 28 (điện thoại 26), chỉ ở header và footer.

### Thứ tự trang chủ

1. **Header** dính trên cùng, nền trắng 90% có blur nhẹ, viền dưới mảnh. Lockup · Tính năng (`#features`) · Riêng tư (`#privacy`) · Hỏi đáp (`/support`) · nút **Tải app** (`#download`). Dưới 900px: menu ☰ như hiện tại.
2. **Hero** hai cột. Trái: chip "Sắp ra mắt trên iPhone và Android", H1, dòng phụ, hai nút. Phải: cụm 5 ô (lưới 6 cột):
   - ô 1 (4 cột, `blue.600`): "Tháng này còn tiêu được", **4.131.000 ₫**, thanh 59%, "Đã tiêu 5.869.000 / 10.000.000 ₫"
   - ô 2 (2 cột, `cyan.300`): vòng 62%, "Đi Đà Lạt", "6,2 / 10 triệu"
   - ô 3 (2 cột, trắng viền): "Ăn uống" 80%, thanh tím, "Còn 800.000 ₫"
   - ô 4 (4 cột, `blue.50`): "Chi tiêu tuần này" 2.380.000 ₫, 7 cột T2…CN, cột T7 đậm
   - ô 5 (6 cột, `violet.600`): dấu tích, "Đã lưu Cà phê", "−29.000 ₫ · Tiền mặt · 8:05", "Hoàn tác"
   Nền hero: lưới chấm rất nhạt, mờ dần ra mép (mask), không blur màu.
3. **Dải khoản thu chi**: hai hàng chip chạy ngang ngược chiều (Cà phê −29.000, Lương +15.000.000…), chấm màu nhỏ, khoản thu màu `#23795A`. Rê chuột thì dừng. Mép trái phải mờ dần.
4. **Freeva có gì** (`#features`): lưới 3 cột, 5 thẻ đánh số 01–05, mỗi thẻ một minh hoạ nhỏ: Ghi chi tiêu (rộng 2 cột, `blue.50`, bàn phím số), Ngân sách (trắng viền, 2 thanh), Báo cáo (trắng viền, vòng 4 màu theo thứ tự biểu đồ), Mục tiêu (`cyan.50`, thanh Quỹ dự phòng), Nhiều ví (`violet.50`, hai dòng ví).
5. **Riêng tư** (`#privacy`): một khối lớn nền ink, cạnh rõ, chữ trắng. Trái tiêu đề và dòng phụ; phải ba ý dạng ô trắng 8% viền mảnh. Bên phải hoặc dưới có ô màn khoá "•••••••• ₫" như bản cũ (vẽ lại theo kiểu ô, không điện thoại).
6. **Hỏi đáp**: tiêu đề trái, danh sách câu hỏi mở/đóng bên phải (dữ liệu từ `loadFaq("web_home")` như hiện tại), link "Xem thêm ở trang Hỏi đáp".
7. **Tải app** (`#download`): ô lớn `blue.600`, chữ trắng, hai nút store hiện "Sắp ra mắt" (component `StoreButtons` hiện có, đổi kiểu).
8. **Footer**: lockup, câu mô tả, link Hỏi đáp · Điều khoản sử dụng · Chính sách bảo mật · Xoá tài khoản, "© 2026 Freeva. Làm tại Việt Nam."

### Câu chữ (bản nháp để chủ dự án duyệt)

| Chỗ | Chữ |
|---|---|
| Tiêu đề tab, OG | Freeva · Biết mình đã tiêu gì, còn bao nhiêu |
| Hero H1 | Biết mình đã tiêu gì, **còn bao nhiêu.** (cụm sau có vệt gạch `cyan.300`) |
| Hero phụ | Ghi một khoản chi mất vài giây. Không cần liên kết ngân hàng. |
| Nút | Tải app · Xem tính năng |
| Tính năng | **Freeva có gì** / Những phần bạn sẽ mở mỗi ngày. |
| 01 Ghi chi tiêu | Gõ số, chọn danh mục là xong. Danh mục hay dùng luôn nằm ở đầu. |
| 02 Ngân sách | Đặt mức chi cho từng khoản. Sắp chạm mức thì app nhắc. |
| 03 Báo cáo | Xem tiền đi đâu theo tuần, tháng hoặc năm. |
| 04 Mục tiêu | Để dành cho từng việc và biết bao giờ thì đủ. |
| 05 Nhiều ví | Tiền mặt, ngân hàng, ví điện tử, thẻ tín dụng. Xem chung một chỗ. |
| Riêng tư | **Freeva giữ gì, không giữ gì** / Freeva chỉ giữ những gì cần để app chạy cho bạn. |
| · ý 1 | Không quảng cáo, không bán dữ liệu. Số liệu của bạn chỉ dùng để app chạy cho chính bạn. |
| · ý 2 | Khoá bằng PIN hoặc Face ID. Chưa mở khoá thì không hiện số tiền nào, kể cả lúc chuyển app. |
| · ý 3 | Muốn đi lúc nào cũng được. Xuất toàn bộ dữ liệu về máy, hoặc xoá hẳn tài khoản ngay trong app. |
| Hỏi đáp | **Câu hỏi thường gặp** / Xem thêm ở trang Hỏi đáp |
| Tải app | **Freeva sắp có trên iPhone và Android** / Khi app lên cửa hàng, hai nút này sẽ dẫn thẳng tới trang tải. |
| Footer | Sổ chi tiêu gọn cho người muốn rõ tiền mỗi tháng. |

Ba ý riêng tư giữ nguyên nội dung đã duyệt ở W1 (đều là tính năng có thật). Số liệu trong ô hero và chip là ví dụ minh hoạ giao diện, không phải số thống kê.

### Chuyển động

- Lúc tải: chữ hero hiện dần từ dưới (0,8s, lệch nhau 80ms); 5 ô bật vào lần lượt (scale 0,96 → 1); số 4.131.000 và 2.380.000 đếm lên khi ô vào màn hình; cột tuần mọc lên; vòng mục tiêu tự vẽ; vệt gạch dưới H1 chạy ra.
- Khi cuộn: các ô hero trôi lên với tốc độ khác nhau (CSS `animation-timeline: scroll()`; trình duyệt không hỗ trợ thì đứng yên, nội dung vẫn đủ). Các thẻ ở phần sau hiện dần khi vào màn hình (IntersectionObserver), lệch nhau 90ms.
- Dải chip chạy liên tục 48s/56s.
- Hover: ô và thẻ nổi bóng nhẹ hoặc viền đổi `blue.600`; nút nhích lên 2px.
- `prefers-reduced-motion: reduce`: tắt mọi chuyển động, nội dung hiện ngay, số không đếm.

### Màn nhỏ

- Dưới 900px: hero một cột, cụm ô thành lưới 2 cột (ô 1, 4, 5 rộng 2), tắt trôi khi cuộn; lưới tính năng một cột; khối riêng tư xếp dọc.
- Phải kiểm ở 375 và 390.

### Các trang khác

Điều khoản, Chính sách bảo mật, Hỏi đáp, Xoá tài khoản (5–5d), Xác nhận email, Đặt lại mật khẩu: dùng header, footer, font và màu mới; bố cục và chữ giữ nguyên. Không đổi logic, route, CSP.

## Ràng buộc

- AGENTS.md: màu chỉ lấy từ `packages/design-tokens`, không hex tự đặt trong UI.
- Trang tĩnh, không gọi API mới. Giữ CSP và header bảo mật hiện tại.
- Giữ route và anchor cũ (`/#features`, `/#privacy`, `/#download`) vì đã có link trỏ vào.
- Không thêm thư viện (chuyển động dùng CSS + một component client nhỏ).
- Test hiện có của `apps/web` vẫn qua; lint, build qua.

## Phần để người làm tự quyết (đã chọn sẵn, có thể đổi)

- **Token cho web**: `tokens.css` hiện chỉ xuất màu semantic, không xuất bảng primitive. Đề xuất cho `scripts/build.mjs` xuất thêm biến primitive (`--blue-600`, `--cyan-300`, `--violet-600`, `--ink-900`…), rồi `apps/web/src/app/globals.css` đặt alias `--web-*` từ đó. Không chép hex vào web.
- **Màu chữ đậm**: dùng ink token `#22283A` thay cho `#1F2544` của bản thử (gần như nhau, giữ một bộ màu).
- **Cấu trúc code**: mỗi phần một component trong `src/components/home/` (thay các file cũ `hero`, `marquee`, `quick`, `showcase`, `bento`, `privacy`, `faq`, `cta`); hai component client nhỏ `reveal.tsx` (thêm class khi vào màn hình) và `count-up.tsx`. CSS của trang chủ trong `globals.css` theo tiền tố lớp hiện có, hoặc file CSS riêng import ở `page.tsx`.
- **Dọn dẹp**: xoá `src/app/spike/` và các component trang chủ không còn dùng (`app-mock.tsx` nếu không còn chỗ nào dùng). Giữ `public/brand/freeva-logo-lockup.png`.
- **Canvas**: board `WebV2C` giữ ở mức hero + tính năng; không vẽ thêm phần còn lại trừ khi chủ dự án yêu cầu. (11/12: khối W1 trang 14 đã dựng lại từ trang thật; trang 15 đã gỡ.)
- **Tài liệu**: thêm mục "W1 v2" vào [W-website.md](../brand/patterns/W-website.md) (nguyên tắc mới cho web công khai thay dòng "theo token dự án, Inter"), thêm task `WA-P2-106` vào `tasks/phase-02.md`.

## Kiểm tra trước khi xong

- `pnpm --filter @freeva/web lint`, `test`, `build`; `node packages/design-tokens/scripts/check.mjs` nếu đổi token.
- Mở trang trên trình duyệt ở 1440 và 375: đủ 8 phần, hiệu ứng chạy, không chồng chữ, menu ☰ mở được, các anchor nhảy đúng chỗ.
- Bật reduced motion: không có gì chuyển động, không có gì bị ẩn.
- Tương phản: chữ trên `blue.600` và `violet.600` đạt 4.5:1; chữ ink trên `cyan.300` đạt.
- Các trang phụ vẫn chạy (xoá tài khoản, xác nhận email, đặt lại mật khẩu) với header/footer mới.
