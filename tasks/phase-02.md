# Phase 2 — epic

**Closed** 2026-10-30 — 21/21 done. Biên bản: [STATUS](../docs/project-state/STATUS.md).

Điều kiện hoàn thành: [phase-02.md](../docs/product/phases/phase-02.md). Phase 1 gate sổ cái **closed** 2026-10-21 — được băm ticket triển khai khi làm epic. `Gate: v1` vẫn là điều kiện product v1.

### DS-P2-001 — Design system v2: spec và token
- Status: done
- Module: —
- Gate: post-v1
- Depends: DS-P0-001
- DoD: [design-system.md](../docs/brand/design-system.md) chốt nguyên tắc, foundations, components, trạng thái, patterns, guidelines. `tokens.json` có ba tầng primitive → semantic (light/dark) → component cùng typography, space, radius, size, elevation, motion. Key `color.*` giữ nguyên ([ADR 012](../docs/architecture/adr/012-design-tokens-v2.md)). `tokens.css` sinh bằng script; `pnpm check` trong `packages/design-tokens` xanh (tương phản AA cả hai mode).

### DS-P2-002 — Flutter theme và component nền
- Status: done
- Module: —
- Gate: post-v1
- Depends: DS-P2-001
- DoD: sinh Dart từ `tokens.json` (không chép tay hex). `AppTheme` light/dark dùng semantic token và `ThemeExtension`. Inter đóng gói trong app. Thêm `lucide_icons_flutter` 4.0.1 và thay các `Icons.*`. Component trong `lib/core/widgets/`: nút, trường nhập, bàn phím số tiền, chip, segmented, bottom nav, thanh trên, sheet, thẻ, dòng giao dịch, toast, banner, hộp thoại, trạng thái trống có animation tự vẽ, skeleton. Đủ 6 trạng thái. Trang gallery chỉ ở debug và golden test light/dark.

### DS-P2-003 — Refactor màn hình Phase 1 theo design system
- Status: done
- Module: —
- Gate: post-v1
- Depends: DS-P2-002
- DoD: Tổng quan theo [B-overview.md](../docs/brand/patterns/B-overview.md) (đủ 8 trạng thái; ẩn số dư chỉ ẩn số dư); Ví theo [D-wallets.md](../docs/brand/patterns/D-wallets.md); Danh mục theo [E-categories.md](../docs/brand/patterns/E-categories.md) (màu và biểu tượng mới cần task BE riêng); Báo cáo theo [F-reports.md](../docs/brand/patterns/F-reports.md) (chuỗi xu hướng, kỳ năm cần task BE riêng; khối ngân sách theo `BE-P2-E02`); Cá nhân/Cài đặt theo [G-profile-settings.md](../docs/brand/patterns/G-profile-settings.md) (trường hồ sơ mới, đổi email/mật khẩu, liên kết, xoá tài khoản, API góp ý cần task BE riêng); Đồng bộ theo [H-sync.md](../docs/brand/patterns/H-sync.md) (giữ bản trên máy và mã lý do lỗi cần task BE riêng). Bottom nav chỉ ở màn gốc của tab. Theo thứ tự Tổng quan → Ghi giao dịch → Danh sách giao dịch → Ví → Báo cáo → Cá nhân/Cài đặt/Giới thiệu/Đăng nhập/Khoá. Chỉ đổi View và widget, không đổi ViewModel/use case. Mỗi màn một PR. Không còn hex rời hay `Icons.*` trong `lib/features`. Đo lại ghi chi < 10 giây (QA-P1-001). Chạy được ở màn 320 pt và cỡ chữ 1.3×.
- Note: B/D/E/F/G/H xong theo [design-progress.md](../docs/brand/design-progress.md). C thuộc `DS-P2-005`; A thuộc `DS-P2-004`. Phần còn lại: ngân sách `BE-P2-E02`, thông báo đẩy `BE-P2-E05`, xoá tài khoản `MOB-P2-011`, mục tiêu/đổi email ở `DS-P2-004`; nút Cập nhật/Sửa sync và vài lệch canvas ghi trong pattern sau `DS-P2-006`.

