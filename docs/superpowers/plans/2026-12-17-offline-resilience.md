# Chịu được mất mạng — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mở khóa PIN/Face ID khi offline (3 ngày, chống lùi đồng hồ), giữ hàng đợi khi phiên hết hạn tự nhiên, và có trạng thái offline rõ ràng cho Home/danh sách giao dịch, không làm chậm app.

**Architecture:** Mọi thay đổi nằm trong `apps/mobile`. Mốc `verifiedAt`/`maxSeenAt` đi cùng record phiên sẵn có (ghi qua `_save` hiện có, không thêm đọc/ghi secure storage). Mở khóa dùng probe `GET /sessions` timeout ngắn khi đủ điều kiện offline. Hàng đợi sync gắn với email tài khoản và có cờ "chờ đăng nhập lại".

**Tech Stack:** Flutter 3.47 (fvm), get_it + injectable, ChangeNotifier ViewModel, dartz `Either`, flutter_secure_storage, gen-l10n (ARB vi/en).

**Spec:** [docs/superpowers/specs/2026-12-17-offline-resilience-design.md](../specs/2026-12-17-offline-resilience-design.md)

## Global Constraints

- Cửa sổ offline `3 ngày`; dung sai đồng hồ lùi `5 phút`; probe timeout `4 giây` (chỉ khi đủ điều kiện offline), mặc định HTTP vẫn `45 giây`.
- Không thêm lần đọc/ghi secure storage nào trên đường mở khóa hay vào foreground. Mốc thời gian chỉ ghi kèm `_save` đã có (`_checkPin` đã lưu mỗi lần thử mở khóa).
- Hết hạn cứng (`_token()` xóa vault) vẫn dùng đồng hồ máy thô, không đổi; chỉ điều kiện **offline** dùng `maxSeenAt`.
- Lỗi mạng không bao giờ thành `wrongPin`, không tính attempt thêm.
- Chuỗi mới có cả vi và en. Màu lấy từ theme. Không hardcode.
- Domain không import Flutter; View không gọi repository. Làm theo `AGENTS.md`/`CONTRIBUTING.md`.
- Chạy từ `apps/mobile`: `fvm flutter gen-l10n`, `fvm dart run build_runner build --delete-conflicting-outputs` (nếu đổi DI), `fvm flutter analyze`, `fvm flutter test`.

## Review Focus

- Đồng hồ chạy lùi đúng ngưỡng 5 phút và nhỏ hơn ngưỡng (không báo nhầm) — test ở Task 1.
- Record cũ không có `verifiedAt`/`maxSeenAt` + offline → `offlineRequired`, không đăng xuất — Task 1.
- Mạng chập chờn: probe timeout rồi vẫn mở khóa nếu đủ điều kiện, không treo — Task 1.
- Revoke phát hiện sau khi mở khóa offline (401 → `sessionExpired`) vẫn xóa hàng đợi — Task 3.
- Hàng đợi của tài khoản A không gửi sang tài khoản B — Task 3.

---

### Task 1: Mở khóa offline trong repository

**Files:**
- Modify: `lib/features/auth/domain/auth_repository.dart` (thêm `AuthError.offlineRequired`; `AuthFailure.naturalExpiry`)
- Modify: `lib/features/auth/data/auth_api.dart` (tham số `Duration? timeout` cho `request`)
- Modify: `lib/features/auth/data/auth_repository_impl.dart`
- Modify: `test/features/auth/fakes.dart` (FakeApi nhận `timeout`, ghi `lastTimeout`)
- Test: `test/features/auth/auth_repository_offline_test.dart` (mới)

**Interfaces:**
- Produces: `AuthError.offlineRequired`; `AuthFailure(code, {retryAfter, serverCode, naturalExpiry = false})`; `AuthRepositoryImpl(..., {@ignoreParam DateTime Function()? clock})`; `AuthApi.request(..., {Duration? timeout})`.
- Hằng số trong `auth_repository_impl.dart`: `offlineUnlockWindow = Duration(days: 3)`, `clockSkewTolerance = Duration(minutes: 5)`, `offlineProbeTimeout = Duration(seconds: 4)`.

