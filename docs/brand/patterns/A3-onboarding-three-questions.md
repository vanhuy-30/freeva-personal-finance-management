# Nhóm A3 — Onboarding bốn câu

Trạng thái: **thêm câu Tiền tệ 2026-12-11** (`BE-P6-003` / `MOB-P6-005`, canvas bản 296–302). Làm lại 2026-11-19 (`BE-P6-002` / `MOB-P6-004`), owner duyệt trên canvas bản 184–190. Bản đầu: `DS-P3-012` / `MOB-P3-012` (2026-11-03). Thay các màn Mục tiêu, Thói quen, Ngân sách tháng của [A-onboarding-auth.md](A-onboarding-auth.md).
Canvas: trang **06 · Onboarding và tài khoản**, khối A1. Spec chung: [design-system.md](../design-system.md).

## Nguyên tắc riêng cho nhóm này

- Sau khi tạo tài khoản chỉ hỏi **bốn câu**, câu nào cũng "Để sau" được, rồi tới màn **Hoàn tất** và vào app.
- **Ví, mã PIN và ngân sách tháng làm trong app**, không còn trong onboarding: checklist "Bắt đầu nào" nhắc thêm ví và khoá app; ngân sách hỏi bằng sheet khi vào trang chính lần đầu.
- Thanh tiến độ 1/4 … 4/4; nút "Tiếp tục" đen bên phải, "Để sau" bên trái.
- Thu nhập chỉ hỏi theo **khoảng**, không bắt nhập số. Lưu khoảng là **thu nhập khai báo**, tách hẳn với thu nhập thực tế tính từ giao dịch.

```
Tạo tài khoản → (email: Xác thực email) → 1 Mục tiêu sử dụng → 2 Tiền tệ → 3 Thu nhập
→ 4 Mục tiêu tài chính → 5 Hoàn tất → Trang chính lần đầu (+ sheet 6 Đặt ngân sách) → … sheet 7 Nhắc ghi chi
```

## Các màn

| # | Màn | Nội dung | Ghi chú |
|---|---|---|---|
| 1 | Mục tiêu sử dụng | "Bạn muốn Freeva giúp gì cho mình?" · "Mỗi người có một cách quản lý tài chính riêng. Hãy cho chúng tôi biết điều bạn quan tâm nhất." Dòng nhỏ "Bạn có thể chọn nhiều đáp án". Sáu thẻ một dòng (icon 36, dấu tích tròn): Quản lý thu nhập và chi tiêu · Kiểm soát ngân sách · Tiết kiệm tiền · Quản lý các khoản nợ · Theo dõi tài sản · Cải thiện thói quen tài chính | Chọn bao nhiêu cũng được (server `onboarding.maxGoals`, mặc định 6). Mã: `track`, `budget`, `save`, `debt`, `assets`, `habits`. `track` → mời bật nhắc (màn 6); `save` → khối mục tiêu trên Tổng quan |
| 2 | Tiền tệ | "Thiết lập loại tiền tệ mặc định cho bạn" · "Số dư, ngân sách và mục tiêu sẽ hiện theo tiền tệ này. Bạn có thể đổi lại trong Cá nhân." Danh sách radio trong một thẻ, mỗi dòng: ô ký hiệu 32 · tên tiếng Việt · mã xám · radio. Thứ tự server: Đồng Việt Nam ₫ · Đô la Mỹ $ · Euro € · Yên Nhật ¥ · Won Hàn Quốc ₩ · Nhân dân tệ CN¥ · Đô la Singapore S$ · Baht Thái ฿ | Chọn sẵn tiền tệ đang có (mặc định server, VND). "Tiếp tục" gửi `currencyCode` khi khác tiền đang lưu; "Để sau" giữ tiền đang có. Đổi tiền sau khi đã chọn khoảng thu nhập hay nhập số tiền thì hai cái đó bị xoá. Tiền tệ không có mốc khoảng thì bỏ qua câu 3 |
| 3 | Thu nhập | "Thu nhập hàng tháng của bạn là bao nhiêu?" · "Thông tin này giúp Freeva đưa ra những gợi ý ngân sách và kế hoạch tài chính phù hợp hơn với bạn." Danh sách radio trong một thẻ: Dưới 5 triệu · 5 – 10 triệu · 10 – 20 triệu · 20 – 40 triệu · Trên 40 triệu · Không muốn chia sẻ. Trên nút: ổ khoá + "Thông tin của bạn được bảo mật và chỉ sử dụng để cá nhân hóa trải nghiệm." | Khoảng theo tiền đã chọn ở câu 2. Mốc chia: server `onboarding.incomeBands` + mã (`onboarding.incomeBandsVnd` 5 / 10 / 20 / 40 triệu, `…Usd` 1.000 / 2.500 / 5.000 / 10.000 …). VND hiện "triệu"; tiền khác hiện số đủ và ký hiệu ở cuối: "Dưới 1.000 $", "1.000 – 2.500 $", "Trên 10.000 $". Lưu `declaredIncome {minMinor, maxMinor}` kèm `currencyCode`; "Không muốn chia sẻ" không gửi gì |
| 4 | Mục tiêu tài chính | "Bạn đang hướng đến mục tiêu tài chính nào?" · "Những mục tiêu nhỏ hôm nay sẽ tạo nên sự khác biệt lớn trong tương lai. Hãy chọn điều bạn muốn đạt được." Chip có icon: Quỹ khẩn cấp, Mua nhà, Mua xe, Du lịch, Học tập, Đám cưới, Nghỉ hưu, Con cái, Kinh doanh, Sức khỏe, Khác. Hai ô "Số tiền" (ký hiệu tiền tệ xám ở cuối ô) + "Thời hạn" | Số tiền theo tiền đã chọn ở câu 2. Không còn thẻ "Mỗi tháng cần để dành". **4b Khác:** thêm ô "Tên mục tiêu" ngay dưới chip, bắt buộc khi chọn Khác. Mục tiêu tạo thật khi có ví |
| 5 | Hoàn tất | Hình con đường chấm lên đỉnh núi có cờ, ba đồng xu, mặt trời, sao nhỏ. "Hành trình tài chính của bạn bắt đầu từ đây!" · "Freeva đã sẵn sàng đồng hành cùng bạn trên hành trình quản lý tiền bạc thông minh và đạt được những mục tiêu tài chính." Nút "Khám phá Freeva" | Vào thẳng Tổng quan, không qua PIN |
| 6 | Đặt ngân sách tháng (sheet trên Tổng quan) | Lần đầu vào trang chính khi chưa có ngân sách: icon biểu đồ tròn, "Đặt ngân sách tháng 11". Ô "Mức chi tối đa" (₫ ở cuối ô), dưới ô "Gợi ý theo thu nhập bạn chọn." "Đặt ngân sách" · "Để sau" | Chỉ hỏi một lần. Số gợi ý = giữa khoảng thu nhập × (100 − `onboarding.savingsSharePercent`)%, ví dụ 10–20 triệu → 12.000.000. Không chia sẻ thu nhập, hoặc thu nhập khai báo theo tiền khác tiền của tài khoản, thì ô trống, không có dòng gợi ý |
| 7 | Mời bật nhắc ghi chi (sheet trên Tổng quan) | Sau giao dịch đầu tiên, nếu đã chọn "Quản lý thu nhập và chi tiêu": icon chuông, "Nhắc ghi chi mỗi tối". Ô Giờ nhắc 21:00. "Bật" · "Để sau" | Chỉ hỏi một lần, không cùng lúc với màn 6 |

