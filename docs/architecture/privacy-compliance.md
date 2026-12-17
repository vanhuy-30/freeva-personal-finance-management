# Privacy và tuân thủ (Việt Nam)

Thị trường đầu: VN. Căn cứ: Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 (hiệu lực 01/01/2026) và NĐ 356/2025/NĐ-CP (thay NĐ 13/2023); xử phạt theo NĐ 330/2026/NĐ-CP (từ 19/08/2026). Thông tin tài chính là dữ liệu nhạy cảm. Đây không phải tư vấn pháp lý; luật sư đối chiếu trước khi lên store.

## Data map (bản đầu)

| Loại | Ví dụ | Cơ sở | Retention (đề xuất, chưa chốt) |
|---|---|---|---|
| Tài khoản | email, tên | Hợp đồng | Đến khi xóa TK |
| Tài chính (nhạy cảm) | GD, số dư | Consent (phần bắt buộc) | Đến khi xóa TK |
| Thiết bị | device id, IP login | Hợp đồng (bảo mật tài khoản) | 30 ngày log |
| Hỗ trợ | nội dung góp ý | Consent khi gửi | 24 tháng hoặc đến khi xóa TK |
| Lịch sử đồng ý | mục, thời điểm, phiên bản | Chứng minh consent | Đến khi xóa TK |

## Quyền user

Xem, xuất (JSON/CSV máy đọc), sửa, xóa tài khoản, rút consent (Cá nhân → Quyền riêng tư, `BE-P6-005` / `MOB-P6-010`).

## Đồng ý

Một phần cần thiết (dữ liệu tài chính, chỉ thông báo, không có công tắc) và hai công tắc tùy chọn mặc định tắt: Gợi ý thông minh, Cải thiện app (báo lỗi Sentry). Rút phần cần thiết = "Ngừng cho phép xử lý dữ liệu": tài khoản và dữ liệu giữ nguyên nhưng bị khóa không dùng (không đồng bộ, không gợi ý, không thông báo, không tự ghi định kỳ) cho tới khi cho phép lại hoặc xóa tài khoản. Luật sư cần xác nhận việc lưu giữ trong thời gian tạm dừng. Tăng phiên bản đồng ý thì hiện lại màn đồng ý. Analytics hiện chỉ ghi cục bộ (`DebugAnalyticsService`), chưa gửi bên nào; nếu gửi thì phải xin consent riêng và cập nhật policy §3.2 và §10.

## Bên thứ ba (dự kiến)

Danh sách công khai (bản nháp): [privacy-policy.md](../legal/privacy-policy.md) §10. Không nhân bản bảng vendor ở đây.

Local P0: không có bên thứ ba production (compose self-host). Staging: Render + Vercel ([staging.md](../infrastructure/staging.md)) — không user thật. Crash staging dùng Sentry (`INF-P1-001`): tắt khi không có DSN, không gửi PII tài chính. Trước MVP production: không ràng buộc region (DECISIONS-OPEN #5, 2026-12-04) nên dữ liệu có thể ra nước ngoài, cần hồ sơ đánh giá tác động chuyển dữ liệu (CTIA) theo NĐ 356/2025 trước khi phát hành; vendor TBD tới Store; email OTP, store, analytics — nhà cung cấp cụ thể còn mở. Sau MVP không cam kết: push, AI, đối tác ngân hàng (P6, DPA), IAP (P7).

## Copy pháp lý

- [Điều khoản dịch vụ (nháp)](../legal/terms-of-service.md) — `PRD-P0-002`
- [Chính sách bảo mật (nháp)](../legal/privacy-policy.md) — `PRD-P0-002`

API xuất JSON và xóa tài khoản ngay: `BE-P1-010` ([account-privacy.md](account-privacy.md)). Mốc “+ 30 ngày” trong bảng trên vẫn là đề xuất, không phải thời hạn ứng dụng đang áp dụng.
