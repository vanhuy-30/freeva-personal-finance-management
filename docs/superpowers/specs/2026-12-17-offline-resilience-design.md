# Chịu được mất mạng: mở khóa offline, giữ hàng đợi, màn trạng thái offline

Trạng thái: đã duyệt và triển khai · 2026-12-17 · Cỡ: nhỏ-vừa (3 phần, đều trong `apps/mobile`, không đổi API)

## Mục đích

Hàng đợi ghi giao dịch khi mất mạng đã có (`MOB-P1-008`, [mobile-sync.md](../../architecture/mobile-sync.md)) nhưng gần như không dùng được: người có PIN bị khóa mỗi khi app vào nền, và mỗi lần mở khóa app gọi `GET /sessions` ([mobile-auth.md](../../architecture/mobile-auth.md)). Mất mạng thì không vào được app để ghi. Mục tiêu: người dùng mở được app và ghi nhanh một khoản chi khi mất sóng, dữ liệu ghi được không mất, và app nói rõ chuyện gì đang xảy ra.

## Mục tiêu / không mục tiêu / điều phải tránh

- Mục tiêu: (1) mở khóa PIN/Face ID khi offline trong giới hạn an toàn; (2) hàng đợi chưa gửi không mất khi phiên hết hạn tự nhiên; (3) Home và danh sách giao dịch có trạng thái offline rõ ràng.
- Không mục tiêu: cache đọc, DB cục bộ, sync ví/danh mục, đổi API backend. Cache đọc để vào follow-up, điều kiện làm là có số liệu về lượt dùng lúc mất mạng.
- Điều phải tránh: phiên bị thu hồi vẫn dùng được vô hạn; chỉnh đồng hồ máy để kéo dài thời hạn; màn khóa treo hoặc báo "sai PIN" khi lỗi là do mạng; hàng đợi của tài khoản này bị gửi sang tài khoản khác.

## Các hướng đã cân nhắc

1. **Cache đọc + hàng đợi** (hướng A): bỏ qua lúc này vì mở thêm bề mặt bảo mật (dữ liệu tài chính trên máy) khi chưa có bằng chứng nhu cầu.
2. **DB cục bộ làm nguồn chính** (B) và **lai với API delta** (C): quá lớn so với giai đoạn ra mắt thử, trùng logic tính số dư/báo cáo ở server. Để sau.
3. **Chịu được mất mạng** (đã chọn): chỉ mở khóa offline + giữ hàng đợi + trạng thái offline. Rẻ, bám đúng chỗ đang hỏng.

## Phần 1 — Mở khóa offline

Hiện tại: `unlockPin` và `unlockBiometric` (`auth_repository_impl.dart`) gọi `_token()` (kiểm hạn cục bộ), kiểm PIN, rồi `_authorized('GET','sessions')`. Lỗi mạng ở bước cuối làm mở khóa thất bại.

Quy tắc mới. Sau khi PIN/biometric đúng, nếu `GET /sessions` lỗi **mạng** (`AuthError.network`):

- Cho mở khóa nếu **cả ba** điều kiện đúng, đều tính bằng đồng hồ máy đã chống lùi (bên dưới):
  1. Hạn tuyệt đối của phiên (`expiresAt`) chưa qua.
  2. Lần xác minh thành công gần nhất với server (`verifiedAt`) cách hiện tại không quá **3 ngày**.
  3. Đồng hồ không chạy lùi.
- Không đủ điều kiện: không mở khóa, báo **"Cần kết nối mạng để mở khóa"** (lỗi mới, tách khỏi `wrongPin` và `network` chung).
- Lỗi khác (phiên bị thu hồi, 401) giữ nguyên hành vi cũ: đăng xuất.
- Có mạng: giữ nguyên hành vi cũ, và mỗi lần `GET /sessions` thành công ghi `verifiedAt = now`.
- Mở khóa offline xong, lần đầu có mạng thì kiểm tra phiên ngầm. Nếu phiên đã bị thu hồi thì đăng xuất ngay (theo luồng `expired` hiện có).

Lưu trong record phiên (`AuthVault`, Keychain/Keystore, tách theo môi trường như hiện nay): `verifiedAt` và `maxSeenAt` (epoch ms).