### DS-P2-004 — Onboarding và tài khoản theo thiết kế nhóm A
- Status: done
- Module: 1, 24
- Gate: post-v1
- Depends: DS-P2-002
- DoD: luồng và màn theo [A-onboarding-auth.md](../docs/brand/patterns/A-onboarding-auth.md): Welcome → Mục tiêu (tối đa 2) → Thói quen → Ngân sách (ẩn hoặc lưu tạm nếu chưa có `BE-P2-E02`) → Tạo tài khoản → Thiết lập tài chính (không bắt buộc) → Trang chính có checklist. Đăng nhập email + mật khẩu một màn. PIN không chặn đường vào app. Deep link xác nhận email / đặt lại mật khẩu và Google/Apple mobile tách task BE/MOB riêng khi làm.
- Tiến độ: A1 xong 2026-10-23 (đăng nhập, đăng ký + `termsAccepted`, xác nhận email, quên/đặt lại mật khẩu, PIN tuỳ chọn, Mở khoá). A2a xong 2026-10-23 (Welcome, Tạo tài khoản Freeva, Mục tiêu, Thói quen, Ngân sách lưu trên máy; `PATCH /profile/onboarding`; màn giới thiệu cũ bị bỏ). A2b xong 2026-10-23 (Thiết lập tài chính, checklist "Bắt đầu nào", tên ở màn Mở khoá). Câu trả lời và số ngân sách đầu gắn với tài khoản, kể cả export: `BE-P2-012` (done 2026-10-30). Ngân sách đã nối `BE-P2-E02` (2026-10-29): `PUT /budgets/current` khi chưa có ngân sách, không thì giữ `budgetDraftMinor`. Mục tiêu chỉ đổi thứ tự khối Tổng quan ở "Quản lý khoản nợ" (Thẻ tín dụng lên đầu); thiết kế chưa vẽ khối riêng cho 5 mục tiêu còn lại nên giữ nguyên (owner chốt 2026-10-29). Board nhóm A khớp bản trong `docs/brand/canvas/` (2026-10-29). Việc tách riêng: link xác nhận email / đặt lại mật khẩu mở thẳng app (xong ở `BE-P2-016` / `MOB-P2-016`), Google/Apple trên mobile, nơi xác nhận lại email trong Cá nhân (xong ở `BE-P2-017` / `MOB-P2-017`).

### DS-P2-005 — Giao dịch theo thiết kế nhóm C
- Status: done
- Module: 4, 5
- Gate: post-v1
- Depends: DS-P2-002
- DoD: màn và luồng theo [C-transactions.md](../docs/brand/patterns/C-transactions.md): danh sách có chip lọc và tổng theo bộ lọc, tìm không dấu, sheet bộ lọc, trạng thái không kết quả, sheet chi tiết (sửa, sao chép, xoá có Hoàn tác), mục Đã xoá, ghi chi/thu với sheet danh mục và sheet nhãn, chuyển ví khác tiền tệ có tỷ giá + thời điểm. Lọc nhiều ví/danh mục, lọc nhãn, tìm theo cửa hàng và tổng theo bộ lọc tách task BE/MOB riêng khi làm.

### BE-P2-E01 / MOB-P2-E01 — Giao dịch định kỳ (module 6)
- Status: done
- Module: 6
- Gate: post-v1
- Depends: BE-P1-005, MOB-P1-004
- DoD: chu kỳ ngày, tuần, tháng, năm và custom. Có số tiền, ví, danh mục, ngày bắt đầu, ngày kết thúc, lần chạy tới, bật/tắt. Đến hạn tạo giao dịch đúng một lần; retry và sync không nhân đôi. Tắt thì không tạo thêm. Chuyển khoản định kỳ vẫn là hai leg cân bằng. Test tháng không có ngày 31.
- Note: API + worker + OpenAPI + export/xóa tài khoản; mobile danh sách/form từ Cá nhân và `POST .../run` lúc vào app. Kiến trúc: [recurring.md](../docs/architecture/recurring.md).

### BE-P2-E02 / MOB-P2-E02 — Ngân sách (module 7)
- Status: done
- Module: 7
- Gate: v1
- Depends: BE-P1-005, BE-P1-006, MOB-P1-006
- DoD: ngân sách tổng tháng và theo danh mục, minor units. Đã chi chỉ tính expense chưa xóa; transfer và income không tính. Mức `<70%` healthy, `70–90%` warning, `>90%` critical, `>100%` over. Ngưỡng cảnh báo mặc định 70, 80, 90, 100 và user sửa được. Home hiện thanh `đã chi / hạn mức` khi có ngân sách. Test một bảng số. Gửi push thuộc `BE-P2-E05`.
- Note: API `GET/PUT/DELETE /budgets/current` với template mặc định + override theo tháng (`applyTo`/`on`/`isOverride`), OpenAPI, export/xóa tài khoản; mobile `/budgets` (Mọi tháng / Tháng này), Báo cáo tháng, thanh Tổng quan, nối draft onboarding. Kiến trúc: [budgets.md](../docs/architecture/budgets.md).

