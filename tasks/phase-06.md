# Phase 6 — epic

[phase-06.md](../docs/product/phases/phase-06.md)

Điều kiện tiên quyết: DPA đối tác, chống trùng ổn, threat model RBAC. Không thuộc product v1.

### BE-P6-E01 / MOB-P6-E01 — Kết nối ngân hàng qua đối tác (module 13 API)
- Status: todo
- Module: 13
- Gate: post-v1
- Depends: BE-P5-E08, SEC-P6-E01
- DoD: đồng bộ không ghi đè giao dịch sửa tay. Mỗi dòng có nguồn. Ngắt kết nối thì thu hồi hoặc xóa token đối tác. Cờ `bank_connect` tắt thì không hiện lối kết nối. Lỗi đối tác có runbook.
- Note: 2026-11-11 bỏ phụ thuộc `BE-P5-E01` (nhập sao kê file không làm). Chống trùng dùng lại quy tắc của `BE-P3-011`.
- Note: 2026-11-18 chủ dự án chốt: tùy chọn, hoãn, chưa làm lúc này.

### BE-P6-E02 / MOB-P6-E02 — Gia đình và chia sẻ (module 16)
- Status: todo
- Module: 16
- Gate: post-v1
- Depends: SEC-P6-E01, BE-P5-E08
- DoD: ma trận quyền ghi rõ ví nào được chia sẻ. Ví không chia sẻ không xuất hiện với thành viên khác. Cờ `family`. Mời và rời nhóm có audit.
- Note: 2026-11-18 chủ dự án chốt: tùy chọn, hoãn, chưa làm lúc này.

### SEC-P6-E01 — Token đối tác, xung đột nhiều người, audit
- Status: todo
- Module: 22, 16, 13
- Gate: post-v1
- Depends: SEC-P0-001
- DoD: threat model cập nhật cho token đối tác và hai người sửa cùng một sổ. Audit gắn actor. Không log số dư trong payload đối tác.
- Note: 2026-11-18 hoãn theo `BE-P6-E01` và `BE-P6-E02` (chỉ cần khi làm một trong hai).