**Chống chỉnh đồng hồ lùi** (điểm yếu bạn nêu):
- `maxSeenAt` là mốc lớn nhất từng thấy, cập nhật mỗi lần app khởi động, vào foreground, thử mở khóa và mỗi lần `_save`. Không bao giờ giảm.
- Nếu `now < maxSeenAt` (có sai số cho phép nhỏ, mặc định 5 phút để tránh báo nhầm do đồng bộ giờ mạng), coi như hết hạn offline: bắt kiểm tra mạng, chỉ mở khóa được khi `GET /sessions` thành công. Có mạng và thành công thì đặt lại `verifiedAt = now` và `maxSeenAt = now`.
- Kiểm tra hạn `expiresAt` và cửa sổ 3 ngày dùng `max(now, maxSeenAt)` làm "bây giờ", nên lùi đồng hồ không kéo dài được gì.
- Giới hạn còn lại, ghi rõ: nếu chỉnh đồng hồ **tiến** thì chỉ làm hết hạn sớm hơn (an toàn). Mốc đầu tiên sau khi cài lại hoặc khi mất Keychain không có `maxSeenAt`, lúc đó cần mạng (xem Cách xử lý record cũ).

**Giá trị 3 ngày:** hằng số mặc định `offlineUnlockWindow = 3 ngày`. Nếu `app-config` hiện có khóa `security.*` phù hợp thì đọc từ đó (như `security.pinMaxAttempts`); khi thiếu config dùng mặc định. Mọi trường hợp đều bị chặn trên bởi `expiresAt` (phiên hiện 7 ngày, tuyệt đối).

**Giữ nguyên:** bộ đếm PIN ghi trước khi kiểm; 5 lần sai thì xóa credential. Biometric chỉ khi đã bật; PIN luôn là fallback. Lỗi mạng không tính là sai PIN (đã đúng hiện tại; test lại).

**Thông báo "Cần kết nối mạng để mở khóa":** thêm `AuthError.offlineExpired` (tên do người làm chọn), chuỗi vi/en, hiện ở `lock_page.dart` qua `authFailureText`. Màn khóa không treo: `loading` luôn về `false`, bàn phím mở lại, có nút "Thử lại" khi có mạng. Không xóa PIN, không tính attempt.

**Cách xử lý record cũ:** record đang có sẵn trên máy chưa có `verifiedAt`/`maxSeenAt`. Coi thiếu hai trường này là "chưa xác minh": mở khóa lần kế tiếp bắt buộc có mạng, sau đó ghi hai trường. Không migrate, không đăng xuất người dùng.

**Cần kiểm chứng trước khi làm:** màn khóa chỉ hiện khi config đã tải (`ServerConfigBoundary`, cần `pinMaxAttempts`). `ServerConfigRepository.readCached()` đã có. Phải xác nhận khi khởi động lạnh không mạng thì màn khóa vẫn dựng được từ config cache. Nếu không, đây là chặn cho cả Phần 1 và phải sửa trong cùng task.

## Phần 2 — Giữ hàng đợi khi phiên hết hạn

Hiện tại: hết hạn cục bộ hoặc 401 làm `_clear()` xóa vault, VM chuyển `signedOut`, và `SyncViewModel._authChanged` gọi `clear()` xóa hàng đợi.

Quy tắc mới:
- **Giữ hàng đợi** khi `signedOut` do **hết hạn tự nhiên** (`expiresAt` đã qua theo đồng hồ chống lùi). Gắn hàng đợi với tài khoản (khóa tài khoản lấy từ record phiên; hiện record chỉ có `email`, người làm quyết dùng email chuẩn hóa hay thêm `userId` nếu server đã trả).
- **Vẫn xóa hàng đợi** khi: đăng xuất chủ động, quên thiết bị, xóa tài khoản, PIN sai quá giới hạn, phiên bị thu hồi từ phía server (401 khi `expiresAt` chưa qua). Các đường này coi là tín hiệu bảo mật hoặc ý định rõ ràng.
- Đăng nhập lại **cùng tài khoản**: giữ, rồi flush như khi mở khóa. Đăng nhập **tài khoản khác**: xóa hàng đợi cũ và không gửi sang tài khoản mới (giữ nguyên bảo đảm của `QA-P2-001`).
- Màn đăng nhập sau khi hết hạn có dòng báo "Còn N thay đổi chưa gửi. Đăng nhập lại để gửi." (chuỗi vi/en).
- Giữ rule hiện tại "app bị kill giữa lúc đăng xuất": hàng còn trên đĩa khi khởi động ở trạng thái `signedOut` không kèm cờ "hết hạn tự nhiên" thì vẫn bị xóa.
- Cập nhật mục liên quan trong [mobile-sync.md](../../architecture/mobile-sync.md) ("Đăng xuất, quên thiết bị và xóa tài khoản xóa hàng đợi" và dòng `sessionExpired` trong bảng QA-P2-001).

## Phần 3 — Trạng thái offline cho Home và danh sách giao dịch

