# MOB-P6-005 / BE-P6-003 — Chọn tiền tệ trong onboarding

Ngày: 2026-12-11. Canvas: trang **06 · Onboarding và tài khoản**, hàng A1 (bản 296).

## Vì sao

Onboarding hỏi thu nhập theo khoảng "triệu", và mục tiêu tiết kiệm nhập số tiền, nhưng tài khoản mới luôn là VND. Người dùng tiền khác phải trả lời bằng VND rồi tự đổi trong Cá nhân. Task yêu cầu: thêm bước chọn tiền tệ **trước** câu Thu nhập (mặc định theo server, đổi được); khoảng thu nhập và ô "Số tiền" theo tiền đã chọn; mốc khoảng cấu hình **theo từng tiền tệ**, không chỉ `onboarding.incomeBandsVnd`.

## Hướng đã chọn (owner chọn A)

| Hướng | Được | Mất |
|---|---|---|
| **A. Danh sách ngắn seed bằng migration, mỗi tiền tệ một khóa mốc trong app config** (chọn) | Giữ kiểu `money_minor_list` có `currencyCode` sẵn có, web admin sửa được từng tiền; không đổi cách đọc config | Thêm tiền tệ mới cần migration + khóa mới |
| B. Một khóa JSON `{code: [mốc]}` | Thêm tiền không cần đổi registry | Kiểu config mới, form admin mới, mất kiểm tra theo minor digits |
| C. Quy đổi mốc VND sang tiền khác theo tỷ giá | Không cần cấu hình | Số lẻ ("Dưới 212 $"), phụ thuộc tỷ giá, sai ý "khoảng tròn" |

## Quyết định

### Tiền tệ (migration seed, `ON CONFLICT DO NOTHING`)

Tám tiền, trùng với tên đã có trong l10n của app (`currencyName*`):

| Mã | minorDigits | Ký hiệu | Mốc mặc định (đơn vị chính) |
|---|---|---|---|
| VND | 0 | ₫ | 5.000.000 / 10.000.000 / 20.000.000 / 40.000.000 (giữ nguyên) |
| USD | 2 | $ | 1.000 / 2.500 / 5.000 / 10.000 |
| EUR | 2 | € | 1.000 / 2.500 / 5.000 / 10.000 |
| JPY | 0 | ¥ | 200.000 / 300.000 / 500.000 / 800.000 |
| KRW | 0 | ₩ | 2.000.000 / 3.000.000 / 5.000.000 / 8.000.000 |
| CNY | 2 | CN¥ | 5.000 / 10.000 / 20.000 / 40.000 |
| SGD | 2 | S$ | 3.000 / 5.000 / 8.000 / 12.000 |
| THB | 2 | ฿ | 15.000 / 30.000 / 50.000 / 100.000 |

AUD, GBP có tên trong l10n nhưng không seed, để danh sách vừa một màn không cuộn. Mặc định cho tài khoản mới vẫn là VND (`NEW_USER_CURRENCY_CODE`).

### Cấu hình mốc

- Giữ `onboarding.incomeBandsVnd`; thêm `onboarding.incomeBandsUsd`, `…Eur`, `…Jpy`, `…Krw`, `…Cny`, `…Sgd`, `…Thb`. Mỗi khóa `money_minor_list`, `currencyCode` riêng, `minItems 1`, `maxItems 8`, mặc định như bảng trên (lưu theo minor: USD 1.000 → `100000`).
- Web admin: mỗi khóa một dòng, nhãn "Mốc khoảng thu nhập (USD)"…
- App tìm khóa `onboarding.incomeBands` + mã viết hoa chữ đầu (`Usd`). Tiền tệ không có khóa → bỏ qua câu Thu nhập (không có trường hợp này với tám tiền seed).

### Luồng onboarding: bốn câu

```
1 Mục tiêu sử dụng → 2 Tiền tệ → 3 Thu nhập → 4 Mục tiêu tiết kiệm → 5 Hoàn tất
```