### SEC-P6-002 — Rà soát test sâu và vá bảo mật trước store
- Status: done
- Module: 22
- Gate: v1
- Depends: SEC-P1-001
- DoD: chạy những gì CI không chạy (integration local, thứ tự ngẫu nhiên, nhiều múi giờ, drift Prisma, audit dependency, test web-admin). Lỗi tìm được có test tái hiện. Rate limit auth đúng IP client sau proxy. Xóa và xuất toàn bộ tài khoản phải nhập lại mật khẩu (tài khoản chỉ OAuth: phiên ≤ 10 phút). Web admin có header chống clickjacking. Dependency vá trong cùng major.
- Verification: xem [security-test-phase1.md](../docs/architecture/security-test-phase1.md#đợt-rà-soát-sec-p6-002).
- Note: `POST /v1/account/export` thay `GET`; app build cũ không xuất/xóa được tài khoản cho tới khi cập nhật (staging). Render đặt `TRUST_PROXY_HOPS=1`; số hop thật cần kiểm trên staging.
- Tồn đọng (task riêng khi cần):
  - Staff dùng chung một token và web admin không có đăng nhập: audit không phân biệt người, không thu hồi riêng.
  - Rate limit 5 lần/email: người khác có thể khóa đăng nhập của một email.
  - Đăng nhập không bắt email đã xác minh: có thể đăng ký trước email của người khác.
  - Android release còn ký bằng debug key; iOS `aps-environment` = development.
  - `deepmerge-ts` 7 (Prisma 6), `glob`/`minimatch` trong tooling build của `@sentry/nextjs` cần major mới.

### MOB-P6-001 — Cài lại app đăng nhập lại từ đầu; bottom nav sát mép dưới
- Status: done — 2026-11-19 (PR #147)
- Module: 22, UI shell
- Gate: v1
- DoD: xóa app rồi cài lại thì vào Welcome và phải đăng nhập lại (iOS giữ Keychain sau khi xóa app; marker trong thư mục support của app, không có marker thì xóa toàn bộ vault). Bottom nav cách mép dưới 28 như board trên máy vuốt (inset ≤ 34); máy có thanh nút hệ thống thì nằm trên các nút, cách 8.
- Note: bản cài đang có (chưa có marker) sẽ phải đăng nhập lại một lần sau khi cập nhật.
- Đợt 2 (cùng task, phản hồi test tay):
  - Bàn phím số ghi giao dịch: mở sẵn khi vào màn, hạ xuống khi chạm chỗ khác (trừ ô số tiền), chạm số tiền thì hiện lại; con trỏ chỉ hiện khi bàn phím mở.
  - Lưu khoản chi chưa có danh mục: chặn ở app, báo "Chọn danh mục cho khoản chi." và mở luôn ô chọn danh mục; thiếu số tiền thì mở bàn phím. Sửa bất kỳ trường nào thì lỗi biến mất.
  - Chọn nhãn: luôn có dòng "Tạo nhãn" (hỏi tên), kể cả khi chưa có nhãn nào; tạo xong thì ô tìm được xóa.
  - Tổng quan tải lại khi quay về từ màn được `push` (ghi chi): go_router 14 bỏ route push khỏi `uri`, dùng `topLocation`.
  - Sheet mở trên root navigator: không còn bị bottom nav đè và tràn (sheet "Nhắc ghi chi mỗi tối?").
- Đợt 3 (phản hồi test tay):
  - Sheet nhắc ghi chi: tiêu đề bỏ dấu `?`, bỏ câu phụ "Hôm nào đã ghi thì không nhắc.", nút "Bật nhắc" thành "Bật"; popup chọn giờ cũng bỏ câu đó. Board `DailyLogAsk`, `NotifyTime` và pattern A3, N sửa theo.
  - Ví của tôi khi "Ẩn số dư" đang bật: có nút mắt cạnh tổng số dư để hiện lại ngay tại màn này (cùng một cài đặt với Tổng quan).
  - Ghi thu: nhãn "Danh mục" trên hàng chip; chưa có lịch sử thì chip lấy vài danh mục đầu của loại thu (Lương, Quà tặng, Thưởng…). Ghi thu không có ô "Cửa hàng" (khoản thu đang sửa đã có cửa hàng thì vẫn hiện).
- Đợt 4 (phản hồi test tay):
  - Ghi chi không còn tự chọn danh mục của loại thu: danh mục mặc định lấy từ các danh mục gần đây nhưng chỉ loại hợp với chi (trước đây vừa ghi thu "Lương" thì Chi cũng chọn sẵn "Lương").
  - Splash làm lại cho cân: biểu tượng nhỏ lại (62% bề rộng, tối đa 260), chữ FREEVA font Sora 600 (file `assets/fonts/Sora-Variable.ttf`, OFL), tiêu đề "Your financial freedom journey" (17px, ink600), nền sáng sạch (trắng sang xanh nhạt, chỉ chút tím ở góc dưới). Thêm golden `test/goldens/splash.png`.
- Đợt 5 (phản hồi test tay):
  - Xuất dữ liệu / Nhập từ app khác báo lỗi `GetIt ... DataExportViewModel is not registered`: hai view model chỉ đăng ký theo kiểu cài đặt, nay đăng ký theo kiểu trừu tượng; thêm test quét mọi `getIt<...ViewModel>` đều đã đăng ký.
  - Đổi mật khẩu: 3 ô có nút mắt hiện/ẩn (ô PIN giữ nguyên, không có mắt).
  - Đặt mã PIN từ Cài đặt: bỏ "Để sau" (onboarding vẫn giữ); đặt xong về thẳng Bảo mật bằng `go`, không còn nằm lại màn đặt PIN.
  - Ô Ngày khi ghi thu/chi: Hôm nay / Hôm qua / Ngày mai, ngày khác hiện 20/11 (thêm năm nếu khác năm nay), không hiện "Thứ Sáu". Phần chi tiết thêm cũng theo.
  - Chuyển ví: chọn ví luôn hiện số dư dù đang "Ẩn số dư".
  - Danh mục: vuốt hàng sang trái ra "Ẩn" và "Xoá" (cả danh mục con); dùng đúng luật của màn sửa (còn danh mục con thì báo "Còn n danh mục con"; xoá vẫn hỏi chuyển giao dịch sang đâu). Widget dùng chung `SwipeActions`.
  - Tìm kiếm ở Tổng quan: tìm được cả chức năng (Ví, Danh mục, Ngân sách, Xuất dữ liệu, Đổi mật khẩu…, không dấu và theo từ khoá), có "Mở nhanh" khi chưa gõ.
  - Empty state: hình mới (trang giấy nổi, đồng xu, đốm sáng) thay chữ F, chuyển động 3 vòng rồi dừng, tắt khi giảm chuyển động; bỏ `FStrokesMark`.
- Đợt 6 (phản hồi test tay):
  - Thông báo chưa có: chỉ một câu "Bạn chưa có thông báo nào để hiển thị".
  - Phiên đăng nhập: bỏ câu "Không nhận ra phiên nào thì thu hồi ngay."; nút thành "Đăng xuất khỏi mọi thiết bị" (máy này vẫn đăng nhập).
  - Cá nhân bỏ "Múi giờ": tài khoản theo múi giờ của máy, mỗi lần tải hồ sơ app so với múi giờ máy và tự lưu nếu khác (server phải có trong danh sách). Thêm `flutter_timezone`.
  - Cá nhân bỏ "Ẩn số dư": chỉ bật/tắt bằng nút mắt ở Tổng quan (và Ví của tôi).
  - Danh mục: hàng đang mở vuốt sang phải thì đóng lại (trước đó vuốt phải không ăn).
  - Nút nhanh ở Tổng quan: "Danh mục" thành "Đầu tư" (Ghi thu · Chuyển ví · Ví của tôi · Đầu tư).
  - Cá nhân chia nhóm lại (board `MeHome`): Tài sản (Ví · Tài sản ròng · Đầu tư · Vay và nợ) và Kế hoạch (Ngân sách · Mục tiêu · Định kỳ · Lịch), mỗi nhóm một hàng 4 ô không số phụ; Gợi ý tự động sang Thiết lập; Dữ liệu và Hỗ trợ gộp một nhóm.

### BE-P6-001 / MOB-P6-002 — Quản lý phiên đăng nhập theo thiết bị
- Status: done — 2026-11-19 (PR #147)
- Module: 22
- Gate: v1
- Depends: MOB-P6-001
- DoD:
  - App gửi `device` khi đăng nhập: `id` (UUID tạo một lần, giữ qua lần cài lại trên iOS), `name` (tên máy, ví dụ "iPhone 15 Pro"), `platform` (`ios`/`android`), `osVersion`. Không gửi tên máy do người dùng đặt.
  - `AuthSession` thêm `deviceId`, `deviceName`, `platform`, `osVersion`, `lastUsedAt`. Đăng nhập lại cùng `deviceId` thì xoá phiên cũ của máy đó trong cùng giao dịch: mỗi máy chỉ còn một phiên.
  - `lastUsedAt` cập nhật khi phiên được dùng, tối đa một lần mỗi giờ.
  - `GET /v1/sessions` trả thêm `deviceName`, `platform`, `osVersion`, `lastUsedAt`; phiên cũ không có thông tin máy vẫn hiện.
  - Màn Phiên đăng nhập: mỗi dòng là một thiết bị (tên máy; dòng phụ "Android 14 · 3 giờ trước" theo lần dùng gần nhất, máy này "iOS 18.1 · Đăng nhập 02/10" + chip "Đang dùng"). Không có tên máy thì "Thiết bị không rõ" + ngày đăng nhập. "Thu hồi" thành "Đăng xuất".
  - OpenAPI, migration Prisma, test BE (unit + integration) và mobile.

### PRD-P6-001 — Bản nháp Điều khoản sử dụng và Chính sách bảo mật theo app hiện tại
- Status: done — 2026-11-19 (bản nháp)
- Module: 21
- Gate: v1
- Depends: PRD-P0-002
- DoD: viết lại [terms-of-service.md](../docs/legal/terms-of-service.md) và [privacy-policy.md](../docs/legal/privacy-policy.md) cho người dùng đọc (không tên task, API hay bảng), khớp tính năng và dữ liệu app đang có sau Phase 5–6. Chỗ chưa chốt (pháp nhân, email liên hệ, nhà cung cấp hosting production, thời hạn lưu) để trong ngoặc vuông. Vẫn là bản nháp.

### MOB-P6-003 — Sửa theo phản hồi test tay (đợt sau Phase 6)
- Status: done — đợt 2 2026-12-12 (PR #177, merge `63ffad8`: 7 lỗi + mục 8–13; mục 14 là bật cờ trên server, không đổi code); đợt 1 2026-12-04 (PR #149)
- Module: UI
- Gate: v1
- DoD: mỗi đợt ghi các thay đổi bên dưới; board và pattern sửa theo khi đổi câu chữ hoặc giao diện.
- Đợt 1:
  - Xác nhận email: "Lấy lại mật khẩu khi quên" thành "Lấy lại mật khẩu"; "Không lỡ thông báo quan trọng về tài khoản" thành "Không bỏ lỡ thông báo quan trọng về tài khoản"; câu cuối chỉ còn "Bạn có thể xác nhận sau ở màn hình Cá nhân."
- Đợt 2 (2026-12-12, chạy cả luồng trên simulator iPhone 17 với backend local, tài khoản mới chọn USD; chờ owner chọn mục sửa):
  - Lỗi:
    1. Đăng ký: bấm Return ở ô Mật khẩu nhảy sang nút con mắt thay vì ô Nhập lại; Return lần nữa thì hiện mật khẩu. Áp dụng cho mọi ô mật khẩu dùng `FreevaPillField` (bỏ nút con mắt khỏi thứ tự focus).
    2. Thêm ví (từ Tổng quan): thanh điều hướng dưới và nút + che nút "Lưu ví".
    3. Mục tiêu → Góp thêm: dòng "Ghi thành chuyển ví, không tính là chi tiêu." luôn hiện, kể cả khi chọn "Đã nằm trong <ví> · Chỉ ghi nhận, không chuyển tiền" (`goal_move_sheet.dart`). Chỉ hiện khi chọn ví khác.
    4. Mục tiêu: sau lần góp đầu tiên thẻ dự kiến vẫn ghi "Góp lần đầu để xem ngày đạt." Backend chỉ tính các tháng đã qua, nên trong tháng đầu câu này sai; cần câu khác cho trường hợp đã góp nhưng chưa đủ một tháng.
    5. Báo cáo không tải lại sau khi ghi giao dịch: ghi thu 2.000 $ xong, Tổng quan cập nhật nhưng tab Báo cáo vẫn số cũ cho tới khi mở lại app (`ReportPage` chỉ tải ở `initState`, tab được giữ sống).
    6. Báo cáo → Ngân sách tháng: "Đã dùng 0.4%" dùng dấu chấm; chỗ khác dùng dấu phẩy ("25,0%"). `budget_progress_card.dart` dùng `toStringAsFixed` thay vì định dạng theo ngôn ngữ.
    7. Báo cáo với tiền có xu (USD): giữa vòng "Tổng chi 13" và nhãn biểu đồ dòng tiền "−13" cho số thật 12,50 (`compactMoney` bỏ số lẻ dưới 1.000).
  - Xem lại (owner quyết):
    8. Ô số tiền ở màn ghi chi/thu nhập từ xu (bấm 2-0-0-0 ra 20,00 $; "2" rồi "000" hai lần ra 20.000,00 $), còn ô Góp mục tiêu, số dư ví, giá đầu tư nhập theo đơn vị (200 ra 200,00 $). Với tiền có xu, nút "000" dễ nhập nhầm.
    9. Báo cáo của tài khoản mới tạo hôm nay: "Tổng số dư ví ↓25,0% so với tháng trước" (so với số dư ban đầu) và "Trung bình 6 tháng: 2,08" (chia 6 tháng dù chỉ có một ngày dữ liệu).
    10. Ngân sách "Khoảng 157,23 mỗi ngày" chia cho số ngày còn lại không tính hôm nay (2.987,50 / 19 ngày, ngày 12/12).
    11. Checklist "Bắt đầu nào" ở Tổng quan biến mất sau khoản chi đầu tiên dù bước PIN chưa làm.
    12. Email có tiêu đề "Freeva — Xác thực email", app gọi là "Xác nhận email".
    13. Lịch chọn ngày ghi tháng chữ thường ("tháng 2 năm 2027").
    14. Đăng nhập: cờ `apple_sign_in` và `google_sign_in` đang tắt nên cả hai nút chỉ hiện "Sắp có". Owner báo Apple đã sẵn sàng, Google chưa: khi phát hành cần bật cờ Apple; nút Google không hoạt động có thể bị App Review từ chối (2.1), cân nhắc ẩn thay vì "Sắp có".
  - Chạy đúng: đăng ký email, thư xác nhận tới Mailhog; 4 câu onboarding (USD, khoảng 2.500–5.000 $, mục tiêu Du lịch 3.000 $ hạn 02/2027) lưu đúng (tiền mặc định USD, khoảng theo xu, mục tiêu tạo sau khi có ví); gợi ý ngân sách 3.000 $; thêm ví, ghi chi 12,50 $ có Hoàn tác; góp mục tiêu 200 $ (còn 933,34/tháng); đổi tiền mặc định sang VND ở Cá nhân lưu ngay lần đầu, sheet thu nhập hiện khoảng "triệu"; mua vàng 2 chỉ × 150 $ trừ ví và tính vào tài sản ròng (đầu tư 24%); ghi thu cập nhật Tổng quan. Cờ `insights`, `forecast`, `category_suggest` đang bật ở local.
  - Đã sửa (2026-12-12, nhánh `fix/MOB-P6-003-batch2`): 1 nút con mắt ra khỏi thứ tự focus (`FocusNode(skipTraversal)`); 2 Thêm/Sửa ví mở trên root navigator; 3 gợi ý chuyển ví chỉ hiện khi chọn ví; 4 câu mới "Ngày đạt tính theo số góp các tháng trước, chưa tính tháng này." khi mục tiêu đã có tiền (pattern R T.1 và I.5 ghi theo); 5 Báo cáo tải lại khi quay về tab (như Tổng quan) và khi hàng đợi đồng bộ đẩy xong, thẻ ngân sách tải lại cùng; 6 phần trăm ngân sách theo ngôn ngữ ("0,4"); 7 `compactMoney` giữ tối đa ba chữ số có nghĩa dưới 1.000 với tiền có xu ("12,5").
  - Kiểm tra sửa: `flutter analyze` sạch, 1275 test pass (test mới cho từng lỗi). Simulator: Báo cáo cập nhật ngay sau khi ghi chi (25,00 → 75,00, "Đã dùng 2,5%"), thẻ dự kiến mục tiêu hiện câu mới, sheet Góp thêm không còn gợi ý khi chỉ ghi nhận. Lỗi 1 và 2 chỉ kiểm bằng test (tài khoản test đã qua bước đăng ký và checklist).
  - Owner quyết mục 8–14 (2026-12-12):
    - 8 nhập số tiền: owner duyệt đề xuất — gõ theo đơn vị như máy tính; tiền có xu thì phím `000` thành `,`, VND/JPY giữ `000`. Board C2 · 1c `TxExpenseCents`; đã code (`AmountEntry`, phím `,` của `AmountKeypad`), thử trên simulator: 1-2-,-5 ra 12,5 $ và lưu đúng 12,50. Cùng lỗi ở trang Ngân sách (ô hạn mức, thẻ tiến độ, dòng danh mục coi mọi tiền tệ là 0 chữ số lẻ) — đã sửa theo tiền tệ của ngân sách, ô nhập dùng chung cách gõ (`BudgetAmountSheet`); trên máy 3-5-0-0 ra 3.500,00. Board N · 9b `CurBudgetCents`.
    - 9 báo cáo tài khoản mới — đã sửa: kỳ trước không có thu chi thì bỏ mọi dòng "so với kỳ trước" (cả số dư ví); trung bình xu hướng chỉ tính từ kỳ đầu có chi, nhãn ghi đúng số kỳ, ẩn khi dưới 2 kỳ (`report_summary.dart`, `report_trend.dart`, pattern F).
    - 10 ngân sách mỗi ngày tính cả hôm nay — đã sửa (`month_tile.dart`, golden Tổng quan và S.1 tạo lại).
    - 11 checklist "Bắt đầu nào": owner duyệt — giữ 3 bước, thẻ ẩn khi xong cả 3; PIN có "Để sau"; ✕ ẩn hẳn thẻ; ngân sách không vào checklist. Board A1 · 7 `ObHome` và board mới B · 1c `BHomePin` (chỉ còn bước PIN: Tổng quan đầy đủ, thẻ dưới số dư); đã code, lựa chọn "Để sau"/✕ lưu trên máy (`pinStepSkipped`, `checklistHidden`), thử trên simulator.
    - 12 dùng "Xác thực email" — đã đổi ở app, trang web `/verify-email`, email và trang link backend, chip web admin, board và pattern; luồng xoá tài khoản giữ "xác nhận".
    - 13 lịch chọn ngày viết hoa ("Tháng 2 năm 2027") — đã sửa bằng `FreevaMaterialLocalizations` (kế thừa `MaterialLocalizationVi`, chỉ đổi `formatMonthYear`).
    - 14 bật cờ `apple_sign_in` (TestFlight trước), `google_sign_in` giữ tắt tới trước khi phát hành chính thức. Việc vận hành trên web admin của server TestFlight dùng, không đổi code.
  - Chưa chạy lần này: chuyển tiền, danh sách giao dịch và tìm kiếm, gợi ý danh mục khi có ghi chú, thẻ Nhận định (cần thêm dữ liệu), định kỳ, thông báo, nhập CSV, PIN/Face ID, nút Apple khi bật cờ.

### BE-P6-002 / MOB-P6-004 — Onboarding làm lại: thu nhập theo khoảng, Hoàn tất, ví / PIN / ngân sách vào trong app
- Status: done — 2026-12-04 (BE `099e850`, mobile `8b3e6e4`, PR #149)
- Module: 01, 02, 07, 09
- Gate: v1
- Depends: MOB-P3-012
- DoD:
  - Thiết kế owner duyệt trên canvas (bản 184–190): [A3-onboarding-three-questions.md](../docs/brand/patterns/A3-onboarding-three-questions.md).
  - BE: thu nhập khai báo lưu theo khoảng (`declaredIncomeMinMinor` / `declaredIncomeMaxMinor`, migration chuyển số cũ thành [x, x]), `declaredIncome` trên hồ sơ có `midpointMinor`, `PUT /profile/declared-income` thay `/profile/monthly-income`. Sáu mục tiêu sử dụng (`track`, `budget`, `save`, `debt`, `assets`, `habits`), `onboarding.maxGoals` tối đa 6. Loại mục tiêu thêm `children`, `business`, `health`. Cấu hình `onboarding.incomeBandsVnd` thay `onboarding.incomeSuggestionsVnd`. Export, OpenAPI, test unit + integration.
  - App: ba câu theo board mới, "Khác" có tên mục tiêu, màn Hoàn tất. Bỏ bước ví, PIN, Face ID và gợi ý ngân sách khỏi onboarding. Tổng quan: checklist "Thêm ví đầu tiên", sheet "Đặt ngân sách tháng" một lần. Cá nhân chọn khoảng thu nhập. Câu A1.2, A2.5, A2.6 theo canvas.
  - Golden sáng/tối, đối chiếu board, test luồng và 320 pt.
- Verification 2026-12-04: backend 670 unit + 285 integration pass; `flutter analyze` sạch, 1247 test pass. Golden sáng/tối cho cả năm màn ba câu + Hoàn tất (`test/features/auth/goldens/a1_a3_*`, thêm bản tối và hai bản 320 pt × 1.3 ngày này); đối chiếu board ObGoals3, ObIncome, ObSavingOther, ObDone: khớp, Hoàn tất lệch ~10 px so với board ngoài thanh trạng thái. Chưa chạy trên thiết bị thật với backend thật.
- Note: nếu production đã lưu `onboarding.maxGoals` = 1 hoặc 2 trên web admin thì onboarding vẫn giới hạn ở số đó tới khi staff sửa lại.
- Note: 2026-11-19 board I.3 Mục tiêu mới thêm ba chip Con cái, Kinh doanh, Sức khỏe theo app.

### BE-P6-004 / MOB-P6-007 — Huỷ token Apple khi xoá tài khoản
- Status: in review — 2026-12-13 (nhánh `feat/MOB-P6-007-apple-token-revoke`)
- Module: 01, 22
- Gate: v1
- Depends: MOB-P6-006
- DoD: Apple yêu cầu app có đăng nhập Apple và xoá tài khoản thì huỷ token khi xoá (guideline 5.1.1(v)). Xoá từ app và từ link email đều huỷ. Không có khoá `.p8` thì đăng nhập vẫn chạy.
- Làm:
  - App gửi `authorizationCode` của sheet Apple kèm `POST /auth/oauth/login`.
  - Backend: `AppleTokens` ký client secret ES256 bằng khoá `.p8`, đổi mã lấy refresh token, lưu mã hoá (`OAuthIdentity.refreshTokenEncrypted`, `clientId`; migration `20261213090000_oauth_refresh_token`). Xoá tài khoản đọc token trước khi xoá, gọi `/auth/revoke` sau khi commit; lỗi chỉ ghi log. OpenAPI, README, threat model, `render.yaml`, `.env.example`, hướng dẫn tạo khoá ở [staging.md](../docs/infrastructure/staging.md#sign-in-with-apple-be-p6-004).
  - Owner: tạo khoá Sign in with Apple, đặt ba biến `APPLE_SIGN_IN_*` trên Render.
  - Ký iOS: đổi `DEVELOPMENT_TEAM` từ `K6PQF8DYGA` (team công ty) sang `2JR7MV87X6`, team chứa app Freeva trên App Store Connect (Apple ID app `6843268646`); Universal Links (`apple-app-site-association` trên web) đổi tiền tố theo.
  - TestFlight (2026-12-13): ký bằng App Store Connect API key (chứng chỉ phân phối cloud). Bản 0.0.1 (1) trỏ nhầm `freeva-api-staging` (đang bị tạm ngưng); bản 0.0.1 (2) trỏ `https://freeva-api.onrender.com`. Đăng nhập Apple cần `freeva-api` đã deploy PR #181 và có ba biến `APPLE_SIGN_IN_*`.

### PRD-P6-010 — Chính sách và điều khoản theo luật bảo vệ dữ liệu cá nhân mới
- Status: in progress — 2026-12-16 (nhánh `feat/PRD-P6-010-consent-legal-2026`, cắt từ `develop`).
- Module: 21
- Gate: v1
- Depends: PRD-P6-001
- DoD: [privacy-policy](../docs/legal/privacy-policy.md) và [terms-of-service](../docs/legal/terms-of-service.md) (vi + en) theo Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 và NĐ 356/2025/NĐ-CP (thay NĐ 13/2023): dữ liệu tài chính là dữ liệu nhạy cảm; đồng ý tách theo mục đích và rút được trong app; chuyển dữ liệu ra nước ngoài; thông báo vi phạm; trẻ em; bỏ chỗ ghi sai hosting. Chỗ chưa chốt để trong ngoặc vuông. Bản sao `apps/mobile/assets/legal/` trùng nguồn. [privacy-compliance](../docs/architecture/privacy-compliance.md) dùng căn cứ mới.
- Note: không phải tư vấn pháp lý; luật sư đối chiếu trước khi lên store. Hồ sơ DPIA/CTIA, quy trình báo vi phạm, cổng tuổi và chọn hosting production là việc riêng.

### BE-P6-005 / MOB-P6-010 — Màn cho phép dùng dữ liệu và rút đồng ý
- Status: done — 2026-12-17 (board V duyệt 2026-12-16)
- Module: 21, 12
- Gate: v1
- Depends: PRD-P6-010
- DoD: màn "Trước khi bắt đầu" cho người mới và cho người cũ một lần, mỗi khi tăng phiên bản đồng ý; một phần cần thiết (thông báo) và hai công tắc tuỳ chọn mặc định tắt: Gợi ý thông minh, Cải thiện app. Cá nhân → Quyền riêng tư: bật/tắt có hiệu lực ngay, ngày đồng ý, nút "Ngừng cho phép xử lý dữ liệu" (khóa dữ liệu, không xóa tài khoản; màn "Freeva đang tạm dừng" có Cho phép lại, Xuất dữ liệu, Đăng xuất, Xóa tài khoản), xuất dữ liệu, xoá tài khoản. Lịch sử đồng ý chỉ ghi thêm, có trong xuất dữ liệu. Tắt "Cải thiện app" dừng báo lỗi và số liệu sử dụng trên máy. OpenAPI, migration, test BE, widget và golden. Board và pattern duyệt trước khi code.

### MOB-P6-011 / BE-P6-006 — Ngôn ngữ mặc định theo hệ thống
- Status: in review — 2026-12-17 (nhánh `feat/MOB-P6-011-system-language`, cắt từ `develop`).
- Module: 01, 02
- Gate: v1
- Depends: MOB-P1-007
- DoD: màn chưa đăng nhập dùng ngôn ngữ máy (tiếng Việt thì vi, còn lại en), đổi ngôn ngữ máy thì app đổi theo khi chưa có hồ sơ; tài khoản mới (email hoặc Google/Apple) lưu ngôn ngữ máy lúc tạo; tài khoản cũ và lựa chọn ở Cài đặt → Ngôn ngữ giữ nguyên.
- Làm: `resolveSystemLanguage`/`systemLanguage` (`core/l10n/system_language.dart`); `ProfileViewModel.followSystemLanguage`; đăng ký và OAuth gửi `locale` tùy chọn (`vi`|`en`, thiếu = vi); OpenAPI cập nhật.
- Verification 2026-12-17: backend auth 106 test pass, tsc sạch; `flutter analyze` sạch, test mobile pass. Chưa chạy trên máy thật hay simulator.

### MOB-P6-020 / BE-P6-009 — Sửa bảy lỗi từ lần rà soát 24/12
- Status: in review — 2026-12-24 (nhánh `fix/MOB-P6-020-review-top-bugs`, cắt từ `develop`).
- Module: 01, 02, 03, 08, 09, 10
- Gate: v1
- Depends: MOB-P6-010, MOB-P6-017, MOB-P6-018, MOB-P6-019
- DoD: thiết lập lần đầu không lưu gì trước khi đồng ý xử lý dữ liệu; đăng nhập lại mà mất PIN thì được mời đặt lại, Cá nhân ghi đúng trạng thái PIN và số thông báo đang bật; Định kỳ và Tổng quan dùng cùng mốc cho số cần trả; chuyển ví, trả thẻ, trả nợ vay chọn được ngày; khoản chi từ hóa đơn giữ tên hóa đơn; nút + ở Định kỳ dùng được ngay; Tài sản ròng tách tiền cho mượn khỏi Ví và ghi đúng tỉ lệ nợ.
- Làm: backend ghi tên quy tắc vào giao dịch và thêm `lentMinor` vào `/reports/net-worth/history` (OpenAPI); còn lại ở app. Khoản đã ghi trước đây không có tên thì giữ nguyên.
- Verification 2026-12-24: `flutter analyze` sạch, 1555 test mobile pass; backend 736 unit và 315 integration pass, tsc và eslint sạch. Đã chạy cả bảy chỗ trên simulator iPhone 17 với backend cục bộ (riêng trả thẻ chỉ qua test, dùng chung form chuyển ví). Chưa chạy trên máy thật.

### MOB-P6-029 — Giao diện ngày lễ, đợt 2: Năm mới, 30/4 và 2/9, Trung thu, Giáng sinh
- Status: in progress — 2026-12-26 (nhánh `feat/MOB-P6-027-tet-season-ui`, tiếp đợt 1).
- Module: 01
- Gate: v1
- Depends: MOB-P6-027
- DoD: màn chờ và đầu trang Tổng quan mặc cảnh của bốn dịp còn lại (sáng, tối) theo board trang 16; 30/4 dùng chung cảnh với 2/9, tên ngày riêng; lời chào Năm mới theo năm của ngày chính (30/12/2026 đã là 2027); đủ ba mức theo sức máy như Tết; tuyết, tia vàng, đèn trời không che chữ.
- Note: màn chờ Năm mới và Trung thu là cảnh đêm ở cả nền sáng, chữ và thanh trạng thái đổi sang màu sáng. Vẽ thêm bốn board tối còn thiếu (màn chờ Quốc khánh, Giáng sinh; Tổng quan Năm mới, Quốc khánh).
- Verification 2026-12-26: `flutter analyze` sạch, 1695 test mobile pass; golden từng dịp (sáng, tối) so cạnh board. Bản xem thử ép ngày chạy trên iPhone 17 ảo và Android 11 ảo (2 GB RAM, ghép tạm với `MOB-P6-028`); máy nhỏ 320 và 360 xem bằng ảnh test. Chưa xem với tài khoản thật, chưa chạy trên máy thật.
- Còn lại: đo trên máy Android yếu thật trước khi phát hành (chung với MOB-P6-027).

### MOB-P6-027 / BE-P6-015 — Giao diện ngày lễ, đợt 1: khung dùng chung và Tết
- Status: in progress — 2026-12-26 (nhánh `feat/MOB-P6-027-tet-season-ui`, cắt từ `develop`).
- Module: 01, 22
- Gate: v1
- Depends: BE-P5-E08, MOB-P6-022
- DoD: trong dịp Tết, màn chờ và đầu trang Tổng quan mặc cảnh Tết (sáng, tối) theo board trang 16; ngày bắt đầu, kết thúc lấy từ cấu hình `season.schedule`, danh sách trống là tắt cho mọi người; công tắc "Trang trí ngày lễ" ở Cá nhân; ba mức theo sức máy (đủ, nhẹ, ảnh tĩnh), khung hình chậm thì hạ mức tới hết dịp; đứng yên khi tiết kiệm pin, máy nóng, giảm chuyển động; dừng khi cuộn qua hoặc sang màn khác.
- Note: owner chốt 2026-12-26: Tết và Trung thu cho app tiếng Việt hoặc máy vùng VN; 30/4 và 2/9 chỉ máy vùng VN; Năm mới và Giáng sinh cho mọi người; không có lời chào "sắp đến". Năm dịp còn lại: `MOB-P6-029`.
- Verification 2026-12-26: `flutter analyze` sạch, 1677 test mobile pass (golden Tết so cạnh board); 58 test app-config, `tsc`, `eslint` của module sạch. Simulator iPhone 17: bản xem thử ép ngày mùng 1 (sáng, tối, cuộn trang) và app thật mở tới màn đăng nhập.
- Còn lại: đo trên máy Android yếu thật trước khi phát hành (ngưỡng RAM và khung hình là số tạm).
- Android: build được cùng `MOB-P6-028` (đã gộp từ `develop`). Kênh báo tiết kiệm pin mới có test bằng bản giả.

### MOB-P6-028 — Bản Android build lại được
- Status: in progress — 2026-12-26 (nhánh `fix/MOB-P6-028-android-build`, cắt từ `develop`).
- Module: 22
- Gate: v1
- Depends: none
- DoD: `flutter build apk` chạy được bằng Flutter 3.47, không cần cờ bỏ qua kiểm tra phiên bản; app mở được trên Android.
- Note: Gradle 8.7 → 9.3.1, Android Gradle Plugin 8.6.1 → 9.1.1, Kotlin 1.9.25 → 2.3.20; NDK theo Flutter. App hỗ trợ từ Android 11 trở lên, target Android 17 (API 37). Lỗi có từ trước vì CI không build Android. `local_auth_android` 1.0.47 → 1.0.56 vì bản cũ không build được với bộ này. Bản debug cần quyền mạng nội bộ để gọi API local trên Android 17 (xem README mobile).
- Verification 2026-12-26: `flutter build apk` debug và release chạy được; `flutter analyze` sạch, 1657 test pass. Android ảo 11 với API local: mở tới màn chào mừng. Android ảo 17 với API local: đăng nhập, đặt mã PIN, mở lại và mở khoá, link `freeva://record`, màn hình lớn xoay ngang; widget có trong danh sách của máy. Bản release mở được trên Android 17, dừng ở màn chưa tải được cài đặt vì staging đang tạm ngưng. `MainActivity.kt` của `MOB-P6-027` biên dịch được với Android Gradle Plugin 8.13.2, chưa thử lại với 9.1.1. Chưa thử vân tay, thông báo đẩy và máy thật.
- Còn lại: bản release còn ký bằng debug key (`SEC-P6-002`).

### MOB-P6-026 — "Ẩn số dư" che cả ngân sách
- Status: in review — 2026-12-26 (nhánh `fix/MOB-P6-026-budget-hidden-balances`, cắt từ `develop`).
- Module: 06, 01
- Gate: v1
- Depends: MOB-P6-024
- DoD: bật "Ẩn số dư" thì màn Ngân sách (hạn mức tháng, hạn mức danh mục, còn lại, vượt) và ô "Đã chi tháng" ở Tổng quan không còn số tiền, kể cả nhãn cho trình đọc màn hình; phần trăm vẫn hiện; số người dùng đang gõ ở ô nhập hạn mức không che.
- Note: owner chốt 2026-12-26 ở `MOB-P6-025` (hộp thư thông báo che mọi số tiền, gồm cả ngân sách); task này không phụ thuộc code của task đó.
- Verification 2026-12-26: `flutter analyze` sạch, 1643 test mobile pass; golden `overview_hidden` tạo lại. Chưa chạy trên simulator hoặc máy thật.
- Còn lại: màn Chi tiêu tháng, Báo cáo, thẻ ngân sách trên Tổng quan và một số màn khác vẫn hiện số khi ẩn; owner chốt 2026-12-26 dừng ở hai chỗ này.

### MOB-P6-025 / BE-P6-014 — Hộp thư thông báo theo thiết kế
- Status: in review — 2026-12-26 (nhánh `feat/MOB-P6-025-notification-inbox`).
- Module: 17
- Gate: v1
- Depends: BE-P2-E05, MOB-P3-006, MOB-P6-019
- DoD: màn Thông báo theo board N.7, N.8 (`Inbox3`, `Inbox3Empty`): chia Hôm nay / Hôm qua / Trước đó, icon và màu theo loại, tin chưa đọc nền xanh nhạt + chấm, giờ hoặc ngày, nút "Đánh dấu đã đọc" có icon, nút cài đặt; dòng có tên thật và số tiền (thẻ, nợ, hóa đơn, ngân sách), không tra được thì giữ câu chung; nút "Ghi chi" và "Ghi đã trả" ngay trên dòng; mọi số tiền che khi ẩn số dư (owner chốt 2026-12-26). Server thêm `ruleId` vào tin "định kỳ sắp chạy". Canvas và bản lưu trong repo khớp nhau.
- Verification 2026-12-26: `flutter analyze` sạch; `flutter test` 1653 pass (có golden hộp thư sáng, tối, trống); backend `jest` 788 pass, `eslint` và `tsc` của module notifications sạch; canvas khớp 260/260 file. Chạy trên iOS Simulator (iPhone 17) với API local: tên và số tiền, che số, "Ghi đã trả", "Đánh dấu đã đọc", nút cài đặt, kéo để tải lại (che tiền hóa đơn, ngân sách và màu vàng cam của mốc ngân sách thêm sau lượt này, mới có test). Chưa chạy tay: "Ghi chi", nhóm Hôm qua / Trước đó (có test). Chưa chạy test tích hợp backend, chưa thử Android.

### MOB-P6-024 / BE-P6-013 — Bảng mốc ngân sách và email mới
- Status: in review — 2026-12-25 (nhánh `fix/MOB-P6-024-budget-sheet-email-design`).
- Module: 06, 01
- Gate: v1
- Depends: MOB-P6-023
- DoD: bảng mốc ngân sách có tiêu đề "Thông báo khi chạm ngân sách", bỏ dòng "Chọn tối đa 4 mốc" (giới hạn vẫn giữ); bốn email (xác thực, đặt lại mật khẩu, xoá tài khoản, báo sắp xoá tài khoản tạm ngưng) có logo, tiêu đề, nút và chữ ký, kèm bản chữ thường, tiếng Việt và Anh.
- Verification 2026-12-25: `flutter analyze` sạch, 1639 test mobile pass (ba test sai PIN quá 30 giây khi máy đang tải nặng, chạy lại với giới hạn dài hơn thì pass); server 788 unit + 323 integration, tsc và eslint sạch. Gửi sáu email Việt/Anh qua Mailhog và xem bản HTML trên trình duyệt; email báo sắp xoá chỉ kiểm tra qua test.
- Còn lại: chưa xem email trong Gmail, Outlook và Apple Mail thật.

### MOB-P6-023 / BE-P6-012 — Khoá app, danh mục, hạn thẻ tín dụng, nút ẩn số tiền
- Status: in review — 2026-12-24 (nhánh `fix/MOB-P6-023-home-hide-amounts-card-cycle`).
- Module: 01, 02, 03, 04, 08
- Gate: v1
- Depends: MOB-P6-022
- DoD: hết phiên là phải nhập lại mật khẩu (hoặc Apple/Google) khi chưa đặt PIN, sau đó gợi ý PIN/Face ID; tạo mới luôn là danh mục chính, danh mục con thêm/sửa/xoá ngay trong đó, theo màu cha, có emoji tuỳ chọn; thẻ có ngày chốt và ngày đến hạn chỉ nhắc phần còn lại của kỳ đã chốt, trả đủ thì hiện đã trả, quá ngày thì hiện quá hạn (app, thông báo, "Cần trả"); nút ẩn số tiền chỉ ở màn chính, nằm cạnh số tổng; nút mở thêm ở Tổng quan nằm giữa; màn chờ, màn khoá và gợi ý PIN theo ngôn ngữ đã chọn trong app (lưu trên máy, giữ cả sau khi đăng xuất, tài khoản mới nhận đúng ngôn ngữ đó); hộp hỏi quyền của iOS có bản Anh và Việt; bản sao file sao kê và ảnh đại diện được xoá ngay sau khi đọc; các lần ghi cài đặt cùng lúc không đè nhau.
- Deploy: backend trước app; migration `20261224000000_subcategory_parent_color` (chỉ điền màu còn trống).
- Mất mạng (chưa đặt PIN): cùng cửa sổ 3 ngày như PIN. Tài khoản mật khẩu được kiểm tra trên máy bằng bản băm (PBKDF2, trong Keychain/Keystore, bỏ khi đặt PIN); Apple/Google dùng khoá màn hình của điện thoại. Máy đăng nhập từ trước bản này cần có mạng một lần, và ngôn ngữ chỉ được nhớ từ lần mở khoá đầu tiên.
- Verification 2026-12-24: `flutter analyze` sạch, 1637 test mobile pass; backend 768 unit và 319 integration pass, tsc và eslint sạch. Đã chạy trên simulator iPhone 17 với backend cục bộ: đăng ký, khoá lại khi mở app, sai/đúng mật khẩu lúc tắt server, gợi ý PIN, tạo danh mục có emoji và danh mục con, mở danh mục con, thẻ chốt ngày 5 hạn 25 (còn 1 ngày → trả → đã trả kỳ này), ẩn số dư, máy tiếng Anh + app tiếng Việt thì màn chờ, màn khoá, gợi ý PIN và màn đăng ký sau khi đăng xuất hiện tiếng Việt; chọn ảnh và file CSV xong thư mục tạm trống. Chỉ qua test: mở khoá offline của Apple/Google, thẻ quá hạn, lưu/ẩn/xoá danh mục con. Chưa chạy trên máy thật.
- Danh mục mặc định theo ngôn ngữ tài khoản: server đổi tên khi tải danh mục và ngay khi lưu ngôn ngữ (kể cả "Lãi vay"); danh mục người dùng đã đổi tên hoặc tự tạo giữ nguyên; tên trùng thì không đổi. Nhập CSV vẫn ghép được theo tên tiếng kia. Tài khoản đang để tiếng Anh sẽ được đổi ở lần mở app đầu tiên sau khi deploy server. Kiểm tra: 772 unit + 322 integration server, 1638 test mobile; simulator đổi Việt → Anh → Việt thấy danh sách giao dịch và danh mục đổi theo.
- Email xác thực, đặt lại mật khẩu, xoá tài khoản viết theo ngôn ngữ tài khoản (777 unit + 323 integration server; gửi thử ba email tiếng Anh qua Mailhog).
- Trang mở từ link trong email (web và trang dự phòng của API) theo ngôn ngữ của email: email tiếng Anh thêm `lang=en` sau dấu `#`, trang vẫn tĩnh, app đã cài vẫn mở link như cũ. Kiểm tra: 780 unit + 323 integration server, 15 test web, 1639 test mobile; mở thử trên trình duyệt với link lấy từ email (xác thực chạy trọn, xoá tài khoản chỉ mở tới màn xác nhận).
- Còn lại: phần còn lại của trang web (trang chủ, Hỏi đáp, form Xoá tài khoản, Điều khoản, Riêng tư) chỉ có tiếng Việt.

### MOB-P6-022 / BE-P6-011 — Tám điểm UI/UX từ lần rà soát 24/12
- Status: in review — 2026-12-24 (cùng nhánh `fix/MOB-P6-020-review-top-bugs`).
- Module: 01, 03, 04, 05, 07, 08, 14, 15
- Gate: v1
- Depends: MOB-P6-021
- DoD: Lịch mở được từng khoản, ghi đã trả tại chỗ, có phần sắp tới; Trả thẻ có bảng riêng với số gợi ý; Hay dùng xếp theo số lần dùng và không chọn sẵn; màu ngân sách theo mức đã dùng giống nhau ở mọi màn; dự báo bỏ khoản chi lớn khi chưa có lịch sử, không hiện phần trăm vô nghĩa; thanh chọn, màn trống, nút chính dùng chung một kiểu; người mới tạo ví thẳng từ màn ghi; trình đọc màn hình đọc nút một lần, dòng cài đặt là nút, biểu đồ giữ dấu âm. Khớp board `CurCalendar`, `CurCalendarDay`, `WPayCard`.
- Verification 2026-12-24: `flutter analyze` sạch, 1609 test mobile pass; backend 746 unit và 317 integration pass, tsc và eslint sạch. Đã chạy trên simulator iPhone 17 với backend cục bộ: Lịch, Trả thẻ, ghi chi, Tổng quan, Báo cáo, màn trống Định kỳ. Chỉ qua test: ghi đã trả từ Lịch, tạo ví của người mới, dự báo với khoản lớn, bản tiếng Anh, chế độ tối. Chưa chạy trên máy thật, chưa nghe bằng VoiceOver/TalkBack.

### MOB-P6-021 / BE-P6-010 — Sửa bảy lỗi nhỏ từ lần rà soát 24/12
- Status: in review — 2026-12-24 (cùng nhánh `fix/MOB-P6-020-review-top-bugs`).
- Module: 01, 02, 03, 08, 10, 11, 14
- Gate: v1
- Depends: MOB-P6-020
- DoD: khoản vay trả không đủ lãi có cảnh báo (vẫn lưu được) và nói vì sao chưa có lịch trả; ví mặc định theo khoản thu/chi gần nhất, không theo trả thẻ hay chuyển ví; bấm thông báo mở đúng màn, thông báo ngân sách ghi tên tháng, chuông có dấu chưa đọc; tắt gợi ý thì không còn dự báo; câu lỗi ở form mục tiêu và đăng nhập mất khi sửa, mật khẩu được giữ; ví và giao dịch chờ tự thử lại khi app đang mở; các bảng ở Đầu tư, Vay nợ, "Nợ gồm" thẳng lề.
- Verification 2026-12-24: `flutter analyze` sạch, 1578 test mobile pass; backend 741 unit và 316 integration pass, tsc và eslint sạch. Đã chạy trên simulator iPhone 17 với backend cục bộ, trừ lỗi ở form mục tiêu, thông báo hóa đơn/thẻ và push (chỉ qua test). Chưa chạy trên máy thật.

### MOB-P6-019 — Nút "Ghi đã trả", tiến độ từng danh mục, số phải trả của thẻ
- Status: in review — 2026-12-23 (nhánh `feat/MOB-P6-019-clear-pay-and-limits`, cắt từ `develop`).
- Module: 03, 07, 08
- Gate: v1
- Depends: MOB-P6-018, MOB-P3-009, MOB-P3-001
- DoD: nút ở Định kỳ đọc ra là hành động; Ngân sách cho biết danh mục nào sắp vượt hoặc đã vượt; chi tiết thẻ có trả góp chỉ có một số phải trả kỳ này, phần còn lại ghi rõ trả ở kỳ sau. Khớp board `RecList`, `MgBudget`, `WCredit`.
- Verification 2026-12-23: `flutter analyze` sạch, 1532 test mobile pass, golden sáng/tối đối chiếu board. Không đổi backend. Chưa chạy trên simulator hoặc máy thật.

### MOB-P6-018 / BE-P6-008 — Gộp các màn chi tiêu còn ba
- Status: in review — 2026-12-23 (nhánh `feat/MOB-P6-018-merge-spending-screens`, cắt từ `develop`; board trang 16 owner duyệt 2026-12-23).
- Module: 07, 14
- Gate: v1
- Depends: MOB-P5-E06, MOB-P2-E08
- DoD: Chi tiêu tháng, Báo cáo, Ngân sách mỗi màn trả lời một câu hỏi và không lặp số; mọi lối vào màn cũ dẫn tới màn mới; khớp board sáng/tối, dùng được ở 320 pt và chữ lớn.
- Làm:
  - Backend: báo thiếu tiền tính cả chi hằng ngày (owner chốt 2026-12-23), một số cho Tổng quan và Chi tiêu tháng; `Pace.expectedShortfall` (ngày và mức thiếu nhiều nhất, tách khoản phải trả, sắp nhận, chi hằng ngày); OpenAPI.
  - App: `/spending` nhận phần Phân tích và Dự báo; Báo cáo sắp lại, nhận `?on=`; Ngân sách thay thẻ tiến độ bằng dòng dẫn sang Chi tiêu tháng; gỡ `InsightsPage`, `SpendForecastPage`, `MonthReviewPage` và phần chỉ các màn đó dùng.
- Verification 2026-12-23: backend 736 unit pass, tsc và eslint (`pace`) sạch; `flutter analyze` sạch, toàn bộ test mobile pass; golden đối chiếu board `Mg*`. Đã chạy trên simulator iPhone 17 với backend cục bộ (sáng/tối, có và không có thẻ thiếu tiền); sửa: nhãn dự báo đè nét đứt cuối tháng, phần trăm lệch 87/88 giữa hai nhóm, màn không tải lại khi quay về. Integration backend 311/312, test gửi email lỗi một lần, chạy lại 2 lần đều 35/35. Chưa chạy trên máy thật.

### MOB-P6-017 / BE-P6-007 — Onboarding hai bước, Tổng quan theo mục đích
- Status: in review — 2026-12-23 (nhánh `feat/MOB-P6-017-onboarding-two-steps`, cắt từ `develop`; board owner duyệt 2026-12-23).
- Module: 01, 02
- Gate: v1
- Depends: MOB-P6-005, MOB-P6-009
- DoD: onboarding hai bước (mục đích; tiền tệ chọn sẵn theo máy kèm ngân sách tháng), "Thiết lập sau" và quay lại được; Tổng quan xếp nút và ô theo mục đích, hiện một việc kế tiếp; mục đích sửa được ở Cá nhân; tài khoản và cài đặt cũ vẫn đọc được. Chi tiết: [mobile-onboarding-three-questions.md](../docs/architecture/mobile-onboarding-three-questions.md).
- Làm:
  - Backend: migration `20261223090000_more_currencies` (22 tiền tệ), config `onboarding.budgetOptions…`, `incomeBands…` cho mọi tiền tệ; web admin có nhãn cho khoá mới.
  - App: `BudgetStep`, `PurposeCards`, `NextStepCard`, `overview_order.dart`, `purpose_sheet.dart`; gỡ câu tiền tệ, thu nhập, mục tiêu, sheet ngân sách, mục tiêu nháp.
  - Sửa kèm: app nhận cấu hình server đổi nội dung dù `version` giữ nguyên (trước đó khoá mới không tới app đã cài); ô tiền dùng chung hiểu cả `,` và `.` là dấu thập phân (app tiếng Anh, bàn phím vùng Việt Nam gõ `1234,56` từng thành 123.456); màn Ghi giao dịch tải lỗi thì hiện lỗi và "Thử lại" thay vì báo chưa có ví; thẻ `ErrorRetry` không còn giãn hết trang; ô tiền của khoản vay có phím thập phân theo tiền tệ; tài khoản mới luôn mở vào Tổng quan, không mở ở tab tài khoản trước vừa đăng xuất.
- Verification 2026-12-23: backend 730 unit pass, integration 311/312 (`auth.integration-spec` "emails a link…" lỗi một lần, chạy lại 3/3 pass); web admin 50 test, tsc và lint sạch; `flutter analyze` sạch; 1519 test mobile, chạy chia hai phần có 3 lỗi và chạy lại theo file đều pass: hai test PIN hết 30 giây khi máy tải nặng, golden `V.6 paused` phụ thuộc thứ tự chạy (có sẵn trên `develop`), đã sửa: nạp font trước từng test để xoá bộ nhớ đệm dàn chữ, chụp lại ảnh mẫu. Simulator iPhone 17, app tiếng Anh, múi giờ Việt Nam: đi hết từ tạo tài khoản đến ghi khoản chi đầu tiên, sửa mục đích ở Cá nhân. Lỗi tải ở màn Ghi giao dịch, phím khoản vay và tab mở đầu mới kiểm bằng widget test. Chưa chạy trên máy thật và Android.

### MOB-P6-016 — Splash và màn chờ có giao diện tối
- Status: in review — 2026-12-23 (nhánh `feat/MOB-P6-016-dark-launch`, cắt từ `develop`; board `SplashDark`, `LoadSplashDark` owner duyệt 2026-12-23).
- Module: 01
- Gate: v1
- Depends: MOB-P6-013
- DoD: ở giao diện tối, splash và màn chờ dùng bản tối của board (nền navy, cảnh đêm có trăng và sao, logo chữ sáng); màn khởi động iOS/Android đổi nền tối khi máy để giao diện tối; bản sáng không đổi (golden cũ giữ nguyên); giảm chuyển động thì đứng yên. Giao diện mặc định khi mới cài là "Theo máy" (trước là Sáng), đổi được trong Cài đặt; ngôn ngữ vẫn theo máy như trước. Câu dưới logo trên splash có bản tiếng Việt.
- Làm: `LoadingScenePainter(dark:)` với bảng màu ngày/đêm, `FreevaLoadingScreen`, `SplashBackground`, `SplashBrandContent`, `AnimatedBrandSymbol` đọc độ sáng của theme; asset `freeva-logo-lockup-dark.png`; iOS `LaunchBackground.colorset`, Android `launch_background` (values, values-night, v31). Golden `splash_dark.png`, `loading_screen_dark.png`, `loading_screen_dark_small.png`.

### MOB-P6-013 — Màn chờ khi mở app và bỏ vòng xoay
- Status: in review — 2026-12-18 (nhánh `feat/MOB-P6-013-loading-screen`, cắt từ `develop`; board A0 owner duyệt 2026-12-18).
- Module: 01
- Gate: v1
- Depends: MOB-P1-004
- DoD: lúc mở app, các lớp kiểm tra đăng nhập, đồng ý xử lý dữ liệu và cấu hình máy chủ hiện màn chờ A0 (logo, "Hành trình tự do tài chính của bạn.", "Đang tải dữ liệu", cảnh núi có con đường) thay vòng xoay; giảm chuyển động thì đứng yên; màn thấp và chữ lớn không đè cảnh. Chỗ tải sâu trong app: màn sửa (khoản vay, khoản nợ, định kỳ, đầu tư, giao dịch mua bán, giao dịch, ghi giao dịch, sửa mục đồng bộ) dùng skeleton form; lịch trả khoản vay dùng skeleton dòng; chi tiết ví dùng khối thẻ + skeleton dòng; trang Điều khoản dùng skeleton chữ; xem trước lịch trả góp dùng hai dòng skeleton. Vòng xoay nhỏ giữ ở nút đang lưu, tạo nhãn, ảnh đại diện, gửi lại mục đồng bộ.
- Làm: `FreevaLoadingScreen`, `LoadingScenePainter` (`core/widgets/`), `SkeletonForm`, `SkeletonText`; asset `assets/brand/freeva-logo-lockup.png` (896 px); chuỗi `loadingTagline`, `loadingData` (vi, en). Golden 390×844 và 375×667.

### MOB-P6-012 — Ghi nhanh từ màn hình chính (widget và phím tắt icon)
- Status: in review — 2026-12-17 (nhánh `feat/MOB-P6-012-quick-record`, cắt từ `develop`).
- Module: 04, 22
- Gate: v1
- Depends: MOB-P1-004
- DoD: thêm widget "Ghi chi" / "Ghi thu" (iPhone: màn hình khoá; Android: màn hình chính) và nhấn giữ icon app có "Ghi khoản chi", "Ghi khoản thu"; bấm vào mở thẳng màn Ghi giao dịch đúng loại. Widget không hiện số liệu nào. Đang khoá thì hỏi PIN/Face ID trước rồi mới mở màn ghi; chưa đăng nhập thì không mở.
- Làm:
  - App: `QuickRecordLink` + `QuickRecordLinkParser` (`freeva://record[?type=income|expense]`, chỉ đúng hai đích); `DeepLinkService.pendingRecord` giữ trong bộ nhớ, bỏ link lặp trong 2 giây (một số máy phát lại link mở app); `AuthLinkHost` mở `/record` khi app đã mở khoá, chờ khi đang khoá, bỏ khi chưa đăng nhập, không chồng thêm khi màn ghi đã mở; `quick_actions` đăng ký hai phím tắt theo ngôn ngữ app.
  - Android: `QuickRecordWidgetProvider` (4x1, co giãn ngang), màu theo token, có bản tối, vi/en.
  - iPhone: widget extension `FreevaQuickRecordWidget` (WidgetKit) chỉ có widget màn hình khoá, hai cái riêng "Ghi chi" và "Ghi thu" (tròn và chữ nhật, biểu tượng Freeva một màu, dấu − cho chi, + cho thu). Không có cỡ trên màn hình chính: tốn chỗ và không hiện được icon app (owner chốt 2026-12-17). Không dùng App Group vì không chia sẻ dữ liệu.
  - Nâng iOS tối thiểu 15.0 lên 16.0 (owner yêu cầu 2026-12-17): app không còn cài được trên iPhone chạy iOS 15; ghi vào ghi chú phát hành.
  - Owner: không cần cấu hình thêm trên portal Apple (extension cùng team, bundle id `com.vanhuy.freeva.QuickRecordWidget`); khi build TestFlight Xcode tự ký extension nếu tài khoản có quyền tạo App ID.
- Ngoài phạm vi: widget ngân sách hoặc số dư (cần đẩy dữ liệu sang widget, App Group và công tắc ẩn số tiền).

### MOB-P6-009 — Người dùng mới đưa tài chính hiện có vào app dễ hơn (A4)
- Status: in review — 2026-12-16 (nhánh `feat/MOB-P6-009-first-run-setup`, cắt từ `refactor/color-roles` vì cần token màu theo nhóm).
- Module: 01, 02, 04, 12
- Gate: v1
- Depends: MOB-P6-003
- DoD: board A4 owner duyệt 2026-12-16 (ObHome, ObHomeBudget, ObWallets, ObWalletsFilled, ObImport, BHomeQuickOpen, DebtWalletPick, DebtAddExisting, DebtPayRecordOnly). App và board khớp.
- Làm:
  - "Bắt đầu nào" theo mục tiêu onboarding: ai cũng có Thêm các ví, Ghi khoản chi đầu tiên, Khoá app bằng PIN; mục tiêu Trả nợ thêm "Ghi khoản nợ đang có", Theo dõi tài sản thêm "Thêm tài sản đang có" (hai dòng có "Không có", lưu trên máy), Kiểm soát ngân sách thêm "Đặt ngân sách tháng", Tiết kiệm thêm "Đặt mục tiêu tiết kiệm". Sheet ngân sách tự mở chỉ cho người chọn Kiểm soát ngân sách.
  - "Thêm ví" mở "Ví của bạn" (`/setup/wallets`): thêm nhiều ví theo loại, "Xong" mới về. Lần "Xong" đầu mời nhập dữ liệu cũ một lần (`/setup/import`: nguồn dữ liệu, file cần có, "Nhập dữ liệu" hoặc "Bỏ qua").
  - Vay nợ cá nhân có từ trước không cần ví: `PersonalDebt.accountId`, `transactionClientId` và của khoản trả được để trống (migration `20261216090000_personal_debt_without_wallet`); tạo không ví bắt buộc `currencyCode`; trả nợ có `recordOnly` ("Chỉ ghi nhận", không cộng trừ ví). OpenAPI cập nhật.
  - Tổng quan: hàng ô nhanh thứ hai (Vay và nợ, Mục tiêu, Ngân sách, Tài sản ròng), mặc định thu gọn, nút "Xem thêm"/"Thu gọn" nhớ trên máy.
  - Khoản định kỳ: ngày hạn đầu tiên không chọn được ngày đã qua (tránh ghi bù nhiều giao dịch một lúc).
- Verification 2026-12-16: backend 690 unit + 300 integration pass, tsc và lint sạch; `flutter analyze` sạch, 1348 test pass; golden mới (ví của bạn, mời nhập dữ liệu, Bắt đầu nào theo mục tiêu, nợ không ví, ô nhanh mở) đối chiếu board: khớp. Chưa chạy trên máy thật với backend thật.

### MOB-P6-008 — Đăng nhập Google trên iPhone và Android
- Status: in review — 2026-12-15 (nhánh `feat/google-sign-in`). Chưa đăng nhập thử bằng tài khoản Google thật trên máy.
- Module: 01, 22
- Gate: v1
- Depends: BE-P1-003, MOB-P6-006
- DoD: nút "Tiếp tục với Google" ở Đăng nhập và Tạo tài khoản đăng nhập thật khi cờ `google_sign_in` bật 100% và máy là iPhone hoặc Android; cờ tắt thì báo "Sắp có". Cùng luật với Apple: không gộp tài khoản theo email, tài khoản mới lưu đồng ý điều khoản, bỏ bước xác thực email.
- Làm:
  - App: gói `google_sign_in`; `GoogleIdentity` (nonce từ server truyền vào `initialize` mỗi lần đăng nhập, `serverClientId` là client Web); `AuthRepository.signInWithGoogle` dùng chung luồng challenge → login với Apple; URL scheme (client iOS đảo ngược) trong `Info.plist`. Câu báo "email đã có tài khoản" / "chưa có tài khoản" dùng chung cho Apple và Google (`authSocial*`).
  - Google Cloud (owner, 2026-12-15): 3 OAuth client (Web, iOS `com.vanhuy.freeva`, Android debug). Chưa có client Android cho SHA-1 Play App Signing: thêm khi app lên Google Play.
  - Owner: đặt `GOOGLE_OAUTH_CLIENT_IDS` trên server = client Web (audience của token) và client iOS; đặt `GOOGLE_OAUTH_SERVER_CLIENT_ID` (client Web) và `GOOGLE_OAUTH_CLIENT_SECRET`; chuyển consent screen sang In production trước khi mở cho người dùng; bật cờ `google_sign_in` 100%.
  - Huỷ quyền Google khi xoá tài khoản: app lấy server auth code (`authorizeServer(['email'])`, tốt nhất có thể, Android có thể hiện thêm một màn đồng ý), server (`GoogleTokens`) đổi lấy refresh token, lưu mã hoá như Apple, huỷ khi xoá. Cần `GOOGLE_OAUTH_SERVER_CLIENT_ID` + `GOOGLE_OAUTH_CLIENT_SECRET` trên server; thiếu thì không giữ/huỷ, đăng nhập vẫn chạy.
  - Email: Google/Apple đã xác minh email nên tài khoản mới bỏ bước xác thực email (server chỉ nhận email khi `email_verified`).

### MOB-P6-006 — Đăng nhập Apple trên iPhone (trước bản TestFlight)
- Status: done — 2026-12-12 (PR #179, merge `330b482`). Chưa đăng nhập thử bằng Apple ID thật (chờ bản TestFlight).
- Module: 01, 22
- Gate: v1
- Depends: BE-P1-003
- DoD: nút "Tiếp tục với Apple" ở Đăng nhập và Tạo tài khoản đăng nhập thật khi cờ `apple_sign_in` bật 100% và máy là iPhone; cờ tắt thì báo "Sắp có". Không gộp tài khoản theo email. Tài khoản mới lưu đồng ý điều khoản. Phiên có tên thiết bị.
- Làm:
  - Backend: `POST /auth/oauth/login` nhận `termsAccepted`, `device`; trả `created`; 409 `OAUTH_EMAIL_IN_USE` khi email đã có tài khoản, 409 `OAUTH_TERMS_REQUIRED` khi tạo mới mà chưa đồng ý điều khoản (không tạo gì). `GET /app-config/public` thêm `flags` chỉ gồm `apple_sign_in`, `google_sign_in` (true khi bật 100%); lưu cờ xoá cache cấu hình công khai. OpenAPI cập nhật.
  - App: gói `sign_in_with_apple`, entitlement `com.apple.developer.applesignin`; `AppleIdentity` (sheet Apple, nonce từ server), `AuthRepository.signInWithApple`, banner lỗi ở hai màn, Apple ID chưa có tài khoản từ Đăng nhập thì chuyển sang Tạo tài khoản; tài khoản Apple mới bỏ bước xác thực email. Web admin: chú thích cờ Apple; board AdConfig, AdConfigEdit, pattern A.
  - Owner: đặt `APPLE_OAUTH_CLIENT_IDS=com.vanhuy.freeva` trên server; bật Sign in with Apple cho App ID; bật cờ `apple_sign_in` 100%.
- Huỷ token Apple khi xoá tài khoản: `BE-P6-004` / `MOB-P6-007`.

### MOB-P6-005 / BE-P6-003 — Chọn tiền tệ trước câu thu nhập và mục tiêu trong onboarding
- Status: done — 2026-12-11 (PR #175, merge `15d6930`)
- Module: 01, 02
- Gate: v1
- Depends: BE-P6-002 / MOB-P6-004
- DoD: trước câu 2 (Thu nhập) có bước chọn tiền tệ của tài khoản (mặc định theo server, đổi được). Khoảng thu nhập và ô "Số tiền" ở câu 3 dùng tiền tệ đã chọn; mốc khoảng cấu hình theo từng tiền tệ thay cho chỉ VND (`onboarding.incomeBandsVnd`). Thiết kế qua canvas trước khi code.
- Note: owner chốt 2026-11-19 làm sau. Hiện tài khoản mới mặc định VND nên khoảng "triệu" đúng; tài khoản đổi sang tiền tệ khác vẫn thấy khoảng theo triệu đồng.
- Thiết kế: owner duyệt 2026-12-11 (canvas bản 296–302: board mới `ObCurrency` "A3 · 2. Tiền tệ", tiến độ /4, ký hiệu ở ô Số tiền). Spec [2026-12-11-onboarding-currency-design.md](../docs/superpowers/specs/2026-12-11-onboarding-currency-design.md), plan [2026-12-11-onboarding-currency.md](../docs/superpowers/plans/2026-12-11-onboarding-currency.md).
- Làm:
  - Backend: seed 8 tiền tệ (VND, USD, EUR, JPY, KRW, CNY, SGD, THB) với `Currency.sortOrder`; cột `User.declaredIncomeCurrencyCode` (điền theo tiền mặc định cho thu nhập đã khai; check cùng có hoặc cùng trống). `PATCH /profile/onboarding` nhận `currencyCode` (đặt tiền mặc định, tăng `version`), khoảng thu nhập lưu theo tiền gửi kèm; `GET /profile` và export trả `declaredIncome.currencyCode`; xem trước mục tiêu chỉ tính "% thu nhập" khi cùng tiền. Migration `20261211090000_onboarding_currency`. Config `onboarding.incomeBands{Usd,Eur,Jpy,Krw,Cny,Sgd,Thb}` (+ nhãn web admin).
  - App: câu 2 Tiền tệ (`CurrencyStep`, `CurrencyList`), tiến độ /4, nhãn khoảng theo tiền ("1.000 – 2.500 $"; VND vẫn "triệu"), ký hiệu ở ô Số tiền; đổi tiền xoá khoảng và số tiền đã chọn; tiền không có mốc thì bỏ câu thu nhập. Cá nhân: dòng thu nhập theo tiền lúc khai, sheet thu nhập theo tiền hiện tại, sheet tiền tệ dùng cùng danh sách. Gợi ý ngân sách và "% thu nhập" của mục tiêu chỉ khi cùng tiền.
- Verification 2026-12-11: backend 671 unit + 292 integration pass (có test giữ dòng user để kiểm tra đổi tiền tệ và xoá tài khoản giữa lúc lưu); `flutter analyze` sạch, 1267 test pass; golden `a1_a3_currency` sáng/tối/320 pt đối chiếu board ObCurrency, ObIncome, ObSaving: khớp. Chưa chạy trên thiết bị thật với backend thật.


### DS-P6-001 — Dọn design system: một thang cỡ chữ, icon, bo góc cho canvas và app; thẻ tổng phẳng
- Status: done
- Module: UI
- Gate: v1
- DoD:
  - Token: thêm `bodyL` (16/22), `iconMicro` (12), `space.1h…5h` (6, 10, 14, 18, 22); `design-system.md` ghi lại thang và bỏ mục "Nội dung và UX writing".
  - Canvas: số tiền khi nhập 40/44 (`moneyDisplay`), số tiền trên thẻ 28 (`moneyL`); nét icon mặc định Lucide, cỡ icon và bo góc về thang; màu rời về token; số liệu Tổng quan, Tài sản ròng, Tiền gửi khớp nhau; bỏ board Content & UX writing; sắp xếp lại layout trang 07 và 09.
  - App: cùng thang (số tiền nhập, cỡ chữ PIN/Welcome/chi tiết, icon, bo góc, `bodyL` thay `fontSize: 16`); thẻ tổng Đầu tư và Báo cáo theo PA1 (nền phẳng, đường giá trị, hàng số liệu có đường kẻ), thêm `core/widgets/total_card.dart`.
  - Golden sáng/tối tạo lại, test xanh.
- Note: owner chọn PA1 cho thẻ tổng ngày 2026-11-26; thẻ số dư ở Tổng quan giữ lớp wash.
