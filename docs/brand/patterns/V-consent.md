# Nhóm V — Quyền riêng tư và đồng ý

Trạng thái: **bản vẽ chờ owner duyệt lại 2026-12-16** (đã sửa theo góp ý đợt 1). Task: `BE-P6-005` / `MOB-P6-010` (chính sách đi kèm: `PRD-P6-010`).
Canvas: trang **12 · Cá nhân, dữ liệu, đồng bộ**, khối V (6 board, hàng y=8130) và dòng mới trên `MeHome`. Spec chung: [design-system.md](../design-system.md).

Căn cứ: Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 và NĐ 356/2025/NĐ-CP. Thông tin tài chính là dữ liệu nhạy cảm: phải thông báo là nhạy cảm, xin đồng ý rõ ràng và cụ thể (im lặng không phải đồng ý), cho rút lại bằng hình thức điện tử. Chữ trên màn khớp [privacy-policy.md](../../legal/privacy-policy.md) §3.

## Nguyên tắc riêng cho nhóm này

- Một phần **cần thiết** (chỉ thông báo, không công tắc) và hai công tắc **tùy chọn, mặc định tắt**. Không tick sẵn. Không dùng chữ "Bắt buộc" (nghe như ép đồng ý); chip ghi "Cần thiết".
- Mục nào nêu rõ dùng cho việc gì; câu pháp lý ngắn ở dưới đáy màn đồng ý.
- Rút lại phần cần thiết = **Ngừng cho phép xử lý dữ liệu**, không xóa tài khoản. Xóa tài khoản vẫn là hành động riêng (đỏ).
- Chữ ngắn: tiêu đề, một dòng phụ. Không nêu tên nhà cung cấp trên màn (tên nằm trong chính sách).
- Màn đồng ý và màn tạm dừng là cổng: không có nút quay lại.
- Công tắc ở Quyền riêng tư có hiệu lực ngay, không cần nút lưu (như nhóm G).

## Các màn

| # | Màn | Nội dung | Ghi chú |
|---|---|---|---|
| 1 | Dữ liệu cá nhân của bạn | Ô icon khiên, tiêu đề "Dữ liệu cá nhân của bạn", "Những dữ liệu được sử dụng". Thẻ **Dữ liệu tài chính** (chip "Cần thiết"): "Để ghi thu chi, tính số dư, ngân sách và báo cáo cho bạn. Không bán, không quảng cáo." Nhóm TÙY CHỌN: **Gợi ý thông minh** ("Nhớ cửa hàng, dự báo chi tiêu"), **Cải thiện app** ("Gửi báo lỗi ẩn danh"), cả hai tắt. "Đọc chính sách bảo mật". Đáy: "Theo Luật Bảo vệ dữ liệu cá nhân 2025 và Nghị định 356/2025/NĐ-CP", "Bạn có thể rút lại ở Cá nhân → Quyền riêng tư", nút "Đồng ý và tiếp tục", "Không đồng ý" | Hiện sau mở khoá, trước onboarding, cho người mới và người cũ một lần; hiện lại khi tăng phiên bản. "Đồng ý và tiếp tục" lưu cả ba mục trong một lần gọi |
| 2 | Chưa đồng ý (sheet) | "Chưa đồng ý?" · "Freeva cần dữ liệu tài chính của bạn để dùng được." · Xem lại (ink) · Đăng xuất · Xóa tài khoản (đỏ) | Nằm trên màn 1. "Xóa tài khoản" mở popup xoá có sẵn (có "Xuất dữ liệu trước") |
| 3 | Quyền riêng tư | Từ Cá nhân → DỮ LIỆU VÀ HỖ TRỢ. CHO PHÉP: Dữ liệu tài chính (chip Cần thiết, "Đã đồng ý 16/12/2026"), Gợi ý thông minh (công tắc), Cải thiện app (công tắc). DỮ LIỆU CỦA BẠN: Xuất dữ liệu, Chính sách bảo mật. Cuối màn, hai dòng chữ đỏ: **Ngừng cho phép xử lý dữ liệu** rồi "Xóa tài khoản" | Ngày là ngày đồng ý bản gần nhất, theo múi giờ hồ sơ |
| 4 | Quyền riêng tư · vừa tắt | Như màn 3, Gợi ý thông minh tắt; toast "Đã tắt Gợi ý thông minh" + "Xóa dữ liệu đã học" (mở Gợi ý tự động) | Toast tự mất sau vài giây; chỉ khi tắt Gợi ý thông minh |
| 5 | Ngừng cho phép xử lý dữ liệu (sheet) | "Ngừng cho phép xử lý dữ liệu?" · "Freeva sẽ không dùng dữ liệu của bạn nữa. Tài khoản và dữ liệu vẫn được giữ, bạn có thể cho phép lại vào lúc khác." · "Xuất dữ liệu trước" · Ngừng cho phép (ink) · Huỷ | Nằm trên màn 3 |
| 6 | Freeva đang tạm dừng | Icon tạm dừng, "Freeva đang tạm dừng", "Bạn đã ngừng cho phép xử lý dữ liệu. Dữ liệu của bạn vẫn được giữ nguyên." Nút: Cho phép lại (mở màn 1), Xuất dữ liệu, rồi Đăng xuất · Xóa tài khoản (đỏ) | Hiện thay mọi màn của app sau mở khoá, cho tới khi cho phép lại hoặc xóa tài khoản |