- Khi tải thất bại vì `AuthError.network`, Home và danh sách giao dịch hiện thẻ thay cho lỗi chung hoặc màn trống: "Không có mạng. Bạn vẫn có thể ghi giao dịch, Freeva sẽ gửi lại khi có mạng." kèm số mục đang chờ (từ `SyncViewModel`) và nút "Thử lại". Nút ghi giao dịch vẫn dùng được.
- Không hiện số dư hay số liệu cũ (chưa có cache). Chỉ thông báo.
- Dùng token và component hiện có, không thêm màn mới. Chuỗi vi/en. Dải đồng bộ ở danh sách giao dịch (`SyncLink.offline`) tiếp tục hoạt động.
- Cần xem mock trước khi code theo quy tắc "code từ .dc.html" của dự án. Nếu chưa có thiết kế cho thẻ này thì thêm vào board trước, hoặc tái dùng thẻ lỗi mạng hiện có với copy mới.

## Kiểm thử bắt buộc

- Mở khóa offline: trong cửa sổ (mở được); quá 3 ngày (báo "Cần kết nối mạng", không tính attempt); sát mốc 3 ngày; `expiresAt` đã qua; thiếu `verifiedAt` (record cũ); đồng hồ lùi (qua ngưỡng 5 phút), lùi rồi có mạng thì đặt lại mốc; đồng hồ tiến; PIN sai khi offline vẫn tính attempt và 5 lần xóa credential; biometric offline; lỗi mạng không bao giờ thành `wrongPin`; `loading` luôn tắt.
- Có mạng sau khi mở khóa offline: phiên bị thu hồi thì đăng xuất.
- Hàng đợi: hết hạn tự nhiên giữ; thu hồi/logout/quên thiết bị/xóa tài khoản/PIN-exhaustion xóa; cùng tài khoản gửi lại; khác tài khoản xóa; kill app giữa lúc đăng xuất.
- Màn khóa khởi động lạnh không mạng dựng được (config cache).
- Phần 3: widget test cho Home và danh sách khi `network`, có và không có mục chờ.
- Chạy `fvm flutter analyze` và `fvm flutter test` từ `apps/mobile`; cập nhật [mobile-auth.md](../../architecture/mobile-auth.md) (dòng "mở khóa hiện cần mạng") và [mobile-sync.md](../../architecture/mobile-sync.md) cùng PR.

## Để lại cho người làm

Tên lỗi mới và khóa tài khoản của hàng đợi; vị trí đặt hằng số 3 ngày; chi tiết bố cục thẻ offline; cách chia PR (đề xuất: PR 1 = Phần 1, PR 2 = Phần 2, PR 3 = Phần 3, cắt từ `develop`).

## Follow-up (chưa làm)

Cache đọc cho Home/ví/giao dịch. Chỉ làm khi có số liệu lượt dùng lúc mất mạng; kèm mã hóa, xóa khi đăng xuất/thu hồi/PIN-exhaustion, và xem lại cửa sổ 3 ngày.

## Điều chỉnh khi triển khai (2026-12-17)

- Hết hạn cứng (`_token()` xóa vault) giữ đồng hồ máy thô như cũ; chỉ điều kiện **offline** dùng `max(giờ máy, maxSeenAt)`. Lý do: đồng hồ từng bị chỉnh tiến không được phép đăng xuất người dùng.
- Mốc `verifiedAt`/`maxSeenAt` chỉ ghi kèm các lần `_save` sẵn có (thêm một lần ghi khi mốc lệch quá 15 phút so với bản đã lưu), và `verifiedAt` còn được nâng trong bộ nhớ sau mỗi 2xx. `maxSeenAt` không nâng ở mỗi lần vào foreground (tránh ghi Keychain thường xuyên).
- Probe `GET /sessions` timeout 4 giây (chỉ khi đủ điều kiện offline) để mạng chập chờn không treo màn khóa; cài ở repository, không đổi interface `AuthApi`.
- Màn khóa không có nút "Thử lại" riêng: nhập lại PIN là thử lại.
- Phần 3 dùng lại thẻ lỗi có sẵn (`BalanceErrorCard`, `ErrorRetry`) với bản "calm" và chuỗi mới, không thêm widget `OfflineNotice`. Home đã có banner "Đang ngoại tuyến" khi còn dữ liệu cũ nên chỉ chỉnh lần tải đầu.
- Hàng đợi giữ thêm khi phiên hết hạn lúc app đang tắt (cờ `AuthRepository.sessionEndedNaturally` + `waiting` đã lưu).
- Thêm: `SyncRepositoryImpl` giữ hàng đợi đã giải mã trong bộ nhớ (bỏ đọc và giải mã lại ở mỗi lần ghi).
- Không có UI thiết kế mới cần board: các thẻ dùng token và component sẵn có.