### BE-P2-E03 / MOB-P2-E03 — Hóa đơn (module 8)
- Status: done
- Module: 8
- Gate: post-v1
- Depends: BE-P2-E01
- DoD: hóa đơn một lần hoặc gắn một định kỳ. Có hạn, số cố định hoặc ước tính. Đánh dấu đã trả thì trỏ tới một giao dịch. Quá hạn không tự tạo giao dịch.
- Note: API `GET/POST /bills`, `GET/PATCH/DELETE /bills/:id`, `POST .../pay` và `.../unpay` (chỉ gắn giao dịch có sẵn); OpenAPI; export/xóa tài khoản. Mobile `/me/bills` từ Thiết lập tài chính. Quá hạn tính khi đọc theo timezone hồ sơ. Nhắc đẩy `BE-P2-E05`; lịch tháng `MOB-P2-E04`. Kiến trúc: [bills.md](../docs/architecture/bills.md).

### MOB-P2-E04 / BE-P2-E04 — Lịch tài chính bản đầu (module 15)
- Status: done
- Module: 15
- Gate: post-v1
- Depends: BE-P1-005, BE-P2-E01
- DoD: một tháng hiện giao dịch đã ghi, lần chạy định kỳ và hạn hóa đơn theo timezone hồ sơ.
- Note: API `GET /api/v1/calendar?month=YYYY-MM` (timezone hồ sơ; transfer một mục; định kỳ chiếu từ `nextExecutionDate`; hóa đơn `overdue` khi đọc); OpenAPI. Mobile `/me/calendar` từ Thiết lập tài chính. Phase 3 (nợ/thẻ/mục tiêu) ngoài epic. Kiến trúc: [calendar.md](../docs/architecture/calendar.md).

### BE-P2-E05 / MOB-P2-E05 — Thông báo và giờ yên (module 17)
- Status: done
- Module: 17
- Gate: post-v1
- Depends: BE-P2-E02
- DoD: từng loại bật tắt được: ngân sách 80% và vượt, nhắc đóng góp mục tiêu, nợ đến hạn, thẻ đến hạn, định kỳ sắp chạy, soát tháng, insight mới, cảnh báo bảo mật. Giờ yên và timezone hồ sơ được tôn trọng. Nội dung không đưa số dư đầy đủ nếu câu thông báo không cần. Chưa có module nguồn thì loại đó tắt và không gửi.
- Note: Hộp thư in-app + preference API + worker/evaluate; budget ≥80 và recurring ngày trước lần chạy; security trên máy; giờ yên. Push FCM tách `BE-P2-015`. Kiến trúc: [notifications.md](../docs/architecture/notifications.md).

### BE-P2-E06 — Mở rộng báo cáo và search (14, 19)
- Status: done
- Module: 14, 19
- Gate: post-v1
- Depends: BE-P1-007, BE-P1-008
- DoD: so cùng kỳ trước, savings rate = tiết kiệm / thu nhập, xu hướng thu chi cho 7 ngày, 30 ngày, 3 tháng, 6 tháng, 1 năm và toàn bộ. Top merchant chỉ khi `BE-P1-012` đã có merchant.
- Note: `GET /reports/cashflow` thêm `savingsRateBps`, `comparison` (kỳ liền trước cùng loại), `topMerchants`; `GET /reports/series?window=7d|30d|3m|6m|1y|all`. Search merchant đã có từ `DS-P2-005` — không endpoint search mới. OpenAPI + unit/integration. Kiến trúc: [reports.md](../docs/architecture/reports.md).

### BE-P2-E07 / MOB-P2-E07 — Vòng đời thẻ tín dụng
- Status: done
- Module: 3
- Gate: post-v1
- Depends: BE-P1-004, BE-P1-007
- DoD: từ hạn mức và số dư suy ra dư nợ và hạn mức còn. Giữ ngày chốt và ngày đến hạn 1–28. Thêm số trả tối thiểu. Cảnh báo sắp đến hạn, dư nợ cao và sắp vượt hạn mức. Không tự trả nợ.
- Note: `minimumPaymentMinor` trên ví credit; OpenAPI + export; kind `card` mở khóa (đến hạn 0–3 ngày, dùng ≥70% / ≥90%); form và chi tiết thẻ trên mobile; không tạo giao dịch trả nợ.

### BE-P2-E08 / MOB-P2-E08 — Soát tháng
- Status: done
- Module: 14
- Gate: post-v1
- Depends: BE-P1-007
- DoD: một bản cho tháng đã chọn: thu, chi, tiết kiệm, savings rate, top 3 danh mục. Mọi số lấy từ báo cáo, không tính lại ở client. Phần lời AI gắn ở `BE-P5-E04`; bản không AI vẫn đủ số.
- Note: `GET /reports/month-review` chiếu cashflow tháng + top 3 lá chi; OpenAPI; mobile `/reports/month-review` từ thẻ Tổng quan và dòng trên Báo cáo tháng. Kiến trúc: [reports.md](../docs/architecture/reports.md), [mobile-reports.md](../docs/architecture/mobile-reports.md).

