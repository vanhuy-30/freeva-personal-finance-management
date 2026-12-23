# Nhóm A3 — Onboarding hai bước

Trạng thái: **làm lại 2026-12-23** (`MOB-P6-017`, owner duyệt trên canvas). Trước đó: bốn câu (`MOB-P6-005`, 2026-12-11), làm lại 2026-11-19 (`MOB-P6-004`), bản đầu `MOB-P3-012`.
Canvas: trang **06 · Onboarding và tài khoản**, khối A1. Spec chung: [design-system.md](../design-system.md).

## Nguyên tắc riêng cho nhóm này

- Chỉ hỏi điều làm app thay đổi ngay: **mục đích** (xếp Tổng quan) và **ngân sách tháng** (kèm tiền tệ). Không hỏi thu nhập, mục tiêu tài chính.
- Bước nào cũng "Thiết lập sau" được, bước 2 quay lại được. Thanh tiến độ 1/2, 2/2; "Tiếp tục" đen bên phải.
- Ví, mã PIN và các việc theo mục đích nhắc bằng thẻ việc kế tiếp trên Tổng quan, mỗi lần một việc.

```
Tạo tài khoản → (email: Xác thực email) → 1 Mục đích → 2 Tiền tệ và ngân sách → Hoàn tất → Tổng quan
```

## Các màn

| Board | Nội dung | Ghi chú |
|---|---|---|
| `ObGoals3` 1/2 | "Bạn muốn Freeva giúp gì cho mình?" · "Chọn một hoặc nhiều mục." Bốn thẻ: Chi tiêu và ngân sách · Tiết kiệm · Trả nợ · Tài sản và đầu tư | Mã `track`, `save`, `debt`, `assets` |
| `ObBudget` 2/2 | "Thiết lập loại tiền tệ và ngân sách tháng". Ô Tiền tệ, ô Ngân sách tháng, bốn mức chọn nhanh | Tiền tệ chọn sẵn theo múi giờ, vùng máy. "Tiếp tục" khoá khi ô trống |
| `ObBudgetCurrency` | Sheet "Tiền tệ", 22 loại: VND, USD, EUR, JPY, GBP, CNY, CHF, AUD, CAD, HKD, SGD, INR, KRW, SEK, MXN, NZD, NOK, TWD, BRL, ZAR, PLN, THB | Mỗi dòng: ô ký hiệu 32 · tên · mã · radio. Chạm là chọn. Cá nhân → Tiền tệ mặc định dùng cùng sheet |
| `ObDone` | Hình con đường lên đỉnh núi có cờ. "Hành trình tài chính của bạn bắt đầu từ đây!" Nút "Khám phá Freeva" | Vào thẳng Tổng quan |
| `ObHome` | Tổng quan khi chưa có ví: thẻ "Thêm ví để xem số dư" thế chỗ thẻ số dư; nút nhanh, khối tháng và Gần đây luôn hiện | Trống: "Giao dịch sẽ hiện ở đây" |
| `ObHomeBudget`, `BHomePin` | Đã có ví: thẻ việc kế tiếp nằm dưới thẻ tài sản ròng | Có "Để sau" (PIN) hoặc "Không có" (nợ, tài sản) khi bỏ qua được |
| `ObHomeSteps` | Sheet "Bắt đầu nào" với mọi bước, việc xong gạch ngang | Mở từ "Xem tất cả" |
| `MePurpose` | Sheet "Mục đích sử dụng" ở Cá nhân → Thiết lập tài chính: "Tổng quan sẽ xếp theo điều bạn chọn." Bốn thẻ, "Lưu" | Bỏ hết được |
| `DailyLogAsk` | Sau giao dịch đầu tiên, nếu đã chọn Chi tiêu và ngân sách: "Nhắc ghi chi mỗi tối". Ô Giờ nhắc 21:00. "Bật" · "Để sau" | Chỉ hỏi một lần |

## Mục đích xếp Tổng quan thế nào

| Mục đích | Nút nhanh lên trước | Ô lên trước |
|---|---|---|
| Chi tiêu và ngân sách | Ngân sách | (khối tháng luôn đầu) |
| Tiết kiệm | Mục tiêu | Mục tiêu |
| Trả nợ | Vay và nợ | Sắp phải trả, Thẻ tín dụng |
| Tài sản và đầu tư | Đầu tư | Đầu tư |

Ghi thu và Chuyển tiền luôn là hai nút đầu. Không chọn mục đích nào thì giữ thứ tự mặc định.

## Giữa khoảng thu nhập

- Khoảng có trần: (sàn + trần) / 2. "Dưới 5 triệu" → 2.500.000.
- Khoảng mở "Trên 40 triệu": sàn × 5/4 → 50.000.000.
- Tài khoản từ trước khi có khoảng: số cũ thành khoảng [x, x], giữa khoảng là x; Cá nhân hiện số đó.
- Dùng cho "% thu nhập" của mục tiêu, **chỉ khi cùng tiền tệ** (không quy đổi). Thu nhập khai báo giữ tiền tệ lúc khai; tài khoản có trước thay đổi này lấy tiền mặc định của tài khoản.

## Cá nhân → Thu nhập hàng tháng

Dòng hiện khoảng theo tiền tệ lúc khai ("10 – 20 triệu", "1.000 – 2.500 $") hoặc "Chưa đặt". Chạm mở sheet danh sách khoảng theo tiền tệ hiện tại của tài khoản (tiền không có mốc khoảng thì dòng không mở sheet); chạm một khoảng là lưu, "Không muốn chia sẻ" xoá thu nhập.

## A4 · Sau onboarding: đưa tài chính hiện có vào app (2026-12-16, `MOB-P6-009`)

Board: ObWallets, ObWalletsFilled (A1·8, 8b), ObImport (A1·9).

- **Ví của bạn**: tiêu đề "Thiết lập ví và tài khoản", bốn ô loại ví, danh sách ví đã thêm và "Tổng n ví" (khi cùng tiền tệ). "Xong" khoá đến khi có một ví.
- **Nhập dữ liệu cũ**: mời một lần sau "Xong" đầu tiên. Nguồn dữ liệu: Money Lover, Sổ thu chi MISA, Bảng tính/ghi chép khác. File cần có: CSV, tối đa số dòng theo server, mỗi dòng có ngày và số tiền, cột khác không bắt buộc, khoản đã có tự bỏ qua. "Bỏ qua" về Tổng quan.