Cá nhân (`MeHome`): thêm dòng **Quyền riêng tư** (icon khiên) trên dòng pháp lý; dòng pháp lý đổi tên từ "Điều khoản và quyền riêng tư" thành **Điều khoản và chính sách**.

## Hành vi

- Bật/tắt gọi API ngay; lỗi mạng thì trả công tắc về giá trị cũ và báo "Chưa lưu được. Thử lại nhé." (không vẽ board riêng).
- Tắt **Gợi ý thông minh**: server dừng gợi ý, insight, dự báo ngay (cờ `autoSuggestEnabled`); dữ liệu đã học giữ đến khi người dùng xóa.
- Tắt **Cải thiện app**: app ngừng gửi báo lỗi trên máy ngay.
- **Ngừng cho phép xử lý dữ liệu**: ghi `core` = từ chối; đồng thời tắt hai mục tùy chọn. Server ngừng dùng dữ liệu tài chính: các API dữ liệu trả `403 CONSENT_WITHDRAWN` (trừ đồng ý, xuất dữ liệu, xóa tài khoản, đăng xuất, phiên); không gửi thông báo, xóa token push; việc nền (ghi định kỳ tự động, nhắc, cảnh báo) bỏ qua tài khoản này; không gửi email nhắc. Dữ liệu không bị xóa. Cho phép lại = đồng ý lại màn 1, mọi thứ chạy lại.
- Người dùng cũ không bấm đồng ý thì Gợi ý thông minh tắt (trước đây mặc định bật). Cần owner xác nhận khi duyệt.
- Chữ lớn 1.3× và màn 320 pt: nút ở đáy xếp dọc, dòng phụ rút gọn một dòng, chip không xuống dòng. Dark mode theo token, không board riêng.
- Còn để luật sư xác nhận: giữ dữ liệu khi đã ngừng cho phép (policy §3.3), thời hạn thực hiện yêu cầu rút lại theo luật.

## Phụ thuộc khi làm code

| Việc | Ghi chú |
|---|---|
| Lưu đồng ý | Bảng `UserConsent` chỉ ghi thêm; `GET /consents`, `PUT /consents`, `PUT /consents/{purpose}` (cả `core` với `granted=false`); lịch sử có trong xuất dữ liệu |
| Cổng | `required` khi chưa đồng ý đúng phiên bản; `paused` khi `core` đã rút. Mất mạng mà đã có trạng thái đủ trong cache thì không chặn |
| Khóa khi tạm dừng | Guard chung ở API dữ liệu và việc nền; xem `docs/architecture/consent.md` khi viết |
| Cải thiện app | Cờ trên máy (`AppPreferences`), mặc định tắt; điều khiển Sentry mobile. Analytics hiện chỉ ghi cục bộ nên chưa có gì để gửi |
| Copy l10n | Chuỗi vi/en cho cả sáu màn; đổi nhãn "Điều khoản và chính sách" |
