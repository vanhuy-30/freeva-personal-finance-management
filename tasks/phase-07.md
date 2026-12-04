# Phase 7 — epic

[phase-07.md](../docs/product/phases/phase-07.md). Không thuộc product v1.

### BE-P7-E01 / MOB-P7-E01 — Subscription và entitlement (module 23)
- Status: todo
- Module: 23
- Gate: post-v1
- Depends: BE-P5-E04, BE-P5-E08
- DoD: Free gồm ghi thu chi, ví, danh mục, ngân sách cơ bản, báo cáo cơ bản. Premium gồm insight, chat, OCR, báo cáo mở rộng, forecast, what-if, mục tiêu nâng cao và định kỳ không giới hạn. Hết hạn hoặc hạ cấp không xóa dữ liệu và không khóa xem sổ cũ. Entitlement giống nhau trên các thiết bị. Khôi phục giao dịch mua. Paywall không chặn tạo ví, ghi giao dịch, xem số dư, xuất hoặc xóa tài khoản.
- Note: 2026-11-18 đề xuất chia gói, chưa chốt:
  - Free: ghi thu, chi, chuyển ví; ví, danh mục, nhãn không giới hạn; gợi ý danh mục khi ghi; ngân sách tháng (tổng và theo danh mục); báo cáo tháng này và theo danh mục; lịch; tối đa 2 mục tiêu; tối đa 3 quy tắc định kỳ; vay, nợ, trả góp thẻ; nhắc ghi chi; PIN và sinh trắc; nhập CSV từ app khác; xuất và xóa dữ liệu.
  - Premium: điều đáng chú ý; dự báo chi và ngày đạt mục tiêu; ngân sách chỉnh riêng từng tháng; báo cáo mở rộng (so sánh nhiều tháng, xu hướng, tài sản ròng theo thời gian); mục tiêu và định kỳ không giới hạn; đầu tư và tài sản ròng; sau này AI, OCR, kết nối ngân hàng, gia đình.
  - Giới hạn chỉ chặn tạo mới; hạ cấp vẫn xem và sửa được thứ đã có.
  - Thời điểm đề xuất: v1 ra miễn phí, chưa làm IAP; bật Premium khi có tính năng tốn chi phí (AI, kết nối ngân hàng) và đã có số liệu dùng thật.

### WA-P7-E01 / BE-P7-E02 — Admin vận hành (module 26)
- Status: done
- Module: 26
- Gate: post-v1
- Depends: WA-P0-002, INF-P1-001
- DoD: số user, user hoạt động, user mới, số giao dịch, số request AI, số request OCR, tỷ lệ crash. Tra cứu tài khoản theo trạng thái, khóa, xóa, gói. Màn hình mặc định không có số dư, giao dịch hay ghi chú. Mở dữ liệu tài chính để hỗ trợ là quyền riêng, có audit, tắt mặc định.
- Note: 2026-11-11 thêm: nội dung FAQ và điều khoản/chính sách bảo mật (đang viết trong app) chuyển lên server, sửa trên web admin, dùng cơ chế cấu hình của `BE-P5-E08`.
- Note: 2026-12-04 chủ dự án chốt chia 4 PR: (1) Nhật ký đọc được + chống sửa/xoá, Người dùng: khoá/mở khoá, đăng xuất mọi thiết bị, tra cứu gần đây, trạng thái xác nhận email; (2) Góp ý; (3) Tổng quan, số đếm từ DB; (4) Nội dung. Bỏ thẻ tỷ lệ lỗi Sentry. Ngoài phạm vi: số request AI/OCR, tra cứu theo gói, quyền mở dữ liệu tài chính. PR 1–4: #164–#167. Done theo phạm vi 4 PR đã chốt; các mục DoD ngoài phạm vi (AI/OCR, tra theo gói, quyền mở dữ liệu tài chính) để task sau. PR 2 (Góp ý): chỉ một trạng thái "Đã xử lý", bỏ dòng Thiết bị, email chỉ hiện khi người dùng muốn được trả lời. PR 3 (Tổng quan): 3 thẻ số (không có thẻ Sentry), hoạt động = có phiên dùng trong 30 ngày. PR 4 (Nội dung): văn bản pháp lý giữ trong `docs/legal`, admin chỉ xem; Hỏi đáp tiếng Việt + tiếng Anh (thiếu tiếng Anh thì dùng tiếng Việt), một danh sách cho app, trang Hỏi đáp và trang chủ web, mỗi câu chọn nơi hiện; app hiện bản tải gần nhất, chưa tải thì dùng 6 câu có sẵn. Dùng bảng `FaqItem` riêng thay cho cơ chế cấu hình `BE-P5-E08` (cần nháp, thứ tự, hai ngôn ngữ), thay ghi chú 2026-11-11.

### BE-P7-E03 / WA-P7-E04 — Tài khoản đăng nhập cho web admin (module 26)
- Status: done
- Module: 26
- Gate: should
- Depends: WA-P0-002, WA-P2-105, WA-P7-E01
- DoD: một tài khoản email + mật khẩu cho một người, bỏ `STAFF_AUTH_TOKEN` dùng chung và `STAFF_ACTOR_ID`. Tạo / đổi mật khẩu bằng script. Phiên có hạn, đăng xuất là phiên hết dùng được. Nhật ký ghi đúng tài khoản. Đăng nhập sai nhiều lần bị chặn. Cập nhật security.md và threat model.
- Note: 2026-12-04 thêm theo kế hoạch website (đợt 6: "trước production thay token chung"). Phải xong trước khi dùng web admin trên production. Cần chủ dự án chốt cách đăng nhập (email + mật khẩu + 2FA, hay SSO) và danh sách vai trò. `WA-P7-E03` để dành cho web app (đợt 7). 2026-12-04 chủ dự án chốt: chỉ cần một tài khoản cho một người, đăng nhập email + mật khẩu. Không vai trò, không trang quản lý nhân viên, không 2FA; thêm người hoặc 2FA là task sau nếu cần. Done qua #169 (merge 2026-12-04).

### WA-P7-E02 / MOB-P7-E02 — Support mở rộng (module 25)
- Status: todo
- Module: 25
- Gate: post-v1
- Depends: WA-P7-E01
- DoD: hàng đợi hỗ trợ có vai trò, SLA và audit. Nhân viên không xem dữ liệu tài chính trừ khi quyền ở `WA-P7-E01` được bật cho ca đó.
- Note: 2026-11-18 chủ dự án chốt: tùy chọn, hoãn. Chỉ cần khi có đội hỗ trợ nhiều người; hiện góp ý trong app (`POST /feedback`) và trả lời qua email là đủ.
