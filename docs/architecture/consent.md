# Đồng ý xử lý dữ liệu (BE-P6-005)

Căn cứ: Luật 91/2025/QH15, NĐ 356/2025/NĐ-CP. Chữ trên màn và chính sách: [privacy-policy](../legal/privacy-policy.md) §3. Thiết kế: [V-consent](../brand/patterns/V-consent.md). Contract: [OpenAPI](../../packages/api-contracts/openapi.yaml) `/api/v1/consents`.

## Mục đích

| Mục đích | Là gì | Công tắc |
|---|---|---|
| `core` | Dữ liệu tài chính, cần để app chạy | Không. Chỉ đồng ý lần đầu và rút cả khối |
| `auto_suggest` | Gợi ý thông minh | Có. Đồng bộ `User.autoSuggestEnabled` trong cùng transaction |
| `diagnostics` | Cải thiện app (báo lỗi ẩn danh) | Có. App đọc trạng thái này để bật/tắt Sentry trên máy |

## Lưu trữ

`UserConsent` chỉ ghi thêm: `purpose`, `granted`, `version`, `source` (`first` | `settings` | `reconsent`), `createdAt`. Dòng mới nhất theo mục đích là câu trả lời hiện tại. Xóa tài khoản xóa theo (cascade). Lịch sử có trong `GET /account/export`. Không lưu IP hay thiết bị.

`CONSENT_VERSION` (`domain/consent.ts`) đổi khi chữ đồng ý đổi. Khác phiên bản đã đồng ý thì `status = required` và app hiện lại màn đồng ý. Máy chủ không chặn API khi chỉ ở trạng thái `required`: cổng nằm ở app.

## Ngừng cho phép (`PUT /consents/core {granted:false}`)

Trong một transaction (khóa hàng `User`): ghi `core=false` và các mục tùy chọn đang bật thành `false`; đặt `User.consentPausedAt`; tắt `autoSuggestEnabled`; xóa token push. Dữ liệu tài chính giữ nguyên.

Khi `consentPausedAt` khác null:
- `AuthGuard` trả `403 CONSENT_WITHDRAWN` cho mọi route cần đăng nhập, trừ route gắn `@AllowWhenPaused()`: consents, account (xuất, xóa), auth và sessions, app-config, `DELETE push-tokens`.
- Worker ghi định kỳ, worker thông báo và gửi push bỏ qua tài khoản này.
- Cho phép lại = `PUT /consents` (xóa `consentPausedAt`, ghi `reconsent`).

Thời gian giữ dữ liệu khi đang tạm dừng: tối đa 12 tháng kể từ `consentPausedAt` (chính sách §3.3 và §7), sau đó xóa như xóa tài khoản. Luật sư cần xác nhận mức này.

`PausedAccountService` (`modules/account/paused-account.service.ts`) chạy mỗi giờ qua `PausedAccountWorker`:
1. Tạm dừng từ 11 tháng trở lên và chưa báo: gửi một email (không có link, theo `User.locale`), rồi ghi `User.pausedWarnedAt`. Email lỗi thì không ghi, lần sau thử lại.
2. Tạm dừng quá 12 tháng **và** đã báo ít nhất 30 ngày: xóa như người dùng tự xóa (`AccountService.remove`, gồm thu hồi token OAuth).
Không có email thì không xóa. `PUT /consents` (cho phép lại) xóa cả `consentPausedAt` lẫn `pausedWarnedAt`.

## Ngoài phạm vi

Chuyển lịch sử đồng ý của tài khoản cũ (chưa có bản ghi nào = `required`), hồ sơ DPIA/CTIA, báo vi phạm 72 giờ.