- [ ] **Step 1: Viết test lỗi** trong `auth_repository_offline_test.dart` (dùng `MemoryVault`, `FakeApi`, `FakeBiometrics`, clock giả có thể tua):
  - `online unlock stamps verifiedAt and maxSeenAt in the stored record`.
  - `offline within 3 days unlocks (PIN and biometric); api failure is AuthError.network`.
  - `offline after 3 days + 1s → AuthError.offlineRequired, attempts not increased beyond the PIN check, vault intact`.
  - `exactly 3 days still unlocks`.
  - `session expiresAt passed → AuthError.expired (existing hard path), vault cleared`.
  - `record without verifiedAt/maxSeenAt + offline → offlineRequired, still signed in (vault not cleared)`; sau khi có mạng thì mở khóa được và hai trường được ghi.
  - `clock rolled back 6 min below maxSeenAt + offline → offlineRequired`; `rolled back 4 min → still unlocks`; có mạng sau khi lùi → mở khóa và `maxSeenAt` đặt lại bằng giờ máy.
  - `offline-eligible unlock sends GET sessions with timeout 4s; ineligible uses default (lastTimeout null)`.
  - `wrong PIN while offline is wrongPin, never network/offlineRequired`.
  - `a 2xx authorized request advances verifiedAt in memory without writing the vault` (đếm số lần `vault.write`).

- [ ] **Step 2: Chạy test, xác nhận FAIL** — `fvm flutter test test/features/auth/auth_repository_offline_test.dart` → lỗi biên dịch/`offlineRequired` chưa có.

- [ ] **Step 3: Implement** trong `auth_repository_impl.dart`:
  - Trạng thái trong bộ nhớ: `int? _verifiedAtMs`, `int _maxSeenMs`, nạp từ `_record` khi `restore()`/login (`_adopt()`), `_stamp(Map record) → Map` trả record kèm hai trường, gọi trong `_save` (không thêm lần ghi).
  - `bool _offlineUnlockAllowed()`: đồng bộ, không I/O. Sai nếu `_verifiedAtMs == null`, hoặc `clock < _maxSeenMs - tolerance`, hoặc `max(clock,_maxSeenMs) >= expiresAt`, hoặc `max(clock,_maxSeenMs) - _verifiedAtMs > 3 ngày`.
  - `_touchClock()` nâng `_maxSeenMs = max(_maxSeenMs, clock)`; gọi đầu `unlockPin`/`unlockBiometric`/`restore`.
  - `_confirmSession()` thay cho `await _authorized('GET','sessions')` ở `unlockPin` và `unlockBiometric`: gọi với `timeout: eligible ? 4s : null`; thành công → `_verifiedAtMs = _maxSeenMs = clock` (chữa lệch đồng hồ tiến) và ghi cùng lần `_save` kế (gọi `_save` một lần ở đây nếu mốc đổi); bắt `AuthFailure(network)`: nếu `eligible` thì trả bình thường (mở khóa offline), nếu không thì ném `AuthFailure(AuthError.offlineRequired)`; lỗi khác ném lại.
  - `_authorized`: sau 2xx cập nhật `_verifiedAtMs = clock` chỉ trong bộ nhớ.
  - `_token()` ném `AuthFailure(AuthError.expired, naturalExpiry: true)` khi hết hạn cục bộ; ở `catch` của `_authorized`, 401 mà `expiresAt` đã qua (theo đồng hồ thô) cũng đặt `naturalExpiry: true` (dựng `AuthFailure` mới, giữ `retryAfter`/`serverCode`). `_checkPin` xóa credential vẫn `naturalExpiry: false`.
  - `AuthApi.request` nhận `Duration? timeout`; `AuthApiImpl._send` dùng `timeout ?? 45s` (đổi `.timeout(...)`); `AuthorizedApi.request` giữ nguyên chữ ký (repo gọi `_api` trực tiếp).

- [ ] **Step 4: Chạy lại test Task 1 + `test/features/auth/auth_repository_test.dart` + `auth_api_test.dart`** → PASS.

- [ ] **Step 5: Commit** — `feat(mobile): mở khoá offline trong 3 ngày, chống lùi đồng hồ`

### Task 2: ViewModel + màn khóa hiển thị "Cần kết nối mạng để mở khóa"

**Files:**
- Modify: `lib/core/l10n/app_vi.arb`, `app_en.arb` (`authOfflineRequired`), chạy `gen-l10n`
- Modify: `lib/features/auth/presentation/widgets/auth_message.dart` (`authFailureText` thêm `AuthError.offlineRequired => s.authOfflineRequired`)
- Modify: các `switch` khác trên `AuthError` nếu analyzer báo thiếu
- Test: `test/features/auth/lock_loading_test.dart` (mở rộng) hoặc `lock_offline_test.dart` (mới)

**Interfaces:**
- Consumes: Task 1 `AuthError.offlineRequired`.
- vi: `"Cần kết nối mạng để mở khóa"`; en: `"Connect to the internet to unlock"`.