### BE-P2-E09 / MOB-P2-E09 — Giờ giao dịch
- Status: done
- Module: 4
- Gate: post-v1
- Depends: DS-P2-005
- DoD: giao dịch lưu thêm giờ (tuỳ chọn) trong múi giờ hồ sơ; `occurredOn` vẫn là ngày lịch cho báo cáo. API, OpenAPI, sync và form ghi/sửa (ô Thời gian có giờ như thiết kế C2.3, chi tiết "Hôm nay, 12:40"). Tách ra từ nhóm C theo quyết định 2026-10-22.
- Note: `occurredTime` `VARCHAR(5)?` HH:mm; OpenAPI + export + fingerprint sync; mobile composer/chi tiết; báo cáo không đổi.

## Việc bổ sung (2026-10-26)

Phase 1 giữ đóng. Các ticket dưới đây không đổi số 28/28.

### BE-P2-010 / MOB-P2-010 — Khóa thu/chi theo kind
- Status: done
- Module: 4, 5
- Gate: post-v1
- Depends: BE-P1-011, MOB-P1-004, MOB-P1-005
- DoD: Khi ghi hoặc sửa, chi chỉ nhận danh mục `expense` hoặc `both`; thu chỉ nhận `income` hoặc `both`. Chuyển khoản không có danh mục. API từ chối kind lệch (không ghi một phần). `both` vẫn hiện ở cả hai phía. Màn Danh mục (tab Chi · Thu) và form ghi đã lọc trên client — không làm lại hai màn đó. Form đang mở nếu đổi loại mà danh mục không còn hợp thì bỏ chọn và không lưu. Xung đột kind trả lỗi có chữ vi/en, không log tên danh mục hay số tiền. OpenAPI và test owner/kind. Cập nhật câu “một cây” trong [spec-alignment](../docs/product/spec-alignment.md) và [module 5](../docs/product/modules/05-categories.md) khi xong.
- Note: `CATEGORY_KIND_MISMATCH` (400) ở tạo/sửa giao dịch, luật định kỳ và `/sync` (item `rejected`); mobile `prepareTransaction` + chuỗi vi/en.

### MOB-P2-011 — Xuất và xóa tài khoản trên app
- Status: done
- Module: 21
- Gate: post-v1
- Depends: BE-P1-010, MOB-P1-001
- DoD: Từ Hồ sơ, người dùng xuất được file JSON của `GET /api/v1/account/export` (chia sẻ hoặc lưu trên máy) và xóa được tài khoản bằng `DELETE /api/v1/account`. Xóa hỏi lại rõ, có hiệu lực ngay, không cửa sổ 30 ngày và không đòi mật khẩu — API hiện không nhận mật khẩu vì tài khoản OAuth có thể không có. Sau xóa thành công: xóa phiên, PIN và hàng đợi sync trên máy, về màn vào app. Lỗi mạng không xóa dữ liệu local và không báo đã xóa. Không log email, ghi chú hay số tiền. Chuỗi vi/en. Sửa câu trong app đang nói xuất/xóa là việc phát hành riêng. Không CSV, không API mới. Trường onboarding trong file export thuộc `BE-P2-012`; nút xuất lưu đúng body API trả về.
- Note: nút Xuất dữ liệu và Xoá tài khoản ở Hồ sơ; `AuthApi.requestText` giữ nguyên body export; `share_plus` + `path_provider`. Dòng Xuất dữ liệu chưa có trên board thiết kế. Chưa thử share sheet trên máy thật.

### QA-P2-001 — Rà soát hàng đợi offline giao dịch
- Status: done
- Module: 20
- Gate: post-v1
- Depends: BE-P1-009, MOB-P1-008
- DoD: Đi lại hợp đồng [mobile-sync.md](../docs/architecture/mobile-sync.md) trên create, sửa, xóa, khôi phục: gộp mutation, giữ `clientId`, `applied`/`replayed` xóa khỏi hàng, `conflict` không ghi đè, đăng xuất xóa hàng, khóa PIN không xóa, banner và màn chọn bản. Ghi kết quả vào `mobile-sync.md`. Sửa lỗi làm sai hợp đồng đó (trùng giao dịch, ghi đè im lặng, hàng sống sót sau đăng xuất, số dư chờ sync hiện như đã chốt). Không thêm sync ví/danh mục, không CRDT, không pull cursor, không đổi API.
- Note: hai lỗi đã sửa (khôi phục→xóa còn lệnh xóa thừa; hàng cũ không bị xóa khi app dậy ở signedOut). Kết quả từng mục trong mobile-sync.md. Chưa E2E trên máy thật; hết phiên vẫn xóa hàng chưa gửi.

