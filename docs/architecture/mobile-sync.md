# Hàng đợi offline giao dịch — MOB-P1-008

Home và danh sách giao dịch hiện trạng thái sync. Có mạng vẫn gọi CRUD hiện có. `AuthError.network` mới đưa mutation vào hàng đợi và gửi lại bằng `POST /api/v1/sync` của [BE-P1-009](sync.md). Không đổi API.

## Hành vi

- Tạo, sửa, xóa và khôi phục giao dịch. Mất mạng thì lưu cục bộ, đóng editor như đã ghi, và không tải lại số dư. Số dư vẫn do server suy ra.
- Gộp trước khi gửi: sửa bản tạo chưa lên server giữ `clientId`; xóa bản đó thì bỏ khỏi hàng đợi; nhiều lần sửa là một update với version gốc; sửa rồi xóa thành một delete cùng version; xóa rồi khôi phục khi chưa gửi thì bỏ operation.
- Flush khi vừa mở khóa, app trở lại foreground, hoặc bấm Đồng bộ; app đang mở mà còn mục chờ thì tự thử lại sau 10, 20, 40 rồi mỗi 60 giây (`RetryTimer`, trang ví dùng chung khi tải lỗi mạng). `schemaVersion` 1, tối đa 50 operation pending, cũ trước. `applied` và `replayed` xóa khỏi hàng đợi rồi tải lại danh sách và ví. `conflict` giữ mục, không ghi đè; `review` khi số tiền khác. `rejected` giữ mục ở trạng thái failed. Mục server không trả vẫn pending. HTTP 409 schema thì dừng và không xóa hàng đợi. Mạng hoặc unavailable tăng `retryCount`.
- Gợi ý trùng không chặn tạo và không đưa id vào analytics. Banner chỉ nói có thể đã có giao dịch tương tự.
- Đăng xuất, quên thiết bị, xóa tài khoản, phiên bị thu hồi và PIN sai quá giới hạn xóa hàng đợi. Khóa PIN không xóa.
- **Phiên hết hạn tự nhiên** (đến `expiresAt`, kể cả khi app đang tắt) thì **giữ** hàng đợi, đánh dấu `waiting` và gắn với email chuẩn hóa (trim, chữ thường) của tài khoản, ghi cùng bản hàng đợi (`owner`, `waiting`). Đăng nhập lại **cùng tài khoản** thì gửi tiếp; **tài khoản khác** thì xóa hàng đợi cũ và không gửi gì. Màn Đăng nhập báo "Còn N thay đổi chưa gửi. Đăng nhập lại để gửi." Tài khoản được ghi một lần lúc mở khóa, mở khóa lại không ghi thêm. Cờ "hết hạn tự nhiên" lấy từ `AuthRepository.sessionEndedNaturally`.
- Ghi thành công trên mạng thì bỏ mục trùng `clientId` hoặc id server, để không gửi lại.

## Layer, tiền và quyền riêng tư

`sync/{domain,data,presentation}`. Repository, use case và ViewModel đăng ký abstract. View không gọi repository. Domain không import Flutter. ViewModel không import `material.dart`.

Payload tiền là chuỗi integer. Vault `FlutterSecureStorage`, key `freeva.sync.queue.v1`, tách khỏi preference và vault phiên. Log lỗi đọc hàng đợi không kèm nội dung. Analytics `transaction_created`, `transaction_edited`, `transaction_deleted` một lần lúc user ghi; `sync_failed` không property khi flush lỗi mạng hoặc mục `rejected`.

Giao diện (`DS-P2-003`, nhóm H): dải trên danh sách Giao dịch mở màn Đồng bộ (`/sync`); dòng giao dịch có chip "Cần xem lại" hoặc icon đồng hồ; mục hàng đợi giữ `reason` (đổi ở máy khác, ví/giao dịch không còn, dữ liệu không hợp lệ, chưa gửi được) dịch từ mã lỗi theo mục của `/sync`; giờ gửi thành công gần nhất lưu cùng hàng đợi (`lastSyncedAt`, xoá khi đăng xuất). "Thử lại" chỉ cho mục lỗi không do dữ liệu; mọi mục bỏ được sau khi xác nhận. Chuỗi vi/en. Màu lấy từ theme.

Xung đột (H2): mục giữ `server` (id, version, ngày, số tiền, danh mục, ghi chú, cửa hàng, giờ sửa) từ bản server trong kết quả `/sync`; màn Chọn bản giữ lại (`/sync/compare/:opId`) so hai bản, mặc định giữ bản đã lưu (bỏ mục trên máy). Giữ bản trên máy này đặt `version` mục theo `server.version` và gửi lại; chỉ ghi đè khi người dùng chọn rõ. Gợi ý trùng: `SyncDuplicate(newId, existingId)` từ kết quả create, hỏi bằng sheet khi ở màn gốc của tab; xoá bản vừa ghi qua `TransactionViewModel.remove` có Hoàn tác.

