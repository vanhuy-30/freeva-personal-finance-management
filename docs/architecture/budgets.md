# Ngân sách tháng — BE-P2-E02 / MOB-P2-E02

Contract: [OpenAPI](../../packages/api-contracts/openapi.yaml) `/api/v1/budgets/current`. Module: [07-budgets](../product/modules/07-budgets.md).

## Mô hình

- **Mặc định** (`Budget`): một hàng / user. Áp cho mọi tháng tài chính **chưa** có override.
- **Theo tháng** (`BudgetMonth`): unique `(userId, periodFrom)` với `periodFrom`/`periodTo` = biên kỳ tháng (`resolvePeriod` month). Chỉ áp đúng tháng đó.
- `BudgetCategory` / `BudgetMonthCategory`: hạn mức theo danh mục (`expense` hoặc `both`, chưa lưu trữ). `PUT` thay cả tập.
- Tiền tệ = `User.defaultCurrencyCode` lúc lưu; đổi tiền tệ hồ sơ không quy đổi hạn mức.

```mermaid
flowchart TD
  get[GET on]
  monthRow[BudgetMonth periodFrom]
  defaultRow[Budget default]
  spent[Chi trong ky]
  get --> monthRow
  monthRow -->|co| out[Hieu luc isOverride true]
  monthRow -->|khong| defaultRow
  defaultRow -->|co| outDefault[Hieu luc isOverride false]
  defaultRow -->|khong| empty[budget null]
  spent --> out
  spent --> outDefault
```

## Đã chi

Tổng trị tuyệt đối các giao dịch `type=expense`, `deletedAt` null, cùng tiền tệ ngân sách, `occurredOn` trong kỳ tháng của `on` (mặc định hôm nay theo timezone). Thu và chuyển khoản không tính. Chi khác tiền tệ bỏ qua.

Dòng danh mục: chi đúng `categoryId` cộng chi của mọi danh mục con. Chi chưa phân loại chỉ vào tổng.

Khoản chi có `countsTowardBudget = false` (và hoàn tiền của nó) không tính vào đã chi.

## Nhịp chi và dự báo (MOB-P6-015)

Một nơi tính: `backend/api/src/modules/pace/domain/pace.ts`. `GET /budgets/current` (tháng hiện tại) và `GET /spending-forecast` trả `pace`; app chỉ hiển thị.

- Nhãn theo thứ tự: `short` (tiền trong ví + sắp nhận không đủ cho khoản phải trả và chi thường ngày đến hết tháng; 7 ngày đầu chỉ xét khoản phải trả vì trung bình ngày chưa đủ tin) → `over` (đã chi > ngân sách) → 7 ngày đầu chỉ `fast` khi đã dùng ≥ 80% → theo dự báo: `likely_over` > `pace.overPercent` (115), `fast` > `pace.fastPercent` (100), còn lại `on_track`. Nhãn dự báo đổi sau khi kết quả mới giữ 2 ngày (tính lại từ dữ liệu, không lưu).
- Dự báo chi = đã chi + chi thường ngày × ngày còn lại + khoản sắp trả có tính ngân sách. Chi thường ngày bỏ khoản định kỳ và khoản bất thường (`unusual.ts`; danh mục chưa có lịch sử: khoản lớn hơn tổng mọi khoản thường ngày còn lại, khi có ít nhất 3 khoản khác).
- User tắt Gợi ý tự động: không tính chi thường ngày, không đọc các tháng trước, `forecastBps`, `overPercent`, `topCategory` null; nhãn chỉ còn `short` (khoản phải trả vượt tiền trong ví) và `over`. Đã chi, còn lại, nên chi mỗi ngày và khoản sắp trả vẫn có.
- Số dư cuối tháng trừ mọi khoản ra khỏi ví (hóa đơn, thẻ, trả góp, vay), cộng khoản thu sắp về. Không có ví thì không nói gì về tiền.

## Mức và ngưỡng

So sánh bằng nhân chéo (`spent * 100` với `limit * 70` / `90`):

| Điều kiện | status |
|---|---|
| `< 70%` | `healthy` |
| `70–90%` | `warning` |
| `> 90%` và `≤ 100%` | `critical` |
| `> 100%` | `over` |

`percentBps` = `spent * 10000 / limit` (7000 = 70,00%). Ngưỡng cảnh báo mặc định `80, 100` (cấu hình `budget.defaultAlertThresholds`, BE-P5-001); user sửa tối đa `budget.maxAlertThresholds` (mặc định 4) số 1–100 tăng nghiêm (mobile: sheet chip theo `budget.alertThresholdOptions`, mặc định 70/80/90/100%, `MOB-P3-003`). API trả `crossedThresholds`. Hộp thư báo ở mọi mốc user đã chọn, kể cả dưới 80% (BE-P5-001; trước đó chỉ ≥80%) thuộc `BE-P2-E05`; push FCM `BE-P2-015`.

## API

Bearer session, `Cache-Control: no-store`, tiền là string integer.

- `GET /api/v1/budgets/current?on=&applyTo=` — bỏ `applyTo` (hoặc `month`): hiệu lực tháng của `on` (override nếu có). `applyTo=default`: chỉ template mặc định (để sửa «Mọi tháng»). `budget.applyTo` / `isOverride` cho biết nguồn.
- `PUT /api/v1/budgets/current` — `applyTo=default` (mặc định) cập nhật template; `applyTo=month` + `on` upsert override tháng đó. `version` theo đúng hàng đang sửa.
- `DELETE /api/v1/budgets/current?applyTo=&on=&version=` — `default` xóa template; `month` + `on` bỏ override (tháng lại dùng mặc định nếu còn).

Có trong `GET /account/export` (`budget`, `budgetMonths`) và xóa theo user. Không log hạn mức / đã chi.

## Mobile

Feature `lib/features/budgets/`. Màn `/budgets` (tuỳ chọn `?on=`) từ Cài đặt và Báo cáo (kỳ Tháng). Chọn **Mọi tháng** / **Tháng này**. Tổng quan dùng hiệu lực tháng hiện tại. Draft onboarding `PUT` template mặc định.

Mỗi danh mục có hạn mức hiện thanh đã dùng, "Đã dùng N%" và "Còn …" / "Vượt …" (`MOB-P6-019`), vàng từ 80%, đỏ khi vượt, cùng màu với Chi tiêu tháng. Hạn mức đang sửa tính theo số mới; danh mục vừa thêm chưa lưu thì chưa có số đã chi. Ở "Mọi tháng", tháng này đang có hạn mức riêng thì không hiện.