- [ ] **Step 1: Test widget/VM:** khi `unlockPin` trả `offlineRequired`: `loading == false`, `stage == locked`, `failure.code == offlineRequired`, màn khóa hiện đúng chuỗi, KHÔNG hiện `authWrongPin`, bàn phím nhập lại được (ô nhập không khóa). Biometric tương tự (`biometricPrompt` về `false`).
- [ ] **Step 2: Chạy → FAIL.**
- [ ] **Step 3: Implement** chuỗi vi/en, nhánh `authFailureText`; kiểm `lock_page.dart` chỉ đánh dấu lỗi đỏ cho `wrongPin` (đã đúng: `error: failure?.code == wrongPin`), hiển thị `AuthMessage` cho lỗi còn lại.
- [ ] **Step 4: Chạy test auth + `fvm flutter analyze`** → PASS, analyzer sạch.
- [ ] **Step 5: Commit** — `feat(mobile): báo "Cần kết nối mạng để mở khoá" khi hết cửa sổ offline`

### Task 3: Giữ hàng đợi khi phiên hết hạn tự nhiên, gắn tài khoản

**Files:**
- Modify: `lib/features/auth/presentation/viewmodels/auth_view_model.dart` (`bool keepsSyncQueue` trên contract + impl; đặt trong `_run` khi `expired` và trong `sessionExpired()` qua tham số)
- Modify: `lib/features/auth/domain/auth_repository.dart`/`auth_use_cases.dart` nếu cần đưa `naturalExpiry` lên (đã có trong `AuthFailure`)
- Modify: các caller `_auth.sessionExpired()` → `_auth.sessionExpired(natural: error.naturalExpiry)` (11 file, đổi cơ học; tham số mặc định `false`)
- Modify: `lib/features/sync/data/sync_repository_impl.dart`, `lib/features/sync/domain/sync_repository.dart`, `sync_use_cases.dart` (`owner`, `retained`)
- Modify: `lib/features/sync/presentation/viewmodels/sync_view_model.dart`
- Test: `test/features/sync/sync_retention_test.dart` (mới); cập nhật `sync_view_model_test.dart`/`sync_audit_test.dart` nếu hợp đồng đổi

**Interfaces:**
- Consumes: Task 1 `AuthFailure.naturalExpiry`; `AuthRepository.accountEmail()`.
- Produces: `AuthViewModel.keepsSyncQueue: bool`; `AuthViewModel.sessionExpired({bool natural = false})`; `SyncRepository.owner(): Future<String?>`, `setOwner(String?)`, `retained(): Future<bool>`, `setRetained(bool)` — lưu trong cùng map JSON của queue (`'owner'`, `'retained'`), không thêm khóa storage; `SyncUseCases` bọc tương ứng; `SyncViewModel.pendingAfterExpiry: int` (số mục đang giữ, để màn đăng nhập hiển thị).

- [ ] **Step 1: Test lỗi:**
  - natural expiry khi đang có mục → hàng đợi còn, `retained == true`, `owner == email chuẩn hóa (trim+lowercase)`.
  - revoke (401 trước hạn), logout, forgetDevice, deleteAccount, PIN-exhaustion (`naturalExpiry:false`) → hàng đợi bị xóa.
  - đăng nhập lại cùng email → `retained` về false, flush được gọi; khác email → hàng đợi xóa, không gọi submit.
  - khởi động lại ở `signedOut` với `retained == true` → giữ; `retained == false` → xóa (hành vi QA-P2-001 giữ nguyên).
  - mở khóa offline rồi 401 (revoked) → `sessionExpired(natural:false)` → hàng đợi xóa.
  - `owner` được đặt một lần khi stage thành `unlocked` (đọc `accountEmail()`), không ghi lại mỗi lần flush (đếm `vault.write`).
- [ ] **Step 2: Chạy → FAIL.**
- [ ] **Step 3: Implement.** `SyncRepositoryImpl` giữ **bản đọc đã parse trong bộ nhớ** (`_cache`, nạp lười một lần, cập nhật theo ghi, xóa khi `clear`) để mỗi `write`/`lastSyncedAt`/`owner` không đọc + giải mã lại secure storage (hiện mỗi `write` đọc lại map qua `lastSyncedAt()`); mọi thay đổi vẫn ghi qua vault một lần. `DefaultSyncViewModel._authChanged`: khi chuyển sang `signedOut`: nếu `_auth.keepsSyncQueue && items.isNotEmpty` → `setRetained(true)`, không `clear()`; ngược lại `clear()`. Khi chuyển sang `unlocked`: đọc `retained`; nếu true so `owner` với `accountEmail()` chuẩn hóa — khớp thì `setRetained(false)` rồi `flush()`, lệch thì `clear()`; sau đó nếu `owner == null` thì `setOwner(email)`. Nhánh `_bootChecked` ở `signedOut`: chỉ `clear()` khi `!retained`.
- [ ] **Step 4: Chạy toàn bộ `test/features/sync` + `test/features/auth` + analyze** → PASS.
- [ ] **Step 5: Commit** — `feat(mobile): giữ hàng đợi sync khi phiên hết hạn tự nhiên, gắn với tài khoản`