## Cập nhật app và sửa thay đổi lỗi (`MOB-P2-018`)

- **Cập nhật:** khi `POST /sync` trả 409 (lệch phiên bản) thẻ "Cần cập nhật Freeva" có nút "Cập nhật" mở trang app trên App Store / Play Store (`StoreLauncher`, `url_launcher`, mở ngoài app). Đường dẫn là `--dart-define` `STORE_URL_IOS` / `STORE_URL_ANDROID` (https, kiểm khi khởi động; Android mặc định trang của `com.vanhuy.freeva`). Thiếu đường dẫn cho nền tảng thì ẩn nút, thẻ vẫn hiện. Không mở được thì toast. Chỉ 409 có `error.code = SYNC_SCHEMA_MISMATCH` mới bị coi là lệch phiên bản (`AuthFailure.serverCode`, `MOB-P2-022`); 409 khác giữ hàng đợi nguyên và thử lại ở lần gửi sau. Server chỉ trả 409 cho `/sync` ở đúng mã này (`sync-exception.filter.ts`; xung đột từng giao dịch nằm trong thân 200).
- **Sửa:** hàng `failed` của Thêm/Sửa với lý do `invalid`, `categoryKind`, `walletMissing` có nút "Sửa" → `/sync/edit/:opId` mở form giao dịch với giá trị đã xếp hàng (`bundleFromQueueItem`, giữ nguyên clientId các chân để server vẫn coi là một giao dịch). Lưu = `TransactionViewModel.saveQueued`: kiểm tra như thường, không gọi server trước, thay hàng tại chỗ qua `enqueue` (giữ `opId`, `createdAt`, `version` của bản Sửa; về `pending`, xoá lý do, `retryCount` 0) rồi gửi ngay. Không tính lại analytics tạo/sửa. Form giữ bản chụp hàng lúc mở nên không đóng khi hàng đã gửi xong. Xoá, khôi phục, `transactionMissing`, `unavailable` không có "Sửa".

## Hiệu năng

`SyncRepositoryImpl` giữ hàng đợi đã giải mã trong bộ nhớ sau lần đọc đầu: các lần đọc, ghi và đọc `owner`/`waiting` sau đó không đọc secure storage hay giải mã JSON; mỗi lần ghi là một lần mã hóa và một lần ghi. Tests sửa vault trực tiếp phải tạo repository mới (như khởi động lại app).

## Giới hạn

Không sync ví hay danh mục, không pull cursor, không CRDT, không last-write-wins, không đối soát. Không cơ sở dữ liệu giao dịch đầy đủ. Update hoặc delete mất response có thể thành `conflict` dù server đã áp; mục đó được giữ để người dùng tải lại.

## Kiểm chứng

Từ `apps/mobile`:

```sh
fvm flutter gen-l10n
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter test
```

Kết quả: analyzer sạch, toàn bộ 117 Flutter tests pass (9 tests mới). Sau QA-P2-001: 548 tests pass.

## Rà soát QA-P2-001 (2026-10-30)

Test: `apps/mobile/test/features/sync/sync_audit_test.dart` cùng các test sync có sẵn.

| Mục hợp đồng | Kết quả |
|---|---|
| Gộp mutation (tạo→sửa, tạo→xóa, sửa×N, sửa→xóa, xóa→khôi phục) | Đạt |
| Khôi phục rồi xóa khi chưa gửi | **Lỗi, đã sửa**: trước đây còn lại một lệnh xóa gửi lên bản đã xóa; nay bỏ cả hai |
| Giữ `clientId`, không trùng khi tạo hai lần | Đạt |
| `applied`/`replayed` xóa khỏi hàng | Đạt |
| `conflict` không ghi đè; sửa tiếp giữ version cũ, chỉ `keepLocal` nâng version | Đạt |
| Đăng xuất / quên thiết bị / xóa tài khoản xóa hàng | Đạt |
| Hàng còn trên máy khi app dậy ở trạng thái đã đăng xuất (tắt app giữa lúc đăng xuất) | **Lỗi, đã sửa**: trước đây không bị xóa và có thể gửi sang tài khoản kế tiếp; nay xóa khi auth đã đọc xong phiên mà vẫn `signedOut` |
| Khóa PIN không xóa; mở khóa thì flush | Đạt |
| Số dư chờ sync | Đạt: số dư luôn do server suy ra, mục chờ chỉ hiện như bản nháp có nhãn chờ |
| Phiên hết hạn (`sessionExpired`) | Đã đổi (2026-12-17): hết hạn **tự nhiên** giữ hàng đợi cho cùng tài khoản; thu hồi, PIN sai quá giới hạn và mọi đăng xuất vẫn xóa |
