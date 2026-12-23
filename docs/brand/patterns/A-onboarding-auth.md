# Nhóm A — Onboarding và tài khoản

Trạng thái: **chốt thiết kế 2026-10-21, sửa luồng 2026-10-23** (tạo tài khoản trước câu hỏi, xác thực email bỏ qua được, PIN nhập lại, quy tắc mật khẩu), code A1 (tài khoản và bảo mật) và A2a (Welcome, Tạo tài khoản, ba câu hỏi) và A2b (Thiết lập tài chính, checklist trang chính, tên ở màn Mở khoá) xong 2026-10-23. Task: `DS-P2-004`.
Canvas: trang **06 · Onboarding và tài khoản**, khối A1, A2. 
(<https://claude.ai/artifact/SmyaVvz57doJiAM6Kn678T>, riêng tư). Spec chung:
[design-system.md](../design-system.md).

## Màn chờ khi mở app (A0, duyệt 2026-12-18, `MOB-P6-013`)

Board `LoadSplash`, hàng **A0** trang 06. Thay vòng xoay khi app đang kiểm tra đăng nhập (`AuthGate`), đồng ý xử lý dữ liệu (`ConsentGate`) và tải cấu hình máy chủ (`ServerConfigBoundary`). Theo giao diện sáng/tối của app (bản tối bên dưới).

- Trên: logo ngang (lockup) rộng 224, cách đỉnh 168; câu "Hành trình tự do tài chính của bạn." (25/33, 500, ink900, rộng tối đa 300); nét sóng nhỏ có đoạn xanh chạy dọc + "Đang tải dữ liệu" (15/22, 500, ink500).
- Dưới: cảnh 390 × 560 vẽ bằng code (`LoadingScenePainter`): ba lớp núi xa có sương, thung lũng, con đường uốn chữ S theo phối cảnh (y = chân trời + K/d, rộng ∝ 1/d) tan vào sương dưới mặt trời, vạch giữa đường, cây và bốn cột đèn nhỏ dần theo độ xa, hai bờ đồi ở góc. Chỉ dùng màu token (cảnh phai sang trắng bằng cách trộn token với trắng).
- Chuyển động: sương trôi 9 s, chim 4 s, cột đèn sáng lần lượt 1,4 s, nét sóng 1,2 s. Giảm chuyển động: đứng yên.
- Màn thấp: chữ dời lên (không cao hơn vùng an toàn + 24); nếu chữ vẫn chạm đàn chim (cảnh y 140) thì cảnh trượt xuống.
- Phương án đã bỏ (18/12): logo + thanh mảnh, biểu tượng dựng nét, vòng quỹ đạo (quá đơn giản); bầu trời máy bay giấy, ruộng bậc thang. Con đường bản đầu (từng đoạn khuất sau đồi) bị chê xấu, thay bằng đường phối cảnh liền.
- Ngoại lệ của "Logo chỉ ở splash": màn chờ này coi như phần nối của splash nên được dùng logo.

### Bản tối: splash và màn chờ (duyệt 2026-12-23, `MOB-P6-016`)

Hàng A0 xếp theo thứ tự mở app: trên là bản sáng (`Splash`, `LoadSplash`), dưới là bản tối (`SplashDark`, `LoadSplashDark`). Bản tối hiện khi app đang ở giao diện tối, để lúc mở app không lóe nền trắng.

- Màn khởi động của hệ điều hành: nền trắng, hoặc navy900 khi máy để giao diện tối (iOS màu `LaunchBackground`, Android `@color/launch_background`, có `values-night`, Android 12+ thêm `windowSplashScreenBackground`). Màn này theo máy, không theo cài đặt trong app.
- Splash tối: nền navy900 → navy800 → navy700, góc dưới trái violet500 .24, sau biểu tượng quầng blue800 .45 và cyan300 .10; vòng cung trắng quanh biểu tượng (có sẵn) hiện rõ trên nền tối. FREEVA ink50, câu dưới navy300.
- Màn chờ tối: nền navy900; trăng (ink50 → lavender300) có quầng cyan300 thay mặt trời; 32 ngôi sao, sao lớn nhấp nháy 3 s; không có chim. Núi navy600/blue800/blue700, thung lũng blue700 → blue900, đường lavender300 như dưới trăng, vạch blue400, đèn cyan. Chữ ink50, "Đang tải dữ liệu" navy300, nét sóng navy600 + blue400.
- Logo ngang bản chữ sáng `freeva-logo-lockup-dark.png`: chữ FREEVA ink50, giữ nguyên biểu tượng và tam giác xanh. Chỉ dùng trên nền tối.

## Thay đổi 2026-11-19 (`MOB-P6-004`)

Onboarding mới ở [A3-onboarding-three-questions.md](A3-onboarding-three-questions.md): ba câu → Hoàn tất → vào app. Thiết lập tài chính (A1.6), gợi ý ngân sách và các bước PIN / Face ID không còn trong onboarding: thêm ví và khoá app nằm ở checklist trang chính, ngân sách hỏi bằng sheet lần đầu vào app. Màn A2.4–A2.6 giữ nguyên, mở từ checklist hoặc Bảo mật. A1.2 đổi câu phụ thành "Bắt đầu hành trình quản lý tài chính thông minh cùng Freeva."; A2.5 bỏ câu "Không khớp sẽ được nhập lại từ đầu."; A2.6 đổi câu phụ thành "Mở khoá Freeva nhanh hơn với Face ID". Bảng A1 và luồng bên dưới là bản cũ.

## Thay đổi chốt 2026-11-02 (`DS-P3-012`)

Câu hỏi A1.3–A1.5 (Mục tiêu, Thói quen, Ngân sách) đã bị thay bằng ba câu A3 và xoá khỏi canvas (2026-11-17); các màn mới nằm ngay hàng A1, đều bỏ qua được, sau đó tới A1.6 như cũ:

1. **Mục tiêu sử dụng** — Quản lý chi tiêu · Tiết kiệm · Quản lý ngân sách (tối đa 2). Sắp khối Tổng quan.
2. **Thu nhập hàng tháng** (không bắt buộc) — cơ sở gợi ý ngân sách và tỷ lệ tiết kiệm.
3. **Mục tiêu tiết kiệm** (không bắt buộc) — tạo mục tiêu thật, hiện số cần để dành mỗi tháng.

Có thu nhập thì thêm màn gợi ý ngân sách ("Dùng mức này" / "Để sau"). Bỏ câu thói quen, nhịp xem lại và màn nhập ngân sách tay. Bảng A1 bên dưới là bản 2026-10-23, giữ tới khi canvas vẽ lại.

## Nguyên tắc riêng cho nhóm này

- **Chữ ngắn:** tiêu đề tối đa khoảng 6 từ, dòng phụ tối đa một dòng hoặc bỏ hẳn.
- **Không đưa chi tiết kỹ thuật lên UI:** không độ dài mã, không nhãn "Bước x · Bảo mật". Ngoại lệ do product owner chốt 2026-10-23: điều kiện mật khẩu hiện thành danh sách tự tick khi gõ (A2.2, A2.8).
- **Tạo tài khoản trước, câu hỏi sau** (2026-10-23): chưa có chế độ khách nên câu trả lời A1.3–A1.5 cần tài khoản để lưu vào hồ sơ. Người đăng nhập lại không gặp các câu này.
- **Không hỏi tiền sớm.** Ngân sách và số dư là bước không bắt buộc, đều có "Để sau" / "Bỏ qua".
- **Logo chỉ ở splash.** Các màn dùng minh hoạ nét vẽ tay hoặc mảnh UI thật của app.
- Mỗi câu hỏi phải được dùng để cá nhân hoá; câu không dùng thì bỏ. Thu nhập được hỏi từ 2026-11-02 vì dùng để gợi ý ngân sách; vẫn không bắt buộc.

## A1 · Onboarding

```
Mở app → Welcome → Tạo tài khoản → (email: A2.2 → A2.3, bỏ qua được) → Mục tiêu → Thói quen
→ Ngân sách tháng → Thiết lập tài chính → Đặt PIN → Nhập lại PIN → Face ID → Trang chính lần đầu
```

| # | Màn | Tiêu đề / nội dung | Thành phần | Câu trả lời dùng để |
|---|---|---|---|---|
| 1 | Welcome | "Tiền rõ ràng. Sống nhẹ nhàng." · "Ghi chi tiêu chỉ vài giây mỗi ngày." | Minh hoạ từ thẻ số dư, 2 dòng giao dịch, nút +. Nút "Bắt đầu" (→ 2), link "Đăng nhập" | — |
| 2 | Tạo tài khoản | "Tạo tài khoản Freeva" · "Dữ liệu được lưu an toàn, đổi máy không mất." | Minh hoạ nét vẽ "tự do tài chính". Nút Google (nền nhạt), Apple (ink), email (nền nhạt). "Đã có tài khoản? Đăng nhập", điều khoản | — |
| 3 | Mục tiêu | "Bạn muốn cải thiện điều gì?" · "Chọn tối đa 2." | 6 thẻ chọn 2 cột: Theo dõi chi tiêu (receipt), Tiết kiệm nhiều hơn (piggy bank), Chi đúng ngân sách (wallet), Quản lý khoản nợ (credit card), Lập quỹ dự phòng (shield), Hiểu rõ tài chính (chart). Đủ 2 thì thẻ còn lại mờ. Không có nút quay lại (đã đăng nhập) | Thứ tự khối trên trang chính |
| 4 | Thói quen | "Bạn đang quản lý tiền thế nào?" + "Bao lâu bạn xem lại chi tiêu?" | Radio dạng thẻ: ghi tay · Excel/Sheets · app khác · chưa theo dõi. Chip: mỗi ngày · mỗi tuần · mỗi tháng · hầu như không | Mức gợi ý cho người mới; mời nhập dữ liệu (sau này); nhịp tổng kết |
| 5 | Ngân sách tháng | "Mỗi tháng bạn định chi bao nhiêu?" | Số tiền lớn + chọn tiền tệ, gợi ý 5tr/10tr/15tr/20tr, bàn phím số, "Thiết lập sau" | Ngân sách tháng (`BE-P2-E02`) |
| 6 | Thiết lập tài chính | "Tiền của bạn ở đâu?" · "Thêm ví và số dư. Ước chừng là đủ." | 4 dòng loại ví, mỗi dòng "+ Thêm" hoặc số dư đã nhập. "Bỏ qua" ở góc, "Xong" (→ A2.4) | Tạo ví + số dư ban đầu |
| 7 | Trang chính lần đầu | "Chào Minh" + thẻ số dư + "Bắt đầu nào 1/3" | Checklist: ✓ Tạo ví · Ghi khoản chi đầu tiên (nút "Ghi ngay") · Khoá app bằng PIN (khi đã bỏ qua PIN). Trống: "Giao dịch sẽ hiện ở đây" | — |

Bước 3–5 có thanh tiến độ `1/3 … 3/3`, nút quay lại (trừ bước 3), "Để sau" bên trái và "Tiếp tục" (ink) bên phải.

## A2 · Tài khoản và bảo mật

| # | Màn | Nội dung |
|---|---|---|
| 1 | Đăng nhập | Tiêu đề giữa. Ô email + ô mật khẩu (có mắt) trên cùng một màn. "Quên mật khẩu?" gạch chân ở giữa. Nút "Đăng nhập". "hoặc" → Google, Apple. "Chưa có tài khoản? Đăng ký" (→ A1.2) |
| 2 | Tạo tài khoản bằng email | Ô email, mật khẩu, **nhập lại mật khẩu** (đều có mắt), thanh độ mạnh 3 nấc. Danh sách tự tick: "Ít nhất 8 ký tự" · "Có cả chữ và số" (bắt buộc) · "Thêm ký hiệu như ! @ # để mạnh hơn" (gợi ý) · "Hai mật khẩu khớp nhau". **Checkbox** "Tôi đồng ý với Điều khoản sử dụng và Chính sách bảo mật của Freeva." Nút "Tạo tài khoản" |
| 3 | Xác thực email | "Xác thực email" · "Freeva đã gửi link xác thực tới …". Thẻ "Email đã xác thực giúp bạn": lấy lại mật khẩu · nhận cảnh báo khi có đăng nhập lạ · không bỏ lỡ thông báo quan trọng về tài khoản. Nút "Xong" (→ A1.3; không mở app Mail từ Freeva), "Gửi lại". **Không bắt buộc:** chữ "Bạn có thể xác thực sau ở màn hình Cá nhân." Không có nút quay lại: tài khoản đã tạo, quay lại sẽ thành đăng xuất (owner 2026-10-27). |
| 4 | Đặt mã PIN | Quay lại · "Để sau" (→ A1.7). "Đặt mã PIN" · "6 số để mở khoá Freeva trên máy này." 6 chấm + bàn phím số, nút "Tiếp tục" |
| 5 | Nhập lại mã PIN | Quay lại · "Để sau". "Nhập lại mã PIN" · "Nhập lại 6 số vừa đặt để chắc chắn." 6 chấm, "Không khớp sẽ được nhập lại từ đầu.", nút "Xác nhận" |
| 6 | Face ID | "Thiết lập Face ID" · "Mở khoá Freeva bằng khuôn mặt, nhanh hơn nhập PIN." "Thiết lập Face ID" / "Để sau" (→ A1.7) |
| 7 | Quên mật khẩu | "Quên mật khẩu?" · "Nhập email, Freeva gửi link đặt lại." |
| 8 | Mật khẩu mới | Mở từ link trong email (không có chip "Đã xác thực …": link không mang email; bỏ khỏi board 2026-11-30): ô mật khẩu mới + nhập lại, độ mạnh và cùng danh sách điều kiện như màn 2, "Lưu và đăng nhập" |

Mở khoá hằng ngày: màn Mở khoá ở hàng mẫu (avatar chữ cái, "Chào Minh", "Nhập mã PIN", nút Face ID trên bàn phím).

**Luồng:** đăng ký email đi A1.2 → A2.2 → A2.3 → A1.3 → … → A1.6 → A2.4 → A2.5 → A2.6 → A1.7. Google/Apple đi A1.2 → A1.3. Mọi cách đăng ký đều qua PIN và Face ID sau A1.6; bỏ qua thì checklist trang chính nhắc "Khoá app bằng PIN". Đăng nhập lại vào thẳng app, không qua A1.3–A1.5.

**Mật khẩu (chốt 2026-10-23):** mật khẩu mới 8–128 ký tự (hạ từ 12 ở `BE-P2-014`), có ít nhất một chữ cái và một chữ số (mọi bảng chữ); ký hiệu chỉ là gợi ý. Đăng nhập chỉ kiểm tra độ dài (8–128) để mật khẩu cũ dùng tiếp. Đã làm ở backend và mobile (`DS-P2-004`).

## Thành phần mới (bổ sung vào design system)

- **Thẻ chọn (selectable card):** nền trắng viền `border.default`; chọn = nền `tint.blue` (`#EEF2FD`), viền 1.5 `action.primary`, dấu tích tròn `action.primary`. Dạng lưới 2 cột (có icon) hoặc dạng dòng (radio/checkbox).
- **Ô nhập viên thuốc (auth input):** cao 54, bo full, icon đầu dòng (thư, khoá), nhãn ẩn cho trình đọc màn hình, mắt ẩn/hiện. Chỉ dùng ở màn tài khoản; form dữ liệu giữ ô có nhãn trong.
- **Nút đăng nhập mạng xã hội:** cao 54, không viền. Google nền `bg.subtle`, Apple nền `action.ink`.
- **Thanh độ mạnh mật khẩu:** 3 đoạn, màu `status.success`, nhãn "Khá tốt" / "Rất chắc chắn".
- **Danh sách điều kiện mật khẩu:** mỗi dòng có vòng tròn 18 (đạt: nền `status.successBg` + dấu tích; chưa: viền `border.default`), chữ 13; `aria-live` để đọc khi thay đổi; ô mật khẩu trỏ `aria-describedby` tới danh sách.
- **Checkbox đồng ý:** ô 22 bo 7, chọn = nền `action.primary` + dấu tích trắng; link Điều khoản và Chính sách gạch chân.
- **Thanh tiến độ onboarding:** 6 px, `action.primary` trên `border.default`, kèm "1/3".
- **Minh hoạ nét vẽ tay:** xem [design-system.md](../design-system.md#icon-và-minh-hoạ).

## Phụ thuộc khi làm code

| Việc | Ghi chú |
|---|---|
| Link xác thực email và đặt lại mật khẩu mở thẳng app | Chốt 2026-10-23: bỏ nhập mã 64 ký tự trên UI; backend gửi một link, người dùng bấm trong mail. Làm ở `BE-P2-016` / `MOB-P2-016` (2026-11-27): link HTTPS tới trang web, reset mở app bằng `freeva://`; Universal/App Links chờ domain. |
| Google, Apple trên mobile | Apple xong ở `MOB-P6-006` (2026-12-12): chỉ iPhone, khi cờ `apple_sign_in` bật 100%; cờ tắt thì nút báo "Sắp có". Từ A1.2 tạo được tài khoản (có dòng điều khoản); từ Đăng nhập, Apple ID chưa có tài khoản thì chuyển sang A1.2 với banner "Apple ID này chưa có tài khoản Freeva. Bấm Tiếp tục với Apple để tạo." Email đã có tài khoản mật khẩu: banner "Email này đã có tài khoản Freeva. Hãy đăng nhập bằng email và mật khẩu." (không gộp tài khoản). Tài khoản Apple mới bỏ bước xác thực email. Google chưa làm. |
| Ngân sách tháng (A1.5) | Xong: `PUT /budgets/current` nếu chưa có ngân sách, không thì giữ `budgetDraftMinor` (`BE-P2-E02`). |
| PIN không còn bắt buộc ngay sau đăng nhập | App hiện bắt đặt PIN; đổi thành bước gợi ý có "Để sau", luôn có màn nhập lại PIN. |
| Ô "nhập lại mật khẩu" | Giữ (2026-10-23), như app hiện tại. |
| Quy tắc chữ + số | Xong ở backend + mobile (`DS-P2-004`, 2026-10-23). |
| Xác thực email không bắt buộc | Backend đã cho đăng nhập trước khi xác nhận (ADR 009); mobile cho đi tiếp sau A2.3; nơi xác nhận lại ở Cá nhân → Hồ sơ (`MOB-P2-017`, board G · 2c). |
| Lưu đồng ý điều khoản | Email: lưu từ `DS-P2-004`. Google/Apple: tài khoản mới lưu thời điểm và phiên bản khi đăng ký từ A1.2 (`MOB-P6-006`). |
| Câu trả lời A1.3–A1.4 | Xong (A2a): `User.onboardingGoals/trackingHabit/reviewCadence`, `PATCH /api/v1/profile/onboarding`, mọi trường tuỳ chọn. Mục tiêu "Quản lý khoản nợ" đưa khối Thẻ tín dụng lên đầu Tổng quan; các mục tiêu khác chưa có khối (chưa thiết kế, owner chốt giữ nguyên 2026-10-29). Đọc lại qua `GET /profile` và có trong `GET /account/export` (`BE-P2-012`, 2026-10-30); số ngân sách đầu lưu thêm trên user. |
| Chế độ khách | **Chưa làm** — cần dữ liệu cục bộ và gộp khi đăng ký; quyết định sau. |
| Copy l10n | Toàn bộ chuỗi trên thay chuỗi `auth*`, `onboarding*` hiện có trong `app_vi.arb` / `app_en.arb`. |

## Link trong email, mật khẩu mới và sau khi xóa tài khoản (bổ sung 2026-11-27)

Board thêm vào canvas cho các màn đã làm ở `BE/MOB-P2-016` và `MOB-P2-019`, trang `ob`, hàng `y=2228`.

| Board | Màn | Nội dung |
|---|---|---|
| A2 · 1b. Đăng nhập · đã xóa tài khoản (`AuLoginDeleted`) | Đăng nhập sau khi xóa tài khoản | Thanh xanh "Đã xóa tài khoản." trên tiêu đề; hai ô email và mật khẩu để trống (tài khoản đã mất, không điền sẵn gì) |
| A2 · 8b. Mật khẩu mới · link hết hạn (`AuResetExpired`) | Mở link đặt lại mà token đã hết hạn, đã dùng, hoặc bị email mới hơn thay | **Báo ngay khi mở link, trước khi hiện ô mật khẩu** (2026-11-28, chủ dự án): biểu tượng đồng hồ vàng, "Link đã hết hạn", "Link đặt lại mật khẩu chỉ dùng được một lần trong 30 phút. Hãy yêu cầu link mới.", nút "Yêu cầu link mới" (về A2.7) và "Quay lại đăng nhập". Đã làm (`BE/MOB-P2-021`): `POST /auth/reset-password/check`; mất mạng hoặc server bận thì vẫn mở form. Màn Mật khẩu mới vẫn phải xử lý lỗi muộn khi token hỏng giữa chừng (đua hai thiết bị), bằng thanh đỏ và nút "Yêu cầu link mới". Không có chip "Đã xác thực {email}": link không mang email |
| A2 · 9. Đặt lại mật khẩu (popup) (`AuResetConfirm`) | Chỉ hiện khi người dùng bấm link đặt lại mật khẩu lúc app đang đăng nhập, đang khóa PIN hoặc đang thiết lập sau đăng ký (đặt lại sẽ đăng xuất mọi thiết bị nên phải hỏi). Đang ở màn đăng nhập thì vào thẳng màn mật khẩu mới, không popup | "Đặt lại mật khẩu?" · "Bạn sẽ được đăng xuất khỏi máy này để đặt mật khẩu mới. Dữ liệu vẫn nằm trong tài khoản của bạn." · Huỷ / Đặt lại. Nếu còn thay đổi chưa đồng bộ: câu thứ hai thành "Thay đổi chưa đồng bộ trên máy này sẽ mất." và nút Đặt lại đỏ (ghi bằng chữ, không vẽ board trùng bố cục) |
| A2 · 10, 10b, 10c. Trang xác thực email (web) | Trang `/verify-email` mở từ link trong mail | Thiết kế lại 2026-11-28: nền chuyển sắc xanh nhạt, logo Freeva ở đầu, thẻ bo 28 với vòng tròn icon 72 (xanh dương: chờ bấm, xanh lá: xong, vàng: hết hạn), tiêu đề 24 đậm, nút xanh bo tròn 52: chưa xác nhận (nút "Xác thực email"), "Email đã được xác nhận", "Link đã hết hạn hoặc đã dùng". Còn các trạng thái chữ khác trên cùng thẻ: đang xác nhận, thử lại khi bị giới hạn hoặc mất mạng, link không hợp lệ |
| A2 · 11. Trang đặt lại mật khẩu (web) | Trang `/reset-password` | "Mở Freeva trên điện thoại này để đặt mật khẩu mới." + nút "Mở Freeva"; nếu chưa mở được hiện dòng hướng dẫn dưới nút |

Thông báo nhỏ không vẽ board: toast "Link không hợp lệ. Hãy mở lại link trong email." khi link sai định dạng; toast "Chưa đăng xuất được. Hãy thử mở lại link trong email." khi đăng xuất để đặt lại thất bại.

