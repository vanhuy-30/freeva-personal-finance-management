# Dự báo chi cuối tháng và ngày dự kiến đạt mục tiêu — BE-P5-E06 / MOB-P5-E06

Contract: [OpenAPI](../../packages/api-contracts/openapi.yaml) `GET /api/v1/spending-forecast`, `GET /api/v1/goals/{id}/forecast`. Màn: Chi tiêu tháng (board `MgSpend*`, `MOB-P6-018`), T.1 (chi tiết mục tiêu) — [pattern](../brand/patterns/R-suggestions-insights.md). Màn Dự báo số dư cũ (`BE-P3-E04`, chỉ tính định kỳ) đã gỡ cùng endpoint `GET /forecast` (2026-11-21); phần "số dư cuối tháng" bên dưới thay nó.

## Chức năng

Hai con số **dự đoán**, không phải số đã xảy ra; app ghi rõ trên màn và nêu cách tính. Tính mỗi lần gọi từ sổ của user, không lưu, không gọi model. Cờ `forecast` tắt hoặc user tắt Gợi ý tự động (`AutoSuggestPolicy`) thì `forecast: null`.

## Dự báo chi (`spendForecast`, thuần)

- Đã chi = chi − hoàn tiền từ đầu tháng tài chính đến hôm nay, chỉ tiền tệ hồ sơ.
- Dự báo = đã chi ÷ số ngày đã qua × số ngày của tháng (làm tròn xuống).
- Rủi ro so với ngân sách cả tháng cùng tiền tệ hồ sơ: dự báo < `spendForecast.mediumRiskPercent` (90%) → thấp, ≤ `spendForecast.highRiskPercent` (100%) → vừa, cao hơn → cao. Không có ngân sách: `risk = null`, app so với `previousMonthMinor` (cả tháng trước).
- `dailyAllowanceMinor` = (ngân sách − đã chi) ÷ số ngày còn lại; null khi không có ngân sách, đã vượt hoặc ngày cuối.
- Chưa đủ `spendForecast.minDays` (3) ngày: `status = insufficient`, không có số dự báo.
- Kèm `cumulative` (đã chi cộng dồn từng ngày, cho biểu đồ) và `topCategories` (3 danh mục gốc chi nhiều nhất, con gộp vào cha).

## Số dư cuối tháng (`balanceOutlook`, thuần; chốt 2026-11-21)

Trả lời "cuối tháng tôi còn bao nhiêu", nằm trong `forecast.balance` (null khi không có ví không phải thẻ cùng tiền tệ hồ sơ).

- Số dư hiện tại = ví chưa lưu trữ, không phải thẻ tín dụng, tiền tệ hồ sơ.
- Khoản chắc chắn = các lần tới hạn của quy tắc định kỳ thu/chi đang bật (cùng tiền tệ, không gắn ví thẻ) từ hôm nay đến hết tháng tài chính. Ngày hôm nay tính.
- Chi thường ngày = chi − hoàn tiền **không do quy tắc định kỳ ghi** (`transactions.recurringRuleId` null) từ đầu tháng đến hôm nay ÷ số ngày đã qua. Loại khoản định kỳ để khỏi đếm hai lần với khoản định kỳ sắp đến. Chưa đủ `spendForecast.minDays` ngày thì `null`, chỉ còn số dư cộng trừ khoản chắc chắn.
- Đi từng ngày đến hết tháng: cộng thu, trừ chi định kỳ vào đúng ngày, trừ nhịp chi thường ngày mỗi ngày sau hôm nay. `endMinor` là số dư ngày cuối; `endLowMinor`/`endHighMinor` khi chi thường ngày cao/thấp hơn nhịp 25% (hằng `VARIABLE_SPREAD_PERCENT`); `runsOutOn` là ngày đầu tiên số dư xuống dưới 0.
- Chưa tính: thanh toán thẻ tín dụng, trả góp, khoản vay, hóa đơn lịch không đi qua quy tắc định kỳ. Chi bằng thẻ vẫn nằm trong nhịp chi thường ngày (không trừ ví cho đến khi trả thẻ), nên số hơi thận trọng.

## Ngày dự kiến đạt mục tiêu (`goalForecast`, thuần)

- Mức góp trung bình = (góp − rút) trong `goalForecast.months` (3) tháng dương lịch **đã qua trọn** ÷ số tháng đó. Tháng đang chạy không tính (chốt 2026-11-12), để user chưa góp tháng này không làm số tụt.
- Còn thiếu ÷ mức góp, làm tròn lên = số tháng cần; tháng dự kiến tính từ tháng này. `monthsLate` = tháng dự kiến − tháng hạn (dương là trễ, âm là sớm).
- `reached` khi đã đủ; `insufficient` khi mức góp ≤ 0 (chưa góp, hoặc rút nhiều hơn góp). Theo tiền tệ của mục tiêu. Mục tiêu không phải của user: `404 GOAL_NOT_FOUND`.
- "Cần mỗi tháng để kịp hạn" dùng `requiredPerMonthMinor` sẵn có của mục tiêu.

## Cấu hình

`spendForecast.minDays` (3, 1–15), `spendForecast.mediumRiskPercent` (90, 50–150), `spendForecast.highRiskPercent` (100, 50–200; phải lớn hơn mức vừa), `goalForecast.months` (3, 1–12).

## Code

Module `spend-forecast`: domain thuần, repository Prisma, service (kỳ tài chính từ `reports/domain/report.ts`, ngân sách qua `BudgetService`), hai controller. Test: `spend-forecast.spec.ts`, `test/spend-forecast.integration-spec.ts`.

## App (MOB-P5-E06)

- **Chi tiêu tháng** `/spending` (`MOB-P6-018`, thay màn Phân tích và Dự báo chi): đã chi, ngân sách còn, nên chi mỗi ngày, ngày còn lại; biểu đồ cộng dồn có nét đứt "Dự báo …" và vạch ngân sách (dữ liệu `GET /spending-forecast`; tắt hoặc lỗi thì còn thanh ngân sách); hai mục "Đáng chú ý" đầu và "Xem cả N" mở sheet; danh mục kèm hạn mức. `?notes=1` mở sẵn sheet (thẻ Đáng chú ý trên Tổng quan). Không hiện số dư cuối tháng vì dễ nhầm với ngân sách còn lại.
- **Sẽ thiếu tiền:** thẻ đầu màn khi `pace.expectedShortfall` (từ `GET /budgets/current`) có giá trị: ví thiếu bao nhiêu và khi nào, gồm số trong ví, khoản sắp nhận, khoản phải trả và chi hằng ngày từ nay đến ngày thiếu nhiều nhất. Các dòng cộng đúng bằng số thiếu; app không tự tính. Thẻ tháng ở Tổng quan ghi cùng số này; `shortfallMinor` (chỉ khoản phải trả) giữ cho bản app cũ.
- **T.1** (`goals`): ô "Ngày đạt" trên chi tiết đổi thành "Hạn" (form tạo/sửa giữ "Ngày đạt" theo board I.3). Thẻ "Với mức góp gần đây · Dự kiến đạt MM/yyyy", chip Trễ/Sớm N tháng hoặc Kịp hạn, dải mốc Hôm nay → Hạn → Dự kiến (sớm thì Dự kiến ở giữa), dòng mức góp trung bình và, khi trễ, "Góp X mỗi tháng để kịp hạn." Tải khi mở chi tiết và sau Góp thêm / Rút ra; đã đạt, tắt hoặc lỗi thì không có thẻ.
- Golden Chi tiêu tháng (`test/features/home/`) và T.1.