### BE-P2-012 / MOB-P2-012 — Gắn câu trả lời đầu vào tài khoản
- Status: done
- Module: 2, 21
- Gate: post-v1
- Depends: DS-P2-004, BE-P1-010
- DoD: Mục tiêu, thói quen và nhịp xem lại đã lưu bằng `PATCH /profile/onboarding` phải đọc lại được trên hồ sơ, có trong `GET /account/export`, và hiện lại khi đăng nhập máy khác. Số ngân sách tháng nhập lúc đầu lưu trên user, integer minor units theo tiền tệ mặc định của tài khoản, không chỉ trong preference máy; đổi tiền tệ hồ sơ không tự quy đổi số này. Bỏ qua bước thì không ghi đè giá trị đang có. Xóa tài khoản xóa cùng user. Không log số ngân sách. PIN, theme và cờ ẩn số dư vẫn chỉ trên máy. Chưa làm thanh ngân sách hay ngưỡng — đó là `BE-P2-E02`. Chưa sắp khối Tổng quan theo mục tiêu — phần đó ở lại `DS-P2-004`.
- Note: cột `User.onboardingBudgetMinor` (BIGINT, > 0), nhận qua `PATCH /profile/onboarding` (`budgetMinor` dạng chuỗi minor units); `GET /profile` trả thêm `trackingHabit`, `reviewCadence`, `onboardingBudgetMinor`; `GET /account/export` mục `profile` có `onboardingGoals` + 3 trường đó (không tăng `schemaVersion`, chỉ thêm trường). Mobile: `Profile.habit/cadence/budgetMinor`, onboarding gửi thêm `budgetMinor`.

