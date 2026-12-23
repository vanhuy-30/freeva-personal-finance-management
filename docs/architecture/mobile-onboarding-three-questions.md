# Onboarding hai bước trên app — MOB-P6-017 (thay bốn câu của MOB-P3-012, MOB-P6-004, MOB-P6-005)

Sau khi xác nhận email, app hỏi hai bước, bước nào cũng "Thiết lập sau" được, rồi tới màn Hoàn tất và vào Tổng quan. Câu trả lời quyết định thứ tự nút và ô trên Tổng quan. Contract: `PATCH /profile/onboarding`, `PUT /budgets/current`, xem [mobile-profile.md](mobile-profile.md). Thiết kế: [patterns/A3-onboarding-three-questions.md](../brand/patterns/A3-onboarding-three-questions.md), các board `ObGoals3`, `ObBudget`, `ObBudgetCurrency`, `ObDone`, `ObHome`, `ObHomeBudget`, `ObHomeSteps`, `BHomePin`, `MePurpose`, `DailyLogAsk`.

## Hành vi

- **1/2 Mục đích sử dụng:** bốn thẻ, chọn bao nhiêu cũng được: `track`, `save`, `debt`, `assets`. Gửi theo thứ tự trên board, không chờ. Tài khoản cũ: `budget` đọc thành `track`, bỏ `habits` (`OnboardingGoal.fromCodes`); server vẫn nhận hai mã này cho bản app cũ.
- **2/2 Tiền tệ và ngân sách tháng:**
  - **Tiền tệ chọn sẵn** (`localCurrency`): múi giờ máy → vùng máy → mặc định server, chỉ lấy trong danh mục server. Không dùng GPS hay IP. Đổi tiền thì xoá số đã nhập và đổi mức chọn nhanh.
  - **Mức chọn nhanh:** `onboarding.budgetOptions…` theo tiền tệ (VND 5 / 10 / 15 / 20 triệu); server không gửi thì ẩn hàng này. Bàn phím và định dạng số theo `minorDigits` của tiền tệ.
  - **"Tiếp tục":** khoá khi ô trống. Lưu tiền tệ xong mới `PUT /budgets/current` (server lấy tiền tệ của tài khoản khi lưu ngân sách). Lỗi thì toast, ở lại màn, giữ số đã nhập; `BUDGET_CONFLICT` thì đọc bản hiện có rồi gửi lại kèm `version`.
  - **"Thiết lập sau":** lưu tiền tệ đang hiện, không tạo ngân sách.
- **Quay lại:** bước 2 có nút quay lại; back hệ thống cũng về bước 1, giữ lựa chọn.
- **Hoàn tất:** hình vẽ bằng `CustomPainter` (`JourneyIllustration`). "Khám phá Freeva" gọi `finishSetup` và mở app; không qua PIN. Cờ `onboardingCompleted` bật khi tới màn này.
- **Thẻ việc kế tiếp** (`NextStepCard`, `FirstRunChecklist`): mỗi lần một việc, theo thứ tự thêm ví → ghi khoản chi → đặt ngân sách (`track`) → khoản nợ (`debt`) → tài sản (`assets`) → mục tiêu (`save`) → PIN. "Xem tất cả" mở sheet các bước. Chưa có ví thì thẻ thế chỗ thẻ số dư; có ví thì nằm dưới thẻ tài sản ròng. ✕ ẩn hẳn.
- **Thứ tự trên Tổng quan** (`overview_order.dart`): Ghi thu, Chuyển tiền cố định; tiếp theo là nút của mục đích đã chọn, rồi các nút còn lại. Ô nhỏ của mục đích đã chọn lên trước, khối tháng luôn đầu. Không chọn gì thì theo thứ tự mặc định.
- **Mời bật nhắc ghi chi:** đã chọn `track`, có ít nhất một giao dịch, cờ `dailyLogAsked` chưa bật.
- **Cá nhân → Thiết lập tài chính** (`/me/money`): Mục đích sử dụng (sheet bốn thẻ, "Lưu" gửi `goals`, bỏ hết được), Thu nhập hàng tháng (khoảng theo tiền của tài khoản, chạm là lưu, "Không muốn chia sẻ" để xoá; tiền không có mốc thì dòng không mở sheet), Tiền tệ mặc định (cùng danh sách với bước 2), Tháng tính từ.

## Dữ liệu cũ trên máy

`pendingGoal` và `budgetAsked` không còn dùng nhưng vẫn nằm trong `_preferenceKeys`: gặp khoá lạ là toàn bộ cài đặt trên máy bị từ chối.

## Test

- Unit: `local_currency_test`, `onboarding_goal_test`, `onboarding_view_model_test`, `overview_order_test`, `first_run_checklist_test`, `settings_test`.
- Widget: `auth_gate_test`, `auth_entry_widget_test` (đi hết luồng, quay lại, 320 pt ở chữ 1.3×), `home_widget_test`, `me_widget_test`.
- Golden: `a1_a3_goals`, `a1_a3_budget`, `a1_a3_budget_currency`, `overview_firstRun`, `overview_firstRunWallets`, `overview_pin`, `first_run_steps`, `g1_purpose`. Đối chiếu board: `apps/mobile/tool/design_compare`.