### Task 4: Dòng báo trên màn đăng nhập sau khi hết hạn

**Files:**
- Modify: `lib/core/l10n/app_vi.arb`, `app_en.arb` (`authPendingChanges(count)`: vi `"Còn {count} thay đổi chưa gửi. Đăng nhập lại để gửi."`, en `"{count} changes haven't been sent. Sign in again to send them."`; dùng plural nếu ARB hiện có mẫu plural)
- Modify: `lib/features/auth/presentation/pages/login_page.dart`
- Test: `test/features/auth/login_pending_test.dart` (mới)

**Interfaces:** Consumes `SyncViewModel.pendingAfterExpiry` (Task 3).

- [ ] **Step 1: Test widget:** có mục giữ → login page hiện dòng với đúng số; không có → không hiện; số 1 và số nhiều đúng.
- [ ] **Step 2: FAIL → Step 3: Implement** (dòng nhỏ dưới tiêu đề, dùng `AuthMessage`/token sẵn có) → **Step 4: PASS + analyze.**
- [ ] **Step 5: Commit** — `feat(mobile): báo số thay đổi chưa gửi trên màn đăng nhập`

### Task 5: Thẻ trạng thái offline cho Home và danh sách giao dịch

**Files:**
- Modify: `lib/features/home/presentation/viewmodels/home_view_model.dart` + widget lỗi của Home (tìm bằng `AuthError.network` hiện đang hiện `authNetworkError`)
- Modify: màn danh sách giao dịch (`lib/features/transactions/presentation/...`) tại chỗ hiển thị lỗi tải
- Create: `lib/core/widgets/offline_notice.dart` (`OfflineNotice({required int pending, required VoidCallback onRetry})`)
- Modify: `app_vi.arb`/`app_en.arb`: `offlineNoticeTitle`, `offlineNoticeBody`, `offlineNoticePending(count)`
- Test: `test/core/widgets/offline_notice_test.dart`, mở rộng `test/features/home/home_widget_test.dart`

**Interfaces:** Consumes `SyncViewModel.waiting.length`.
- vi: tiêu đề `"Không có mạng"`; nội dung `"Bạn vẫn có thể ghi giao dịch. Freeva sẽ gửi lại khi có mạng."`; dòng chờ `"{count} thay đổi đang chờ gửi"`; nút `"Thử lại"`.

- [ ] **Step 1: Test:** tải lỗi `network` → hiện `OfflineNotice`, không hiện số dư; có `pending` → hiện dòng đếm; nút "Thử lại" gọi tải lại; lỗi khác `network` vẫn hiện thẻ lỗi cũ; nút ghi giao dịch vẫn bấm được.
- [ ] **Step 2: FAIL → Step 3: Implement** — widget chỉ nhận dữ liệu qua tham số (không đọc VM trong widget con), rebuild phạm vi nhỏ: dùng `ListenableBuilder` trên `SyncViewModel` chỉ quanh dòng đếm, không rebuild cả trang. Dùng token/màu theme, không `Opacity` lồng, `const` ở mọi nơi có thể.
- [ ] **Step 4: PASS + analyze.**
- [ ] **Step 5: Commit** — `feat(mobile): thẻ trạng thái offline cho Home và danh sách giao dịch`

### Task 6: Tài liệu + kiểm chứng toàn bộ

**Files:** Modify `docs/architecture/mobile-auth.md` (dòng "mở khóa hiện cần mạng" → quy tắc mới + giới hạn đồng hồ), `docs/architecture/mobile-sync.md` (hàng đợi giữ khi hết hạn tự nhiên; sửa dòng `sessionExpired` bảng QA-P2-001), `docs/project-state/CHANGELOG.md` và `STATUS.md` theo mẫu hiện có, spec (ghi lệch: hết hạn cứng dùng đồng hồ thô).

- [ ] **Step 1:** `fvm flutter gen-l10n && fvm flutter analyze` → sạch.
- [ ] **Step 2:** `fvm flutter test` → toàn bộ pass (ghi số test).
- [ ] **Step 3:** Cập nhật tài liệu; ghi rõ phần chưa kiểm chứng trên máy thật (mất mạng thật, Face ID thật, khởi động lạnh offline với config cache).
- [ ] **Step 4: Commit** — `docs: cập nhật mở khoá offline và giữ hàng đợi`