### BE-P2-013 / MOB-P2-013 — Quy đổi để hiển thị trên tổng quan và chi tiết
- Status: done
- Module: 3, 4, 14
- Gate: post-v1
- Depends: BE-P1-004, BE-P1-005, BE-P1-007, MOB-P1-003, MOB-P1-006
- DoD: Số lưu trên ví và giao dịch giữ nguyên tiền tệ gốc (minor units, không `double`). Tổng quan cộng tài sản, nợ, ròng, thu và chi của tháng sau khi quy về một tiền tệ hiển thị người dùng chọn trên màn đó; lựa chọn lưu trên tài khoản, mặc định bằng tiền tệ hồ sơ. Chi tiết ví và chi tiết giao dịch hiện số gốc kèm số quy về tiền tệ mặc định trong hồ sơ, cùng tỷ giá và `quotedAt`. Tỷ giá do người dùng nhập, lưu rate + thời điểm; không gọi nguồn giá ngoài (DECISIONS-OPEN #6 vẫn mở). Đổi đúng minor unit thì mới cộng vào tổng; lệch lẻ hoặc thiếu tỷ giá thì giữ dòng gốc và không bịa số, không trộn vào tổng đã quy đổi. Cùng tiền tệ thì không cần tỷ giá. Báo cáo kỳ vẫn tách từng loại tiền. OpenAPI, test một bảng số, log không có số tiền. Khi xong, ghi ngoại lệ hiển thị này vào [ADR 006](../docs/architecture/adr/006-money-and-fx.md) và pattern [B-overview](../docs/brand/patterns/B-overview.md) (màn nhiều tiền tệ đang nói không quy đổi).
- Note: bảng `UserFxRate` (một dòng mỗi chiều, không nghịch đảo) + cột `User.displayCurrencyCode`. API: `GET /fx-rates`, `PUT|DELETE /fx-rates/{from}/{to}`, `PUT /profile/display-currency`, `GET /profile` trả `displayCurrencyCode`; `net-worth` và `cashflow` nhận `displayCurrency` và thêm `converted` (+ `unconverted` với `MISSING_RATE` / `FRACTIONAL`); `GET /financial-accounts/{id}` và `GET /transactions/{id}` thêm `converted`. Export thêm `displayCurrencyCode` + `fxRates` (không tăng `schemaVersion`). Quy đổi tính ở server theo từng nhóm tiền tệ, bigint, không làm tròn. Mobile: dòng "Xem tổng theo …" và dòng chưa quy đổi trên thẻ số dư Tổng quan, nhập tỷ giá bằng hộp thoại tỷ giá của composer, dòng "≈ …" ở chi tiết ví và chi tiết giao dịch.

### BE-P2-014 / MOB-P2-014 — Mật khẩu tối thiểu 8 và kiểm tra email trên app
- Status: done
- Module: 1
- Gate: post-v1
- Depends: BE-P1-001, MOB-P1-001
- DoD: Mật khẩu mới (đăng ký, đặt lại, đổi khi đã đăng nhập) tối thiểu **8** ký tự (tối đa 128), vẫn bắt buộc có ít nhất một chữ và một số; không trim. Đăng nhập chỉ kiểm tra độ dài trong khoảng 8–128 để mật khẩu cũ vẫn dùng được. Backend DTO, OpenAPI và test đổi từ 12 xuống 8. Mobile: `PasswordCheck`, use case, danh sách tick và chuỗi l10n vi/en ("Ít nhất 8 ký tự"). Trên app, trước khi gọi API: đăng ký, đăng nhập và quên mật khẩu từ chối email không đúng định dạng sau trim/lowercase; báo lỗi rõ bằng l10n, không gửi request. Backend vẫn là nguồn từ chối cuối. Không đổi Argon2id, không log mật khẩu hay email đầy đủ. Cập nhật [A-onboarding-auth](../docs/brand/patterns/A-onboarding-auth.md) và [mobile-auth](../docs/architecture/mobile-auth.md).
- Note: `MinLength(8)` ở 4 DTO (đăng ký, đặt lại, đổi, đăng nhập) và `minLength: 8` ở OpenAPI; hash Argon2id đã lưu không bị ảnh hưởng. Mobile: hằng `minPasswordLength` = 8 / `maxPasswordLength` = 128 dùng chung cho `PasswordCheck` và use case; email sai (sau trim/lowercase) trả `AuthError.invalidEmail` (chuỗi `authInvalidEmail`) trước khi gọi repository ở đăng nhập, đăng ký, quên mật khẩu, gửi lại xác minh. Chuỗi checklist vi/en đổi sang 8; golden đăng ký, đăng ký compact và đặt lại được cập nhật theo chữ mới.

### BE-P2-015 / MOB-P2-015 — Đẩy thông báo qua FCM
- Status: done
- Module: 17
- Gate: post-v1
- Depends: BE-P2-E05
- DoD: Firebase Cloud Messaging là nhà cung cấp push. App đăng ký token FCM theo phiên; đăng xuất và xóa tài khoản xóa token. Khi E05 tạo hàng hộp thư ngoài giờ yên, server gửi một push; trong giờ yên không gửi, hết giờ yên thì gửi một lần nếu hàng vẫn chưa đọc. Payload không có số dư, số tài khoản, email đầy đủ, tên rule hay id phiên. iOS đi qua FCM (APNs do Firebase giữ). Khóa Firebase chỉ trên dashboard / secret CI, không commit. Hộp thư và công tắc E05 giữ nguyên. Cập nhật [notifications.md](../docs/architecture/notifications.md) và câu push trong [mobile-privacy.md](../docs/architecture/mobile-privacy.md).
- Note: bảng `PushToken` (một token mỗi phiên, FK cascade tới `AuthSession` và `User`) + cột `InAppNotification.pushedAt`; `PUT/DELETE /api/v1/push-tokens` (OpenAPI). Gửi qua FCM HTTP v1 bằng `fetch` + `jose` (không `firebase-admin`), port `PushSender`; chạy sau mỗi `evaluate`, nhận hàng bằng `pushedAt` (một lần), bỏ qua khi giờ yên rồi gửi sau nếu còn chưa đọc, lỗi tạm thời thử lại trong 24 giờ. Chữ vi/en dựng ở server theo `User.locale`, `data` chỉ `notificationId` + `kind`. Thiếu `FCM_SERVICE_ACCOUNT_*` thì tắt. Mobile: `firebase_core` 4 + `firebase_messaging` 16 (ghim 16.x vì 17 đổi sang FID), `FcmPushRegistrar`, `PushRegistrationListener`; xin quyền khi bật một loại; build thiếu file Firebase thì tắt. ADR 013, `DECISIONS-OPEN` #11.

### BE-P2-017 / MOB-P2-017 — Xác nhận lại email trong Cá nhân
- Status: done
- Module: 1, 2
- Gate: v1
- Depends: DS-P2-004
- DoD: Hồ sơ cho biết email đã xác nhận hay chưa và cho gửi lại link khi chưa. `GET /profile` có `emailVerifiedAt` (chỉ đọc, không nhận ở `PUT`). Gửi lại dùng email lưu trên máy, chống bấm liên tiếp (60 giây), hiện thời gian chờ khi server giới hạn (5 lần mỗi 15 phút), báo lỗi khi mất mạng. Server luôn trả 202 nên nguồn sự thật là cờ trong hồ sơ. Về app từ trình duyệt (resume) thì dòng tự đọc lại hồ sơ. Server cũ không gửi cờ thì app không nói gì về trạng thái. Test backend, mobile và golden.
- Note: 2026-11-27. Board `MeProfileUnverified` (G · 2c). Link xác nhận mở trang web, không có đường về app (sẽ có khi có Universal/App Links).

### BE-P2-020 / MOB-P2-020 — Giờ giao dịch trong danh sách
- Status: done
- Module: 4
- Gate: v1
- Depends: BE-P2-E09, MOB-P2-E09
- DoD: trong cùng một ngày, danh sách và file CSV sắp theo giờ (`occurredTime`), dòng không có giờ xếp cuối ngày; phân trang ổn định. Dòng danh sách hiện giờ nhỏ dưới số tiền khi có giờ. Không migration, báo cáo vẫn theo `occurredOn`.
- Note: 2026-11-27. Tiêu đề nhóm ngày giữ `"Hôm nay · 21/10"`. Hàng gần đây ở Tổng quan chưa hiện giờ (cố ý, giữ ngắn).

### MOB-P2-018 — Màn Đồng bộ: nút "Cập nhật" và "Sửa"
- Status: done
- Module: 20
- Gate: v1
- Depends: DS-P2-003
- DoD: thẻ "Cần cập nhật Freeva" có nút mở trang app trên cửa hàng (ẩn khi nền tảng chưa có đường dẫn; lỗi mở thì báo). Thay đổi lỗi do dữ liệu (Thêm/Sửa với `invalid`, `categoryKind`, `walletMissing`) có "Sửa": mở form với giá trị đã xếp hàng, lưu thì thay tại chỗ trong hàng đợi (giữ clientId, `opId`, thứ tự) và gửi ngay; hủy không đổi gì; kiểm tra luật như khi ghi mới, không gọi server trước. Xoá, khôi phục, mục tiêu đã mất, và lỗi tạm thời không có "Sửa". Màn nhỏ × chữ lớn vẫn có đủ nút. Test đơn vị, widget, golden.
- Note: 2026-11-27. Đường dẫn cửa hàng là `--dart-define` (không phải khoá cấu hình server) vì là định danh của bản build; **iOS chưa có App Store id nên nút ẩn tới khi đặt `STORE_URL_IOS`**. Chi tiết: [mobile-sync.md](../docs/architecture/mobile-sync.md).

### MOB-P2-019 — Popup xóa tài khoản có thiết kế riêng
- Status: done
- Module: 2, 21
- Gate: v1
- Depends: MOB-P2-011, SEC-P6-002
- DoD: một popup (board G · 12, 12b) thay cho hai hộp rời: cảnh báo không khôi phục, "Xuất dữ liệu trước" mở màn xuất, ô mật khẩu có nút mắt, Huỷ / Xóa vĩnh viễn. Xóa tắt khi ô trống hoặc đang gửi; đang gửi thì không đóng được. Lỗi hiện ngay dưới ô và popup ở lại với dữ liệu còn nguyên (sai mật khẩu, bị giới hạn kèm số phút, mất mạng). Phiên hết hạn thì về đăng nhập với lỗi hết phiên, không nói "đã xóa". Xong thì về đăng nhập với "Đã xóa tài khoản.". Màn nhỏ × chữ lớn xếp nút dọc. Sửa các câu cũ "không mật khẩu" trong docs. Test widget và golden.
- Note: 2026-11-27. Biến thể tài khoản chỉ OAuth chưa làm (Google/Apple mobile còn "Sắp có"; hồ sơ chưa có cờ có mật khẩu).

### BE-P2-016 / MOB-P2-016 — Link trong email xác nhận và đặt lại mật khẩu
- Status: done
- Module: 1
- Gate: v1
- Depends: DS-P2-004
- DoD: email chứa link HTTPS thay token trần, token ở fragment. Link xác nhận mở trang web tự xác nhận khi người dùng bấm nút; link đặt lại mở trang có nút mở app (`freeva://reset-password`). Mở trang (GET) không tiêu thụ token. Token sai, hết hạn, đã dùng đều có thông báo rõ và đường lấy link mới. App nhận link lúc khởi động nguội, khi đang chạy, khi đang khóa PIN; đang đăng nhập thì hỏi trước khi đăng xuất. `APP_LINK_BASE_URL` kiểm tra khi khởi động; đổi sang domain web không cần sửa code. Có test đơn vị, HTTP và PostgreSQL; OpenAPI cập nhật.
- Note: 2026-11-27. Trang tạm do API phục vụ ngoài `/api` (CSP nonce riêng). iOS đã thử bằng `xcrun simctl openurl` (khởi động nguội và đang chạy); Android chỉ kiểm cấu hình manifest và test đơn vị. Còn lại cần domain: Universal Links / App Links (parser đã nhận dạng `https://…/reset-password`), web app thay trang tạm, Resend xác minh domain để gửi tới người dùng khác.

### BE-P2-021 / MOB-P2-021 — Link hết hạn báo ngay; Hồ sơ và xóa tài khoản theo board mới
- Status: done
- Module: 1
- Gate: v1
- Depends: BE-P2-016, MOB-P2-017, MOB-P2-019
- DoD: mở link đặt lại mật khẩu mà token hỏng thì hiện ngay màn "Link đã hết hạn" với "Yêu cầu link mới", không hiện ô mật khẩu. `POST /auth/reset-password/check` trả 204 hoặc 400 `INVALID_TOKEN`, không tiêu thụ token, có rate limit như các endpoint token khác. Không kiểm tra được thì vẫn mở form. Hồ sơ chưa xác nhận: chip "Chưa xác nhận" cạnh nhãn Email và nút "Xác nhận email", không còn dòng giải thích. Popup xóa tài khoản có dòng "Cần xác nhận mật khẩu để xoá tài khoản". Trang web link theo board A2 · 10-11. Test tích hợp, widget, golden; OpenAPI.
- Note: 2026-11-30. Theo góp ý chủ dự án trên canvas. Chưa kiểm trang web trên trình duyệt thật sau khi thiết kế lại (chỉ test markup và CSP).


### WA-P2-101 — Trang công khai: khung `apps/web` và trang chủ (W1 · 1, 1b)
- Status: done
- Module: website
- Gate: v1
- Depends: —
- DoD: app Next mới `apps/web` dùng token dự án, trang chủ một bố cục theo board 1440 và 390, tĩnh hoàn toàn, SEO cơ bản (metadata, sitemap, robots), job CI `web`. Kế hoạch: [website-implementation-plan.md](../docs/product/website-implementation-plan.md).

### WA-P2-102 — Trang công khai: điều khoản, chính sách bảo mật, hỏi đáp (W1 · 2–4)
- Status: done
- Module: website
- Gate: v1
- Depends: WA-P2-101
- DoD: hai văn bản dựng từ `docs/legal/*.md` lúc build, mục lục tự sinh; khi còn là bản nháp thì `noindex`. Hỏi đáp theo board W1 · 4.

### BE-P2-102 / WA-P2-103 — Xoá tài khoản qua web (W1 · 5–5d)
- Status: done
- Module: website, tài khoản
- Gate: v1
- Depends: WA-P2-101, BE-P1-010
- DoD: `POST /api/v1/account/deletion-requests` (luôn 202, giới hạn tần suất, email có link token ở fragment) và `…/confirm` (token một lần, xoá bằng use case của `DELETE /api/v1/account`, cùng audit). Bốn màn W1 · 5–5d và trạng thái link hết hạn. URL dùng cho hồ sơ Google Play.

### BE-P2-104 / WA-P2-104 — Trang link email trên web và Universal/App Links
- Status: done
- Module: website, xác thực
- Gate: v1
- Depends: WA-P2-101, BE-P2-016
- DoD: `/verify-email` và `/reset-password` chuyển từ API sang `apps/web` (W1 · 6, A2 · 10–11), `APP_LINK_BASE_URL` đổi sang domain web; `apps/web` phục vụ `apple-app-site-association` và `assetlinks.json`, mobile mở thẳng app từ link.
- Note: 2026-12-03. Domain `freeva.io.vn`. API vẫn giữ hai trang cũ cho link đã gửi. Chưa kiểm mở thẳng app trên máy thật: cần domain chạy thật, bật Associated Domains cho App ID và fingerprint ký Android (`ANDROID_CERT_SHA256`).

### WA-P2-105 — Admin theo thiết kế W2 (màn đã có API)
- Status: done
- Module: 26
- Gate: —
- Depends: WA-P0-002
- DoD: khung sidebar, đăng nhập lưu token staff trong cookie httpOnly, Người dùng, Cờ và cấu hình + popup sửa, Gợi ý danh mục theo board `Ad*`; mục chưa có API hiện "Sắp có", không số giả. Màn thiếu API làm ở `WA-P7-E01`.
- Note: 2026-12-03, #163. Thêm menu trượt dưới 900px, `POST /api/admin/sessions` ghi audit `staff.sign_in`, tên ngắn cho khoá cấu hình ở web admin. Không làm danh tính riêng từng staff (chỉ một admin).

### WA-P2-106 — Trang công khai v2 theo hướng C
- Status: done
- Module: website
- Gate: v1
- Depends: WA-P2-101, WA-P2-102
- DoD: trang chủ theo [website-v2-design.md](../docs/product/website-v2-design.md) (cụm ô màu, dải khoản thu chi, Freeva có gì, Riêng tư, Hỏi đáp, Tải app), header và footer mới dùng lockup, Be Vietnam Pro, màu bảng gốc qua token primitive; các trang phụ đổi theo, không đổi logic. Câu chữ theo [copy-guidelines.md](../docs/brand/copy-guidelines.md). Máy tính tự do tài chính để đợt sau.
- Note: 2026-12-11, #173. Rà thêm theo Modern Web Guidance: chuyển động chỉ chạy khi không bật giảm chuyển động, nút tạm dừng dải chip, menu ☰ dùng popover, link "Đi tới nội dung chính". Vercel còn hai project (web-admin, web); `vercel.json` có `ignoreCommand` để chỉ build khi app đổi. Chưa làm: máy tính tự do tài chính (đợt sau, chưa có task).