- Tiến độ 1/4 … 4/4. Quy tắc "chỉ hỏi ba câu" của A3 đổi thành bốn câu; câu nào cũng "Để sau".
- **Màn 2 Tiền tệ** (board `ObCurrency`): "Thiết lập loại tiền tệ mặc định cho bạn" · "Số dư, ngân sách và mục tiêu sẽ hiện theo tiền tệ này. Bạn có thể đổi lại trong Cá nhân." Một thẻ radio, mỗi dòng: ô ký hiệu 32 px · tên tiếng Việt · mã xám · radio. Chọn sẵn tiền mặc định của server. "Để sau" = giữ mặc định.
- **Màn 3 Thu nhập**: khoảng theo mốc của tiền đã chọn. VND giữ chữ "triệu" ("10 – 20 triệu"). Tiền khác hiện số đủ + ký hiệu ở cuối: "Dưới 1.000 $", "1.000 – 2.500 $", "Trên 10.000 $". Mốc không tròn triệu của VND cũng theo cách này (như hiện nay).
- **Màn 4 Mục tiêu tiết kiệm**: ô "Số tiền" có ký hiệu xám ở cuối ("60.000.000 ₫"), nhập theo minor digits của tiền đã chọn.
- Đổi tiền ở màn 2 sau khi đã chọn khoảng ở màn 3 (quay lại) → xoá khoảng đã chọn và số tiền đã nhập.

### Lưu

- `PATCH /profile/onboarding` nhận thêm `currencyCode` (tùy chọn, phải có trong bảng `Currency`). Server đặt `defaultCurrencyCode` trước, rồi lưu `declaredIncome` với tiền đó.
- Thu nhập khai báo có thêm cột `declaredIncomeCurrencyCode` (Char(3), FK `Currency`, null khi chưa khai báo). Migration điền mã tiền mặc định của user cho các dòng đã có thu nhập. `PUT /profile/declared-income` lưu theo tiền mặc định hiện tại của user. API trả `declaredIncome.currencyCode`.
- Mục tiêu tạo từ onboarding dùng tiền đã chọn.

### Sau onboarding

- **Cá nhân → Thu nhập và kỳ tính** (board `MeMoney`, sửa giá trị mẫu thành "10 – 20 triệu" cho khớp app): dòng Thu nhập hiện khoảng theo tiền của chính nó. Sheet chọn khoảng dùng mốc của tiền tài khoản hiện tại; chọn lại thì lưu theo tiền đó.
- Sheet chọn Tiền tệ mặc định: cùng kiểu dòng như màn 2 (ký hiệu · tên · mã) thay cho mã trơn.
- **Sheet đặt ngân sách** (A3 · 6): ký hiệu ở cuối ô theo tiền tài khoản. Chỉ gợi ý số khi tiền của thu nhập khai báo trùng tiền tài khoản; khác thì ô trống, không có dòng gợi ý. Tương tự "% thu nhập" của mục tiêu.

## Canvas đã sửa (bản 296)

- Mới: `ObCurrency` "A3 · 2. Tiền tệ" (x 1380).
- Đánh số lại: A3 · 3 Thu nhập, 4 / 4b Mục tiêu tiết kiệm, 5 Hoàn tất, 6 Sheet ngân sách, 7 Sheet nhắc.
- Tiến độ /4 trên ObGoals3, ObIncome, ObSaving, ObSavingOther; ký hiệu ₫ ở ô Số tiền.
- Hàng A1 đủ 10 board nên `DailyLogAsk` xuống hàng mới y 914; khối A2 dời xuống 914 px.
- `MeMoney`: giá trị thu nhập "10 – 20 triệu".

## Không làm

- Không quy đổi thu nhập khai báo khi đổi tiền tài khoản.
- Không thêm tiền tệ từ web admin (vẫn qua migration).
- Không đổi màn Hoàn tất, sheet nhắc ghi chi.

## Để người làm tự quyết

Tên hàm/biến, cách nối khóa config trong app, vị trí test. Pattern doc A3 và snapshot `docs/brand/canvas/` cập nhật khi code.