**Trang chính lần đầu (A1.7):** "Tổng số dư" 0 ₫ (chưa có ví thì không ghi "· 0 ví"). Checklist "Bắt đầu nào 0/3": Thêm ví đầu tiên (nút "Thêm ví", mở màn Thêm ví) · Ghi khoản chi đầu tiên (mũi tên; có ví rồi thì thành nút "Ghi ngay") · Khoá app bằng PIN (khi chưa có PIN; nút "Để sau" đánh dấu bước này xong và không nhắc lại, vẫn đặt được ở Bảo mật). Thẻ chỉ ẩn khi xong mọi bước, hoặc khi bấm ✕ ở góc thẻ (ẩn hẳn). Ngân sách không nằm trong checklist (đã có sheet riêng).

## Giữa khoảng thu nhập

- Khoảng có trần: (sàn + trần) / 2. "Dưới 5 triệu" → 2.500.000.
- Khoảng mở "Trên 40 triệu": sàn × 5/4 → 50.000.000.
- Tài khoản từ trước khi có khoảng: số cũ thành khoảng [x, x], giữa khoảng là x; Cá nhân hiện số đó.
- Dùng cho: số gợi ý ở màn 6 và "% thu nhập" của mục tiêu, **chỉ khi cùng tiền tệ** (không quy đổi). Thu nhập khai báo giữ tiền tệ lúc khai; tài khoản có trước thay đổi này lấy tiền mặc định của tài khoản.

## Cá nhân → Thu nhập hàng tháng

Dòng hiện khoảng theo tiền tệ lúc khai ("10 – 20 triệu", "1.000 – 2.500 $") hoặc "Chưa đặt". Chạm mở sheet cùng danh sách khoảng như màn 3, theo tiền tệ hiện tại của tài khoản (tiền không có mốc khoảng thì dòng không mở sheet); chạm một khoảng là lưu, "Không muốn chia sẻ" xoá thu nhập.

## Cá nhân → Tiền tệ mặc định

Sheet dùng cùng danh sách với màn 2 (ô ký hiệu · tên · mã · radio), theo thứ tự server. Chạm một dòng là lưu.

## A4 · Sau onboarding: đưa tài chính hiện có vào app (2026-12-16, `MOB-P6-009`)

Board: ObHome, ObHomeBudget (A1·7, 7b), ObWallets, ObWalletsFilled (A1·8, 8b), ObImport (A1·9).

- **Bắt đầu nào n/tổng**: Thêm các ví của bạn → Ghi khoản chi đầu tiên → các dòng theo mục tiêu đã chọn → Khoá app bằng PIN. Trả nợ: "Ghi khoản nợ đang có" (Không có). Theo dõi tài sản: "Thêm tài sản đang có" (Không có). Kiểm soát ngân sách: "Đặt ngân sách tháng". Tiết kiệm: "Đặt mục tiêu tiết kiệm". Xong khi có dữ liệu thật hoặc bấm "Không có".
- **Sheet ngân sách** chỉ tự mở cho người chọn Kiểm soát ngân sách; người khác đặt từ trang Ngân sách.
- **Ví của bạn**: tiêu đề "Thiết lập ví và tài khoản", bốn ô loại ví, danh sách ví đã thêm và "Tổng n ví" (khi cùng tiền tệ). "Xong" khoá đến khi có một ví.
- **Nhập dữ liệu cũ**: mời một lần sau "Xong" đầu tiên. Nguồn dữ liệu: Money Lover, Sổ thu chi MISA, Bảng tính/ghi chép khác. File cần có: CSV, tối đa số dòng theo server, mỗi dòng có ngày và số tiền, cột khác không bắt buộc, khoản đã có tự bỏ qua. "Bỏ qua" về Tổng quan.

