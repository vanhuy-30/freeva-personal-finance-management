// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class SVi extends S {
  SVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Freeva';

  @override
  String get splashTagline => 'Hành trình tự do tài chính của bạn';

  @override
  String get brandWordmark => 'FREEVA';

  @override
  String get authLogin => 'Đăng nhập';

  @override
  String get authRegister => 'Đăng ký';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Mật khẩu';

  @override
  String get authInvalidInput =>
      'Thông tin chưa hợp lệ. Kiểm tra lại các ô đã nhập.';

  @override
  String get authInvalidCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get authEmailTaken =>
      'Email này đã có tài khoản. Hãy đăng nhập hoặc chọn Quên mật khẩu.';

  @override
  String get authInvalidToken => 'Link không hợp lệ, đã dùng hoặc đã hết hạn.';

  @override
  String authRateLimited(int seconds) {
    return 'Quá nhiều yêu cầu. Thử lại sau $seconds giây.';
  }

  @override
  String get authNetworkError =>
      'Không thể kết nối. Kiểm tra mạng rồi thử lại.';

  @override
  String get authOfflineRequired => 'Cần kết nối mạng để mở khóa';

  @override
  String authPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count thay đổi chưa gửi. Đăng nhập lại để gửi.',
    );
    return '$_temp0';
  }

  @override
  String get authStorageError =>
      'Không thể truy cập bộ nhớ bảo mật. Vui lòng thử lại.';

  @override
  String get authUnavailable =>
      'Chưa thể thực hiện. Kiểm tra cấu hình dịch vụ hoặc sử dụng PIN nếu sinh trắc học không khả dụng.';

  @override
  String authWrongPin(int count) {
    return 'PIN không đúng. Sau $count lần sai, cần đăng nhập lại.';
  }

  @override
  String get authExpired =>
      'Phiên hết hạn, bị thu hồi hoặc PIN sai quá giới hạn. Vui lòng đăng nhập lại.';

  @override
  String get authAccountLocked =>
      'Tài khoản này đang tạm khoá. Liên hệ hỗ trợ Freeva để mở lại nhé.';

  @override
  String get authBiometricReason => 'Xác thực để mở khóa Freeva';

  @override
  String get authUseBiometric => 'Dùng sinh trắc học';

  @override
  String get authSessions => 'Quản lý phiên đăng nhập';

  @override
  String get authCurrentSession => 'Phiên hiện tại';

  @override
  String get authOtherSession => 'Phiên khác';

  @override
  String authSessionExpiry(String date) {
    return 'Hết hạn: $date';
  }

  @override
  String get authRevoke => 'Thu hồi phiên';

  @override
  String get authRevokeAll => 'Đăng xuất mọi phiên';

  @override
  String get authLockNow => 'Khóa ngay';

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authContinue => 'Tiếp tục';

  @override
  String get authCreateAccount => 'Tạo tài khoản';

  @override
  String get authVerifyTitle => 'Xác thực email';

  @override
  String get authRecoverTitle => 'Quên mật khẩu?';

  @override
  String get authRecoverSubtitle => 'Nhập email, Freeva gửi link đặt lại.';

  @override
  String get authNewPasswordTitle => 'Đặt mật khẩu mới';

  @override
  String get authNewPassword => 'Mật khẩu mới';

  @override
  String get authConfirmPassword => 'Nhập lại mật khẩu';

  @override
  String get authPasswordChanged =>
      'Đã đổi mật khẩu. Đăng nhập bằng mật khẩu mới.';

  @override
  String get authPasswordMismatch =>
      'Hai mật khẩu chưa khớp. Vui lòng nhập lại.';

  @override
  String get authInvalidEmail => 'Vui lòng nhập địa chỉ email hợp lệ.';

  @override
  String get authBack => 'Quay lại';

  @override
  String get profileTitle => 'Hồ sơ tài chính';

  @override
  String get profileLanguage => 'Ngôn ngữ';

  @override
  String get profileVietnamese => 'Tiếng Việt';

  @override
  String get profileEnglish => 'Tiếng Anh';

  @override
  String get profileCurrency => 'Tiền tệ mặc định';

  @override
  String get profileCurrencyHint =>
      'Áp dụng mặc định cho dữ liệu mới; không quy đổi số tiền hiện có.';

  @override
  String get profileTimezone => 'Múi giờ';

  @override
  String get profileFiscalDay => 'Ngày bắt đầu tháng tài chính';

  @override
  String get profileFiscalHint =>
      'Chọn ngày từ 1 đến 28 để kỳ tài chính luôn bắt đầu đúng ngày mỗi tháng.';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileCancel => 'Hủy thay đổi';

  @override
  String get profileSaved => 'Đã lưu hồ sơ.';

  @override
  String get profileLoadError => 'Không tải được hồ sơ. Vui lòng thử lại.';

  @override
  String get profileSaveError => 'Chưa lưu được thay đổi. Vui lòng thử lại.';

  @override
  String get profileConflict =>
      'Hồ sơ đã thay đổi trên thiết bị khác. Tải lại trước khi chỉnh sửa.';

  @override
  String get profileReload => 'Tải lại';

  @override
  String get profileInvalid =>
      'Kiểm tra ngôn ngữ, tiền tệ, múi giờ và ngày bắt đầu kỳ (1–28).';

  @override
  String get profileBack => 'Về trang chủ';

  @override
  String get walletTitle => 'Ví của tôi';

  @override
  String get walletAdd => 'Thêm ví';

  @override
  String get walletEdit => 'Sửa ví';

  @override
  String get walletCash => 'Tiền mặt';

  @override
  String get walletBank => 'Ngân hàng';

  @override
  String get walletEwallet => 'Ví điện tử';

  @override
  String get walletCredit => 'Thẻ tín dụng';

  @override
  String get walletName => 'Tên ví';

  @override
  String get walletType => 'Loại ví';

  @override
  String get walletInitialBalance => 'Số dư ban đầu';

  @override
  String get walletHide => 'Ẩn ví';

  @override
  String get walletHiddenEmpty => 'Không có ví đã ẩn.';

  @override
  String get walletInvalid => 'Kiểm tra lại tên và số tiền.';

  @override
  String get walletConflict => 'Ví vừa đổi ở nơi khác. Mở lại để sửa tiếp.';

  @override
  String get walletError => 'Chưa lưu được ví. Thử lại nhé.';

  @override
  String get transactionTitle => 'Giao dịch';

  @override
  String get transactionRecord => 'Ghi giao dịch';

  @override
  String get transactionExpense => 'Chi';

  @override
  String get transactionIncome => 'Thu';

  @override
  String get transactionTransfer => 'Chuyển';

  @override
  String get transactionAll => 'Tất cả';

  @override
  String get transactionAmount => 'Số tiền';

  @override
  String get transactionWallet => 'Ví';

  @override
  String get transactionDestination => 'Ví đích';

  @override
  String get transactionCategory => 'Danh mục';

  @override
  String get transactionAllCategories => 'Tất cả danh mục';

  @override
  String get transactionDate => 'Ngày';

  @override
  String get transactionNotes => 'Ghi chú';

  @override
  String get transactionMerchant => 'Người nhận / cửa hàng';

  @override
  String get transactionTags => 'Nhãn';

  @override
  String get transactionTagCreate => 'Tạo nhãn';

  @override
  String get transactionTagCreateTitle => 'Tạo nhãn mới';

  @override
  String get transactionTagName => 'Tên nhãn';

  @override
  String transactionTagLimit(int count) {
    return 'Tối đa $count nhãn';
  }

  @override
  String get transactionSave => 'Lưu';

  @override
  String get transactionEdit => 'Sửa giao dịch';

  @override
  String get transactionCopy => 'Sao chép';

  @override
  String get transactionDelete => 'Xóa';

  @override
  String get transactionRestore => 'Khôi phục';

  @override
  String get transactionDeleteTitle => 'Xóa giao dịch?';

  @override
  String get transactionDeleteBody =>
      'Giao dịch được xóa mềm và không còn tính vào số dư.';

  @override
  String get transactionCancel => 'Hủy';

  @override
  String get transactionEmpty => 'Chưa có giao dịch.';

  @override
  String get transactionDeletedEmpty => 'Không có giao dịch đã xóa.';

  @override
  String get transactionNoWallet => 'Tạo ví đầu tiên';

  @override
  String get transactionNoWalletBody =>
      'Tiền mặt hay tài khoản ngân hàng đều được, xong là ghi được ngay.';

  @override
  String get transactionCreateWallet => 'Tạo ví';

  @override
  String get transactionShowDeleted => 'Xem giao dịch đã xóa';

  @override
  String get transactionSearch => 'Tìm trong ghi chú';

  @override
  String get transactionInvalid =>
      'Kiểm tra số tiền, ví, danh mục, ngày hoặc tỷ giá. Chi cần danh mục. Chuyển khoản khác tiền tệ chỉ nhận tỷ giá đúng đơn vị.';

  @override
  String get transactionConflict =>
      'Giao dịch đã thay đổi ở nơi khác. Tải lại danh sách trước khi sửa tiếp.';

  @override
  String get transactionError =>
      'Không thể tải hoặc lưu giao dịch. Vui lòng thử lại.';

  @override
  String get transactionReloadRequired =>
      'Dữ liệu đã cũ. Tải lại trước khi ghi tiếp.';

  @override
  String get transactionRate => 'Tỷ giá';

  @override
  String get transactionRateHint =>
      'Nhập tỷ giá thủ công. Số tiền đích phải khớp đúng đơn vị nhỏ nhất, không làm tròn.';

  @override
  String get transactionLoadMore => 'Tải thêm';

  @override
  String get categoryTitle => 'Danh mục';

  @override
  String get categoryAdd => 'Thêm danh mục';

  @override
  String get categoryEdit => 'Sửa danh mục';

  @override
  String get categoryName => 'Tên danh mục';

  @override
  String get categoryColor => 'Màu';

  @override
  String get categoryIcon => 'Biểu tượng';

  @override
  String get categoryHiddenEmpty => 'Không có danh mục đã ẩn.';

  @override
  String get categoryInvalid => 'Kiểm tra lại tên danh mục.';

  @override
  String get categoryConflict =>
      'Danh mục vừa đổi ở nơi khác. Mở lại để sửa tiếp.';

  @override
  String get categoryError => 'Chưa lưu được danh mục. Thử lại nhé.';

  @override
  String get reportTitle => 'Báo cáo tài chính';

  @override
  String get reportOverview => 'Tổng quan';

  @override
  String get reportThisMonth => 'Tháng này';

  @override
  String get reportNetWorth => 'Tài sản ròng';

  @override
  String get reportAssets => 'Tài sản';

  @override
  String get reportLiabilities => 'Nợ';

  @override
  String get reportWeek => 'Tuần';

  @override
  String get reportMonth => 'Tháng';

  @override
  String get reportRange => 'Tuỳ chọn';

  @override
  String get reportPrevious => 'Kỳ trước';

  @override
  String get reportNext => 'Kỳ sau';

  @override
  String get reportApply => 'Xem khoảng này';

  @override
  String get reportError => 'Không thể tải báo cáo. Vui lòng thử lại.';

  @override
  String get reportInvalid => 'Khoảng ngày chưa hợp lệ.';

  @override
  String reportPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String reportAmount(String label, String amount, String currency) {
    return '$label: $amount $currency';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsBack => 'Quay lại';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsProfile => 'Ngôn ngữ, tiền tệ và múi giờ';

  @override
  String get settingsPermissions => 'Quyền hệ thống';

  @override
  String get settingsBiometric => 'Mở khóa bằng sinh trắc';

  @override
  String get settingsBiometricReason => 'Xác thực để đổi mở khóa sinh trắc';

  @override
  String get settingsBiometricOn => 'Đang bật';

  @override
  String get settingsBiometricOff => 'Đang tắt';

  @override
  String get settingsBiometricUnavailable => 'Thiết bị này không có sinh trắc.';

  @override
  String get settingsBiometricPin =>
      'Hãy tạo PIN ở màn khóa trước khi bật sinh trắc.';

  @override
  String get settingsBiometricFailed =>
      'Chưa xác nhận sinh trắc. Cài đặt không đổi.';

  @override
  String get settingsHelp => 'Trợ giúp';

  @override
  String get settingsFaq => 'Câu hỏi thường gặp';

  @override
  String get settingsTerms => 'Điều khoản dịch vụ (nháp)';

  @override
  String get settingsPrivacy => 'Chính sách bảo mật (nháp)';

  @override
  String settingsVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get settingsStorageError =>
      'Chưa lưu được cài đặt trên thiết bị này. Vui lòng thử lại.';

  @override
  String get faqTitle => 'Câu hỏi thường gặp';

  @override
  String get tosTitle => 'Điều khoản sử dụng';

  @override
  String get privacyTitle => 'Quyền riêng tư';

  @override
  String get legalLoadFailed => 'Không tải được nội dung. Thử lại sau.';

  @override
  String get balanceHiddenMask => '••••';

  @override
  String get balanceHide => 'Ẩn số dư';

  @override
  String get balanceShow => 'Hiện số dư';

  @override
  String get settingsPrivacyControls => 'Quyền riêng tư';

  @override
  String get settingsHideBalances => 'Ẩn số dư';

  @override
  String get settingsHideBalancesHelp =>
      'Che số tiền đang hiển thị trên máy này. Ô đang nhập vẫn hiện số bạn gõ.';

  @override
  String get settingsSessionAlerts => 'Cảnh báo phiên mới';

  @override
  String get settingsSessionAlertsHelp =>
      'Báo trên máy này khi có phiên đăng nhập khác. Không gồm email, số dư hay tên thiết bị.';

  @override
  String get sessionAlertTitle => 'Phiên đăng nhập mới';

  @override
  String get sessionAlertBody =>
      'Có phiên đăng nhập khác. Mở Freeva để xem và thu hồi nếu không phải bạn.';

  @override
  String get sessionAlertReview => 'Xem các phiên';

  @override
  String get navOverview => 'Tổng quan';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navReports => 'Báo cáo';

  @override
  String get navMe => 'Cá nhân';

  @override
  String get navRecord => 'Ghi giao dịch';

  @override
  String get commonUndo => 'Hoàn tác';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get balanceHiddenSemantics => 'Đã ẩn';

  @override
  String get keypadDelete => 'Xoá';

  @override
  String get keypadDecimal => 'Dấu phẩy thập phân';

  @override
  String get commonLoading => 'Đang tải';

  @override
  String get passwordShow => 'Hiện mật khẩu';

  @override
  String get passwordHide => 'Ẩn mật khẩu';

  @override
  String get homeDatePattern => 'EEEE, dd/MM';

  @override
  String get homeMonthPattern => 'M';

  @override
  String homeGreeting(String name) {
    return 'Chào $name';
  }

  @override
  String get homeGreetingAnon => 'Chào bạn';

  @override
  String seasonGreetingLine(String greeting, String day) {
    return '$greeting · $day';
  }

  @override
  String get seasonTetTitle => 'Năm mới an khang';

  @override
  String get seasonTetDay => 'Mùng 1 Tết';

  @override
  String get seasonTetLoading => 'Năm mới, hành trình mới.';

  @override
  String seasonNewYearTitle(String year) {
    return 'Chào năm $year';
  }

  @override
  String get seasonNewYearDay => '01 tháng 1';

  @override
  String seasonNewYearLoading(String year) {
    return 'Chào năm $year.';
  }

  @override
  String get seasonNationalTitle => 'Tự hào Việt Nam';

  @override
  String get seasonNationalDay => 'Quốc khánh 2/9';

  @override
  String get seasonReunificationDay => 'Ngày Thống nhất 30/4';

  @override
  String get seasonNationalLoading => 'Tự hào Việt Nam.';

  @override
  String get seasonMidAutumnTitle => 'Trung thu ấm áp';

  @override
  String get seasonMidAutumnDay => 'Rằm tháng Tám';

  @override
  String get seasonMidAutumnLoading => 'Trăng tròn, ước mơ đầy.';

  @override
  String get seasonChristmasTitle => 'Giáng sinh an lành';

  @override
  String get seasonChristmasDay => '25 tháng 12';

  @override
  String get seasonChristmasLoading => 'Một mùa đông ấm áp.';

  @override
  String get homeSearch => 'Tìm giao dịch';

  @override
  String get homeNotifications => 'Thông báo';

  @override
  String get homeNotificationsUnread => 'Thông báo, có tin chưa đọc';

  @override
  String homeOtherCurrency(String amount, String currency, int count) {
    return '$amount $currency · $count ví';
  }

  @override
  String homeIncomeMonth(String month) {
    return 'Thu tháng $month';
  }

  @override
  String homeExpenseMonth(String month) {
    return 'Chi tháng $month';
  }

  @override
  String get homeQuickIncome => 'Ghi thu';

  @override
  String get homeQuickTransfer => 'Chuyển tiền';

  @override
  String get homeQuickWallets => 'Ví của tôi';

  @override
  String get homeQuickInvestments => 'Đầu tư';

  @override
  String get homeQuickMore => 'Xem thêm';

  @override
  String get homeQuickLess => 'Thu gọn';

  @override
  String get homeSpendOther => 'Khác';

  @override
  String get homeSpendEmpty => 'Chưa có khoản chi nào.';

  @override
  String get homeSpendRecord => 'Ghi chi';

  @override
  String homeOtherCurrencySpend(String currency, String amount) {
    return 'Ví $currency: chi $amount $currency tháng này';
  }

  @override
  String homeReviewMonth(String month) {
    return 'Xem lại tháng $month';
  }

  @override
  String homeReviewLine(String expense, String income) {
    return 'Chi $expense · Thu $income';
  }

  @override
  String homeReviewTopIncrease(String category) {
    return '$category tăng nhiều nhất';
  }

  @override
  String homeReviewOverBudget(int percent) {
    return 'Vượt ngân sách $percent%';
  }

  @override
  String get homeCreditTitle => 'Thẻ tín dụng';

  @override
  String homeCreditDue(String date) {
    return 'Đến hạn $date';
  }

  @override
  String get homeRecent => 'Gần đây';

  @override
  String get homeSeeTransactions => 'Xem giao dịch';

  @override
  String get homeRecentEmpty => 'Giao dịch sẽ hiện ở đây';

  @override
  String get homePendingSync => 'Chờ đồng bộ';

  @override
  String get homeErrorTitle => 'Chưa tải được số dư';

  @override
  String get homeErrorBody => 'Dữ liệu của bạn vẫn an toàn.';

  @override
  String homeSpokenExpense(String amount, String currency) {
    return 'trừ $amount $currency';
  }

  @override
  String homeSpokenIncome(String amount, String currency) {
    return 'cộng $amount $currency';
  }

  @override
  String homeSpokenRow(String amount, String title, String detail) {
    return '$amount, $title, $detail';
  }

  @override
  String get homeUncategorized => 'Chưa phân loại';

  @override
  String get notificationsEmpty => 'Bạn chưa có thông báo nào để hiển thị';

  @override
  String get notificationsEmptyBody => 'Nhắc việc và cảnh báo sẽ hiện ở đây.';

  @override
  String get homeSpokenVnd => 'đồng';

  @override
  String get txSearchAction => 'Tìm kiếm';

  @override
  String get txFilterAction => 'Bộ lọc';

  @override
  String get txFilterActive => 'Bộ lọc đang bật';

  @override
  String get txPeriodThisWeek => 'Tuần này';

  @override
  String get txPeriodThisMonth => 'Tháng này';

  @override
  String get txPeriodLastMonth => 'Tháng trước';

  @override
  String get txPeriodCustom => 'Tuỳ chọn';

  @override
  String get txPeriodAllTime => 'Mọi lúc';

  @override
  String txMonthChip(String month) {
    return 'Tháng $month';
  }

  @override
  String txRangeChip(String from, String to) {
    return '$from – $to';
  }

  @override
  String get txToday => 'Hôm nay';

  @override
  String txDayHeader(String day, String date) {
    return '$day · $date';
  }

  @override
  String txDayWithTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String txChipRemove(String label) {
    return 'Bỏ $label';
  }

  @override
  String get txFilterReset => 'Đặt lại';

  @override
  String get txFilterPeriod => 'Thời gian';

  @override
  String get txFilterWallets => 'Ví';

  @override
  String get txFilterCategories => 'Danh mục';

  @override
  String get txFilterTags => 'Nhãn';

  @override
  String get txFilterAny => 'Tất cả';

  @override
  String get txFilterDeleted => 'Đã xoá';

  @override
  String txFilterApply(int count) {
    return 'Xem $count giao dịch';
  }

  @override
  String get txFilterApplyUnknown => 'Xem giao dịch';

  @override
  String get txFilterDone => 'Xong';

  @override
  String get txNoResultTitle => 'Không có giao dịch phù hợp';

  @override
  String get txNoResultBody => 'Thử bỏ bớt bộ lọc.';

  @override
  String get txNoResultClear => 'Xoá bộ lọc';

  @override
  String get txEmptyTitle => 'Chưa có giao dịch';

  @override
  String get txEmptyBody => 'Ghi khoản chi đầu tiên chỉ mất vài giây.';

  @override
  String get txEmptyAction => 'Ghi khoản chi';

  @override
  String get txSearchHint => 'Tìm giao dịch hoặc chức năng';

  @override
  String get txSearchCancel => 'Huỷ';

  @override
  String get txSearchClear => 'Xoá chữ';

  @override
  String txSearchResults(int count) {
    return '$count kết quả';
  }

  @override
  String get txSearchPrompt => 'Tìm theo cửa hàng, ghi chú hoặc số tiền.';

  @override
  String get searchFeaturesTitle => 'Chức năng';

  @override
  String get searchQuickTitle => 'Mở nhanh';

  @override
  String get txDetailCategory => 'Danh mục';

  @override
  String get txDetailWallet => 'Ví';

  @override
  String get txDetailDate => 'Thời gian';

  @override
  String get txBeforeWalletStart =>
      'Ngày này trước khi ví bắt đầu được theo dõi. Giao dịch vào lịch sử và báo cáo, số dư ví giữ nguyên.';

  @override
  String get txDetailTags => 'Nhãn';

  @override
  String get txDetailNotes => 'Ghi chú';

  @override
  String get txDetailFrom => 'Từ';

  @override
  String get txDetailTo => 'Đến';

  @override
  String get txDetailDelete => 'Xoá giao dịch';

  @override
  String get txDetailCopy => 'Sao chép';

  @override
  String get txDetailEdit => 'Sửa';

  @override
  String get txKindExpense => 'khoản chi';

  @override
  String get txKindIncome => 'khoản thu';

  @override
  String get txKindTransfer => 'chuyển ví';

  @override
  String txDeletedToast(String kind) {
    return 'Đã xoá $kind';
  }

  @override
  String get txRestoredToast => 'Đã khôi phục';

  @override
  String get txTrashTitle => 'Đã xoá';

  @override
  String get txTrashBody => 'Khôi phục để đưa giao dịch về danh sách.';

  @override
  String get txTrashRestore => 'Khôi phục';

  @override
  String get txTrashEmpty => 'Không có giao dịch đã xoá';

  @override
  String get txLoadFailed => 'Chưa tải được giao dịch';

  @override
  String get txTransferTitle => 'Chuyển ví';

  @override
  String get txAmountLabel => 'Số tiền';

  @override
  String get txTransferAmountLabel => 'Số tiền chuyển';

  @override
  String get txDateLabel => 'Ngày';

  @override
  String get txMoreButton => 'Ghi chú, cửa hàng, nhãn';

  @override
  String get txSaveExpense => 'Lưu khoản chi';

  @override
  String get txSaveIncome => 'Lưu khoản thu';

  @override
  String get txSaveTransfer => 'Lưu chuyển ví';

  @override
  String get txSaveChanges => 'Lưu thay đổi';

  @override
  String txEditTitle(String kind) {
    return 'Sửa $kind';
  }

  @override
  String get txMerchantLabel => 'Cửa hàng';

  @override
  String get txMerchantHint => 'Ví dụ: Phở Thìn';

  @override
  String get txNotesHint => 'Thêm ghi chú';

  @override
  String get txAddTag => 'Thêm nhãn';

  @override
  String get txPickCategory => 'Chọn danh mục';

  @override
  String get txFindCategory => 'Tìm danh mục';

  @override
  String get txFrequent => 'Hay dùng';

  @override
  String get txNewCategory => 'Tạo danh mục';

  @override
  String get txNewCategoryCta => 'Tạo danh mục mới';

  @override
  String txNewCategoryCtaNamed(String name) {
    return 'Tạo “$name”';
  }

  @override
  String get txNewCategoryName => 'Tên danh mục';

  @override
  String get txNewCategoryNameHint => 'Nhập tên danh mục';

  @override
  String get txNewCategoryExists => 'Đã có danh mục tên này';

  @override
  String get txNewCategoryFailed => 'Chưa tạo được. Thử lại nhé.';

  @override
  String get txNewCategoryNoteExpense =>
      'Sẽ thêm vào danh mục chi. Đổi biểu tượng và màu ở mục Danh mục.';

  @override
  String get txNewCategoryNoteIncome =>
      'Sẽ thêm vào danh mục thu. Đổi biểu tượng và màu ở mục Danh mục.';

  @override
  String get txNewCategoryCreate => 'Tạo và chọn';

  @override
  String get txFindOrCreateTag => 'Tìm hoặc tạo nhãn';

  @override
  String txCreateTag(String name) {
    return 'Tạo nhãn “$name”';
  }

  @override
  String get txSelected => 'Đã chọn';

  @override
  String get txSwap => 'Đổi chiều chuyển';

  @override
  String get txPickWallet => 'Chọn ví';

  @override
  String get txWalletSubExpense => 'Khoản chi sẽ trừ vào ví này';

  @override
  String get txWalletSubIncome => 'Khoản thu sẽ cộng vào ví này';

  @override
  String txRateLabel(String time) {
    return 'Tỷ giá lúc $time';
  }

  @override
  String get txRateEmpty => 'Nhập tỷ giá';

  @override
  String txRateValue(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get txReceived => 'Nhận được';

  @override
  String get txRateTitle => 'Tỷ giá';

  @override
  String get txDateTitle => 'Chọn ngày';

  @override
  String get txDateTimeTitle => 'Chọn thời gian';

  @override
  String get txTimeLabel => 'Giờ';

  @override
  String get txTimeNone => 'Không có giờ';

  @override
  String get txTimeClear => 'Bỏ giờ';

  @override
  String get txDateTimeDone => 'Xong';

  @override
  String get txYesterday => 'Hôm qua';

  @override
  String get txTomorrow => 'Ngày mai';

  @override
  String txSavedToast(String kind) {
    return 'Đã lưu $kind';
  }

  @override
  String txDiscardTitle(String kind) {
    return 'Bỏ $kind đang nhập?';
  }

  @override
  String get txDiscardBody => 'Số tiền và ghi chú sẽ không được lưu.';

  @override
  String get txKeepEditing => 'Tiếp tục nhập';

  @override
  String get txDiscard => 'Bỏ';

  @override
  String get txAmountMissing => 'Nhập số tiền trước khi lưu.';

  @override
  String get txPickDestination => 'Chọn ví nhận tiền.';

  @override
  String get txCategoryMissing => 'Chọn danh mục cho khoản chi.';

  @override
  String get txRateInvalid => 'Tỷ giá chưa hợp lệ với số tiền này.';

  @override
  String walletTotal(int count) {
    return 'Tổng số dư · $count ví';
  }

  @override
  String walletOtherTotal(String amount, int count) {
    return '$amount · $count ví';
  }

  @override
  String get walletSort => 'Sắp xếp';

  @override
  String get walletSortTitle => 'Sắp xếp ví';

  @override
  String get walletSortHint => 'Giữ và kéo, hoặc dùng mũi tên.';

  @override
  String get walletSortDone => 'Xong';

  @override
  String walletMoveUpNamed(String name) {
    return 'Đưa $name lên';
  }

  @override
  String walletMoveDownNamed(String name) {
    return 'Đưa $name xuống';
  }

  @override
  String get walletSortFailed => 'Chưa lưu được thứ tự. Thử lại nhé.';

  @override
  String get walletHiddenTitle => 'Ví đã ẩn';

  @override
  String get walletHiddenHint =>
      'Lịch sử vẫn giữ, khôi phục lúc nào cũng được.';

  @override
  String get walletRestoreShort => 'Khôi phục';

  @override
  String walletRestored(String name) {
    return 'Đã khôi phục $name';
  }

  @override
  String walletRestoreNamed(String name) {
    return 'Khôi phục $name';
  }

  @override
  String walletDueOn(String date) {
    return 'đến hạn $date';
  }

  @override
  String walletTypeCurrency(String type, String currency) {
    return '$type · $currency';
  }

  @override
  String walletMonthIn(String month) {
    return 'Vào tháng $month';
  }

  @override
  String walletMonthOut(String month) {
    return 'Ra tháng $month';
  }

  @override
  String get walletRecordFrom => 'Ghi từ ví này';

  @override
  String get walletTransfer => 'Chuyển ví';

  @override
  String get walletEditCard => 'Sửa thẻ';

  @override
  String get walletNoTransactions => 'Chưa có giao dịch';

  @override
  String get walletNoTransactionsBody => 'Ghi khoản đầu tiên từ ví này.';

  @override
  String get creditNoTransactionsBody => 'Ghi khoản đầu tiên từ thẻ này.';

  @override
  String get walletNotFound => 'Không tìm thấy ví này';

  @override
  String get walletEmptyTitle => 'Chưa có ví';

  @override
  String get walletEmptyBody => 'Thêm ví đầu tiên để bắt đầu ghi.';

  @override
  String get creditDebtLabel => 'Dư nợ · Thẻ tín dụng';

  @override
  String get creditAvailableLabel => 'Còn dùng được';

  @override
  String creditLimit(String amount) {
    return 'Hạn mức $amount';
  }

  @override
  String get creditDueTitle => 'Đến hạn thanh toán';

  @override
  String creditDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'còn $count ngày',
      zero: 'hôm nay',
    );
    return '$_temp0';
  }

  @override
  String get creditCloseTitle => 'Ngày chốt sao kê';

  @override
  String creditCloseValue(int day) {
    return 'Ngày $day hằng tháng';
  }

  @override
  String get creditNotSet => 'Chưa đặt';

  @override
  String get creditRecordFrom => 'Ghi từ thẻ này';

  @override
  String cardPayPeriod(String amount) {
    return 'Kỳ này $amount';
  }

  @override
  String get cardPayHint =>
      'Tiền chuyển từ ví vào thẻ, không tính là khoản chi mới.';

  @override
  String get cardPayOver => 'Nhiều hơn số đang nợ, phần dư sẽ nằm trong thẻ.';

  @override
  String get cardPaySaved => 'Đã ghi khoản trả thẻ';

  @override
  String get creditPay => 'Trả thẻ';

  @override
  String get walletLoadError => 'Chưa tải được ví';

  @override
  String get cardName => 'Tên thẻ';

  @override
  String get walletCurrencyField => 'Tiền tệ';

  @override
  String get walletCurrencyTitle => 'Chọn tiền tệ';

  @override
  String get walletCurrentBalance => 'Số dư hiện tại';

  @override
  String get creditCurrentDebt => 'Dư nợ hiện tại';

  @override
  String get creditInitialDebt => 'Dư nợ ban đầu';

  @override
  String get creditDebtHelp =>
      'Nhập tổng số tiền đang nợ trên thẻ. Nếu có kỳ đã chốt mà chưa trả, nhập số đó ở ô trên để Freeva hiện đúng số cần thanh toán và trừ dần khi bạn trả thẻ.';

  @override
  String get creditStatementDue => 'Đã chốt kỳ trước, còn phải trả';

  @override
  String get creditStatementDueInvalid => 'Không được lớn hơn tổng dư nợ.';

  @override
  String get creditStatementRemaining => 'Kỳ đã chốt cần thanh toán';

  @override
  String get creditLimitField => 'Hạn mức';

  @override
  String get creditMinimumField => 'Số trả tối thiểu';

  @override
  String get creditMinimumTitle => 'Số trả tối thiểu';

  @override
  String get creditCloseField => 'Ngày chốt';

  @override
  String get creditDueField => 'Đến hạn';

  @override
  String creditDayValue(int day) {
    return 'Ngày $day';
  }

  @override
  String get creditPickDay => 'Chọn ngày';

  @override
  String get creditOptionalHint =>
      'Hạn mức, số trả tối thiểu và ngày có thể để trống.';

  @override
  String get walletSave => 'Lưu ví';

  @override
  String get creditSave => 'Lưu thẻ';

  @override
  String get walletSaveChanges => 'Lưu thay đổi';

  @override
  String get walletLockedLabel => 'Loại ví · Tiền tệ';

  @override
  String walletLockedSemantics(String type, String currency) {
    return '$type, $currency, đã khoá vì ví có giao dịch';
  }

  @override
  String walletHiddenToast(String name) {
    return 'Đã ẩn $name';
  }

  @override
  String get walletNameMissing => 'Đặt tên cho ví nhé.';

  @override
  String get walletAmountInvalid => 'Số tiền chưa đúng.';

  @override
  String get dayDueTitle => 'Chọn ngày thanh toán sao kê';

  @override
  String get dayCloseTitle => 'Chọn ngày chốt sao kê';

  @override
  String get dayMonthly => 'Hằng tháng';

  @override
  String dayConfirm(int day) {
    return 'Chọn ngày $day';
  }

  @override
  String get dayClear => 'Để trống';

  @override
  String get dayCloseMark => 'Ngày chốt';

  @override
  String get dayDueMark => 'Ngày đến hạn';

  @override
  String dayMarkedSemantics(int day, String mark) {
    return '$day, $mark';
  }

  @override
  String get categoryTabExpense => 'Chi';

  @override
  String get categoryTabIncome => 'Thu';

  @override
  String get categoryTabs => 'Loại danh mục';

  @override
  String categoryChildCount(int count) {
    return '$count danh mục con';
  }

  @override
  String get categoryHiddenTitle => 'Danh mục đã ẩn';

  @override
  String get categoryHiddenHint => 'Giao dịch cũ vẫn giữ danh mục này.';

  @override
  String get categoryRestoreShort => 'Khôi phục';

  @override
  String categoryRestoreNamed(String name) {
    return 'Khôi phục $name';
  }

  @override
  String categoryRestored(String name) {
    return 'Đã khôi phục $name';
  }

  @override
  String get categoryEmptyTitle => 'Chưa có danh mục';

  @override
  String get categoryEmptyBody => 'Thêm một danh mục để bắt đầu.';

  @override
  String get categoryLoadError => 'Chưa tải được danh mục';

  @override
  String get categoryIconFood => 'Ăn uống';

  @override
  String get categoryIconCoffee => 'Cà phê';

  @override
  String get categoryIconGroceries => 'Đi chợ';

  @override
  String get categoryIconShopping => 'Mua sắm';

  @override
  String get categoryIconClothes => 'Quần áo';

  @override
  String get categoryIconGifts => 'Quà tặng';

  @override
  String get categoryIconTransport => 'Ô tô, xe máy';

  @override
  String get categoryIconBus => 'Xe buýt';

  @override
  String get categoryIconFuel => 'Xăng';

  @override
  String get categoryIconTravel => 'Du lịch';

  @override
  String get categoryIconHousing => 'Nhà';

  @override
  String get categoryIconRepair => 'Sửa chữa';

  @override
  String get categoryIconElectricity => 'Điện';

  @override
  String get categoryIconWater => 'Nước';

  @override
  String get categoryIconInternet => 'Internet';

  @override
  String get categoryIconPhone => 'Điện thoại';

  @override
  String get categoryIconHealth => 'Sức khỏe';

  @override
  String get categoryIconMedicine => 'Thuốc';

  @override
  String get categoryIconSports => 'Thể thao';

  @override
  String get categoryIconFamily => 'Gia đình';

  @override
  String get categoryIconPets => 'Thú cưng';

  @override
  String get categoryIconBeauty => 'Làm đẹp';

  @override
  String get categoryIconEducation => 'Học tập';

  @override
  String get categoryIconBooks => 'Sách';

  @override
  String get categoryIconMusic => 'Âm nhạc';

  @override
  String get categoryIconEntertainment => 'Phim';

  @override
  String get categoryIconGames => 'Trò chơi';

  @override
  String get categoryIconSalary => 'Lương';

  @override
  String get categoryIconBonus => 'Thưởng';

  @override
  String get categoryIconInvestment => 'Đầu tư';

  @override
  String get categoryIconWork => 'Công việc';

  @override
  String get categoryIconOtherIncome => 'Tiết kiệm';

  @override
  String get categoryIconBills => 'Thuế, phí';

  @override
  String get categoryIconInsurance => 'Bảo hiểm';

  @override
  String get categoryIconSubscription => 'Gói định kỳ';

  @override
  String get categoryIconOtherExpense => 'Khác';

  @override
  String get categoryColorNone => 'Không màu';

  @override
  String get categoryColorBrandPrimary => 'Xanh dương';

  @override
  String get categoryColorBlueDeep => 'Xanh dương đậm';

  @override
  String get categoryColorBrandSecondary => 'Xanh trời';

  @override
  String get categoryColorOceanDeep => 'Xanh biển đậm';

  @override
  String get categoryColorBrandAccent => 'Tím';

  @override
  String get categoryColorVioletDeep => 'Tím đậm';

  @override
  String get categoryColorSuccess => 'Xanh lá';

  @override
  String get categoryColorWarning => 'Vàng';

  @override
  String get categoryColorBlueLight => 'Xanh dương nhạt';

  @override
  String get categoryColorBrandHighlight => 'Xanh trời nhạt';

  @override
  String get categoryColorVioletLight => 'Tím nhạt';

  @override
  String get categoryColorGreenLight => 'Xanh lá nhạt';

  @override
  String get categoryColorYellowLight => 'Vàng nhạt';

  @override
  String get categoryColorPink => 'Hồng';

  @override
  String get categoryColorOrange => 'Cam';

  @override
  String get categoryColorBrown => 'Nâu';

  @override
  String get categoryColorLime => 'Xanh chanh';

  @override
  String get categoryColorOlive => 'Ô liu';

  @override
  String get categoryColorPlum => 'Mận';

  @override
  String get categoryColorGray => 'Xám';

  @override
  String get categoryIconGroupFood => 'Ăn uống · mua sắm';

  @override
  String get categoryIconGroupHome => 'Đi lại · nhà cửa';

  @override
  String get categoryIconGroupLife => 'Sức khỏe · gia đình · giải trí';

  @override
  String get categoryIconGroupMoney => 'Thu nhập · tài chính';

  @override
  String get categoryPickParent => 'Chọn danh mục chính';

  @override
  String get categoryNameMissing => 'Đặt tên cho danh mục nhé.';

  @override
  String get categoryMoreIcons => 'Thêm biểu tượng';

  @override
  String get categoryIconSearch => 'Tìm: xăng, thú cưng…';

  @override
  String get categoryIconSearchLabel => 'Tìm biểu tượng';

  @override
  String get categoryIconDone => 'Xong';

  @override
  String get categoryIconNoMatch => 'Không thấy biểu tượng nào.';

  @override
  String get categorySave => 'Lưu danh mục';

  @override
  String get categorySaveChanges => 'Lưu thay đổi';

  @override
  String get categoryHideShort => 'Ẩn';

  @override
  String get categoryDeleteShort => 'Xoá';

  @override
  String categoryChildrenBlock(int count) {
    return 'Còn $count danh mục con';
  }

  @override
  String categoryHiddenToast(String name) {
    return 'Đã ẩn $name';
  }

  @override
  String categoryDeletedToast(String name) {
    return 'Đã xoá $name';
  }

  @override
  String categoryDeleteQuestion(String name) {
    return 'Xoá “$name”?';
  }

  @override
  String get categoryDeleteNoUndo => 'Không khôi phục được.';

  @override
  String categoryDeleteMove(int count) {
    return 'Không khôi phục được. $count giao dịch sẽ chuyển sang:';
  }

  @override
  String get categoryMoveTo => 'Chuyển giao dịch sang';

  @override
  String get reportYear => 'Năm';

  @override
  String reportYearTitle(String year) {
    return 'Năm $year';
  }

  @override
  String get reportMonthTitlePattern => '\'Tháng\' M, yyyy';

  @override
  String get reportShortDatePattern => 'dd/MM';

  @override
  String reportRangeDays(int count) {
    return '$count ngày';
  }

  @override
  String get reportAverageDay => 'Chi trung bình/ngày';

  @override
  String get reportBudgetSet => 'Đặt ngân sách tháng';

  @override
  String get reportBudgetSoon => 'Ngân sách sắp có';

  @override
  String get reportTrendTitle => 'Xu hướng chi';

  @override
  String get reportTotalIncome => 'Tổng thu nhập';

  @override
  String get reportTotalExpense => 'Tổng chi tiêu';

  @override
  String get reportSavings => 'Tiết kiệm (thu − chi)';

  @override
  String get reportSavingsRate => 'Tỷ lệ tiết kiệm';

  @override
  String get reportWalletTotal => 'Tổng số dư ví';

  @override
  String get reportCompareSame => 'so cùng kỳ';

  @override
  String get reportCompareWeekStart => 'so đầu tuần';

  @override
  String get reportCompareMonthStart => 'so đầu tháng';

  @override
  String get reportCompareYearStart => 'so đầu năm';

  @override
  String reportCompareChange(String change, String previous) {
    return '$change so với $previous';
  }

  @override
  String reportVsWeekDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'So với $days ngày đầu tuần trước',
    );
    return '$_temp0';
  }

  @override
  String get reportVsWeek => 'So với tuần trước';

  @override
  String reportVsMonthDays(int days, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'So với $days ngày đầu tháng $month',
    );
    return '$_temp0';
  }

  @override
  String reportVsMonth(String month) {
    return 'So với tháng $month';
  }

  @override
  String reportVsPeriodDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'So với $days ngày đầu kỳ trước',
    );
    return '$_temp0';
  }

  @override
  String get reportVsPeriod => 'So với kỳ trước';

  @override
  String reportVsYearSame(String year) {
    return 'So với cùng kỳ $year';
  }

  @override
  String reportVsYear(String year) {
    return 'So với $year';
  }

  @override
  String get reportComparePeriod => 'so kỳ trước';

  @override
  String reportBudgetUsed(String percent) {
    return 'Đã dùng $percent% ngân sách';
  }

  @override
  String reportBudgetLeft(String amount) {
    return 'Còn $amount';
  }

  @override
  String reportBudgetOver(String amount) {
    return 'Vượt $amount';
  }

  @override
  String get reportNoChange => 'Không đổi';

  @override
  String get reportCompareNoData => 'Chưa có dữ liệu kỳ trước';

  @override
  String reportTrendPartial(int elapsed, int total) {
    return '* Mới qua $elapsed/$total ngày, chưa tính vào trung bình';
  }

  @override
  String reportTrendSameWeek(int days) {
    return 'Cùng kỳ tuần trước ($days ngày): ';
  }

  @override
  String reportTrendSameMonth(String month, int days) {
    return 'Cùng kỳ tháng $month ($days ngày): ';
  }

  @override
  String reportTrendSameYear(String year, int days) {
    return 'Cùng kỳ năm $year ($days ngày): ';
  }

  @override
  String get reportCompareWeek => 'so tuần trước';

  @override
  String reportCompareMonth(String month) {
    return 'so tháng $month';
  }

  @override
  String get reportCompareYear => 'so năm trước';

  @override
  String reportChangePoints(String points) {
    return '$points điểm';
  }

  @override
  String get reportFlowTitleWeek => 'Dòng tiền trong tuần';

  @override
  String get reportFlowTitleMonth => 'Dòng tiền trong tháng';

  @override
  String get reportFlowTitleYear => 'Dòng tiền trong năm';

  @override
  String get reportFlowTitleRange => 'Dòng tiền trong kỳ';

  @override
  String get reportFlowSubDay => 'Thu − chi, cộng dồn';

  @override
  String get reportFlowSubWeek => 'Thu − chi, cộng dồn theo tuần';

  @override
  String get reportFlowSubMonth => 'Thu − chi, cộng dồn theo tháng';

  @override
  String get reportFlowZero => 'Mốc 0';

  @override
  String reportFlowToday(String date) {
    return '$date · hôm nay';
  }

  @override
  String reportFlowBiggestIncome(String date) {
    return 'Thu lớn nhất · $date';
  }

  @override
  String reportFlowBiggestExpense(String date) {
    return 'Chi lớn nhất · $date';
  }

  @override
  String get reportFlowBiggestIncomeNone => 'Thu lớn nhất';

  @override
  String get reportFlowBiggestExpenseNone => 'Chi lớn nhất';

  @override
  String get reportFlowNone => '—';

  @override
  String get reportFlowEmpty => 'Chưa có thu chi trong kỳ này';

  @override
  String get reportFlowEmptyBody =>
      'Biểu đồ dòng tiền sẽ hiện khi bạn ghi giao dịch đầu tiên.';

  @override
  String reportFlowSemantics(String last, String high, String low) {
    return 'Dòng tiền ròng cộng dồn: hiện $last, cao nhất $high, thấp nhất $low';
  }

  @override
  String get reportTrendOngoing => 'Đang diễn ra';

  @override
  String get reportBreakdownTitle => 'Cơ cấu';

  @override
  String get reportBreakdownPageExpense => 'Cơ cấu chi tiêu';

  @override
  String get reportBreakdownPageIncome => 'Cơ cấu thu nhập';

  @override
  String reportBreakdownCount(int count) {
    return '$count danh mục';
  }

  @override
  String get reportBreakdownNote =>
      'Danh mục con được gộp vào danh mục cha. Chạm một dòng để xem từng giao dịch.';

  @override
  String get reportInWeek => 'Trong tuần';

  @override
  String reportInMonth(String month) {
    return 'Trong tháng $month';
  }

  @override
  String reportInYear(String year) {
    return 'Trong năm $year';
  }

  @override
  String get reportInRange => 'Trong khoảng đã chọn';

  @override
  String get reportDetail => 'Chi tiết';

  @override
  String get reportDebtTitle => 'Nợ và vay';

  @override
  String get reportDebtChange => 'Dư nợ thay đổi';

  @override
  String get reportDebtFalling => 'Đang giảm';

  @override
  String get reportDebtRising => 'Đang tăng';

  @override
  String get reportDebtPaid => 'Đã trả trong kỳ';

  @override
  String get reportDebtBorrowed => 'Vay và dùng thẻ thêm';

  @override
  String reportDebtDue(String amount, String date) {
    return 'Sắp phải trả: $amount khoản vay vào $date';
  }

  @override
  String reportDebtDueNoAmount(String date) {
    return 'Khoản vay đến hạn $date';
  }

  @override
  String get reportInvestTitle => 'Đầu tư';

  @override
  String get reportInvestPnlMonth => 'Lãi/lỗ trong tháng';

  @override
  String get reportInvestPnl => 'Lãi/lỗ trong kỳ';

  @override
  String get reportInvestAdded => 'Đầu tư thêm';

  @override
  String get reportInvestWithdrawn => 'Đã rút hoặc bán';

  @override
  String reportTrendAverageWeeks(int count) {
    return 'Trung bình $count tuần';
  }

  @override
  String reportTrendAverageMonths(int count) {
    return 'Trung bình $count tháng';
  }

  @override
  String reportTrendAverageYears(int count) {
    return 'Trung bình $count năm';
  }

  @override
  String get reportViewExpense => 'Chi';

  @override
  String get reportViewIncome => 'Thu';

  @override
  String get reportViewWallet => 'Ví';

  @override
  String get reportOther => 'Khác';

  @override
  String reportOtherCount(int count) {
    return 'Khác · $count danh mục';
  }

  @override
  String reportFlowIn(String amount) {
    return 'Vào +$amount';
  }

  @override
  String reportFlowOut(String amount) {
    return 'Ra −$amount';
  }

  @override
  String reportFlowTransfer(String amount) {
    return 'Chuyển ví $amount';
  }

  @override
  String reportEmptyTitle(String period) {
    return 'Chưa có số liệu $period';
  }

  @override
  String get reportEmptyHint => 'Ghi giao dịch để thấy số liệu.';

  @override
  String get reportBackWeek => 'Về tuần này';

  @override
  String get reportBackMonth => 'Về tháng này';

  @override
  String get reportBackYear => 'Về năm nay';

  @override
  String get reportUnitThousand => 'k';

  @override
  String get reportUnitMillion => 'tr';

  @override
  String get reportUnitBillion => 'tỷ';

  @override
  String reportTrendSemantics(int count, String items) {
    return 'Chi $count kỳ gần nhất: $items';
  }

  @override
  String reportMonthShort(String month) {
    return 'T$month';
  }

  @override
  String get reportRangeTitle => 'Chọn khoảng ngày';

  @override
  String get reportQuick7 => '7 ngày qua';

  @override
  String get reportQuick30 => '30 ngày qua';

  @override
  String get reportQuickQuarter => 'Quý này';

  @override
  String get reportWeekdays => 'T2,T3,T4,T5,T6,T7,CN';

  @override
  String get reportRangePickStart => 'Chọn ngày đầu';

  @override
  String get reportRangePickEnd => 'Chọn ngày cuối';

  @override
  String reportDayFrom(String date) {
    return 'Từ $date';
  }

  @override
  String reportDayTo(String date) {
    return 'Đến $date';
  }

  @override
  String reportDayToday(String date) {
    return 'Hôm nay, $date';
  }

  @override
  String reportShareExpense(String percent) {
    return '$percent% tổng chi';
  }

  @override
  String reportShareIncome(String percent) {
    return '$percent% tổng thu';
  }

  @override
  String reportShareCount(String share, int count) {
    return '$share · $count giao dịch';
  }

  @override
  String get reportTransactions => 'Giao dịch';

  @override
  String get reportLoadMore => 'Xem thêm';

  @override
  String get reportSortNewest => 'Mới nhất';

  @override
  String get reportSortOldest => 'Cũ nhất';

  @override
  String get reportSortLargest => 'Lớn nhất';

  @override
  String get reportSortSmallest => 'Nhỏ nhất';

  @override
  String get reportSortLabel => 'Sắp xếp giao dịch';

  @override
  String get reportLargestError => 'Không tải được giao dịch';

  @override
  String get meTitle => 'Cá nhân';

  @override
  String get meGroupApp => 'Ứng dụng';

  @override
  String get meWallets => 'Ví của tôi';

  @override
  String get meCategories => 'Danh mục';

  @override
  String get meTags => 'Nhãn';

  @override
  String get meRecurring => 'Định kỳ';

  @override
  String get meCalendar => 'Lịch tài chính';

  @override
  String get meCurrency => 'Tiền tệ mặc định';

  @override
  String get calendarTitle => 'Lịch tài chính';

  @override
  String get calendarLoadError => 'Không tải được lịch';

  @override
  String get calendarUpcoming => 'Sắp tới trong tháng';

  @override
  String get calendarUpcomingEmpty => 'Không còn khoản nào sắp tới.';

  @override
  String get calendarDayEmpty => 'Không có khoản nào';

  @override
  String calendarAutoOn(String date) {
    return 'Tự ghi ngày $date';
  }

  @override
  String calendarDayA11y(String date, int count) {
    return '$date, $count khoản';
  }

  @override
  String get calendarPrevMonth => 'Tháng trước';

  @override
  String get calendarNextMonth => 'Tháng sau';

  @override
  String get calendarSectionTransactions => 'Giao dịch';

  @override
  String get calendarSectionRecurring => 'Định kỳ';

  @override
  String get calendarSectionBills => 'Hóa đơn';

  @override
  String get billsStatusPaid => 'Đã trả';

  @override
  String get recurringTitle => 'Định kỳ và hóa đơn';

  @override
  String get recurringAdd => 'Thêm định kỳ';

  @override
  String get recurringSave => 'Lưu';

  @override
  String get recurringEmptyTitle => 'Chưa có khoản định kỳ';

  @override
  String get recurringEmptyBody =>
      'Thêm tiền nhà, lương hay hóa đơn điện, nước để Freeva ghi hoặc nhắc đúng hạn.';

  @override
  String get recurringLoadError => 'Không tải được định kỳ';

  @override
  String get recurringAmount => 'Số tiền';

  @override
  String get recurringWallet => 'Ví';

  @override
  String get recurringCounterWallet => 'Ví nhận';

  @override
  String get recurringCategory => 'Danh mục';

  @override
  String get recurringTypeExpense => 'Chi';

  @override
  String get recurringTypeIncome => 'Thu';

  @override
  String get recurringTypeTransfer => 'Chuyển';

  @override
  String get meBudget => 'Ngân sách tháng';

  @override
  String get budgetTitle => 'Ngân sách tháng';

  @override
  String get budgetSave => 'Lưu';

  @override
  String get budgetSaved => 'Đã lưu ngân sách';

  @override
  String get budgetCleared => 'Đã xoá ngân sách';

  @override
  String get budgetLoadError => 'Chưa tải được ngân sách';

  @override
  String get budgetOverallLimit => 'Hạn mức tháng';

  @override
  String get budgetCategoryLimit => 'Hạn mức danh mục';

  @override
  String get budgetTapToSet => 'Chạm để đặt';

  @override
  String get budgetCategoriesTitle => 'Theo danh mục';

  @override
  String get budgetCategoriesHint =>
      'Tuỳ chọn: đặt hạn mức cho từng danh mục chi.';

  @override
  String get budgetAddCategory => 'Thêm danh mục';

  @override
  String get budgetNoCategories => 'Không còn danh mục chi để thêm';

  @override
  String get budgetUnknownCategory => 'Danh mục';

  @override
  String get budgetClearTitle => 'Xoá ngân sách?';

  @override
  String get budgetClearBody =>
      'Thanh đã chi trên Tổng quan sẽ ẩn đi đến khi bạn đặt lại.';

  @override
  String get budgetClearAction => 'Xoá ngân sách';

  @override
  String budgetUsedThisMonth(String percent) {
    return 'Tháng này đã dùng $percent%';
  }

  @override
  String get budgetSeeSpending => 'Xem chi tiêu';

  @override
  String budgetCategoryUsed(String percent) {
    return 'Đã dùng $percent%';
  }

  @override
  String budgetCategoryLeft(String amount) {
    return 'Còn $amount';
  }

  @override
  String budgetCategoryOver(String amount) {
    return 'Vượt $amount';
  }

  @override
  String budgetCategoryRemove(String name) {
    return 'Xoá hạn mức $name';
  }

  @override
  String get budgetThresholdsTitle => 'Ngưỡng cảnh báo';

  @override
  String get budgetThresholdsSheetTitle => 'Thông báo khi chạm ngân sách';

  @override
  String budgetThresholdsDefaultHint(String levels) {
    return 'Mặc định $levels.';
  }

  @override
  String get budgetScopeDefault => 'Mọi tháng';

  @override
  String get budgetScopeMonth => 'Tháng này';

  @override
  String get budgetScopeMonthHint =>
      'Đang dùng hạn mức mặc định. Lưu sẽ tạo chỉnh riêng cho tháng này.';

  @override
  String get budgetScopeMonthOverrideHint =>
      'Tháng này có hạn mức riêng, không theo mặc định.';

  @override
  String get budgetClearMonthTitle => 'Bỏ chỉnh tháng này?';

  @override
  String get budgetClearMonthBody =>
      'Tháng này sẽ lại dùng hạn mức mặc định (nếu có).';

  @override
  String get budgetClearMonthAction => 'Bỏ chỉnh tháng';

  @override
  String get budgetMonthCleared => 'Đã bỏ chỉnh tháng này';

  @override
  String get meFiscal => 'Tháng tính từ';

  @override
  String meFiscalDay(int day) {
    return 'Ngày $day';
  }

  @override
  String get meGoals => 'Mục tiêu';

  @override
  String get meTheme => 'Giao diện';

  @override
  String get meFestiveDecor => 'Trang trí ngày lễ';

  @override
  String get meThemeLight => 'Sáng';

  @override
  String get meThemeDark => 'Tối';

  @override
  String get meThemeSystem => 'Theo máy';

  @override
  String get meLanguage => 'Ngôn ngữ';

  @override
  String get meNotifications => 'Thông báo';

  @override
  String get meSecurity => 'Bảo mật';

  @override
  String get meSecurityValueBiometric => 'PIN · Sinh trắc';

  @override
  String get meSecurityValuePin => 'PIN';

  @override
  String get meFaq => 'Câu hỏi thường gặp';

  @override
  String get meFeedback => 'Góp ý';

  @override
  String get meSoon => 'Sắp có';

  @override
  String get meLogout => 'Đăng xuất';

  @override
  String get meLogoutTitle => 'Đăng xuất khỏi máy này?';

  @override
  String get meLogoutBody => 'Dữ liệu vẫn nằm trong tài khoản của bạn.';

  @override
  String get meProfileTitle => 'Hồ sơ';

  @override
  String get meProfileName => 'Tên hiển thị';

  @override
  String get meProfileEmail => 'Email';

  @override
  String get meChange => 'Đổi';

  @override
  String get meSave => 'Lưu thay đổi';

  @override
  String get meSaved => 'Đã lưu';

  @override
  String get meSaveError => 'Chưa lưu được. Thử lại nhé.';

  @override
  String get meConflict =>
      'Đã thay đổi trên máy khác. Tải lại rồi thử lại nhé.';

  @override
  String meAvatarSemantics(String letter) {
    return 'Ảnh đại diện, chữ $letter';
  }

  @override
  String get meSecUnlock => 'Mở khoá';

  @override
  String get meSecPin => 'Khoá bằng mã PIN';

  @override
  String get meSecPinSub => 'Khi mở lại Freeva';

  @override
  String get meSecBiometric => 'Mở bằng sinh trắc';

  @override
  String get meSecChangePin => 'Đổi mã PIN';

  @override
  String get meSecLogin => 'Đăng nhập';

  @override
  String get meSecSessions => 'Phiên đăng nhập';

  @override
  String get meSecChangePassword => 'Đổi mật khẩu';

  @override
  String get meSessionThis => 'Máy này';

  @override
  String get meSessionInUse => 'Đang dùng';

  @override
  String get meSessionUnknown => 'Thiết bị không rõ';

  @override
  String meSessionSince(String date) {
    return 'Đăng nhập $date';
  }

  @override
  String get meSessionActiveNow => 'Vừa dùng';

  @override
  String meSessionActiveHours(int count) {
    return '$count giờ trước';
  }

  @override
  String meSessionActiveDays(int count) {
    return '$count ngày trước';
  }

  @override
  String get meRevoke => 'Đăng xuất';

  @override
  String meRevokeSemantics(String device) {
    return 'Đăng xuất $device';
  }

  @override
  String get meRevokeTitle => 'Đăng xuất thiết bị này?';

  @override
  String get meRevokeBody => 'Máy đó sẽ phải đăng nhập lại.';

  @override
  String get meRevokeOthers => 'Đăng xuất khỏi mọi thiết bị';

  @override
  String get meRevokeOthersTitle => 'Đăng xuất khỏi mọi thiết bị?';

  @override
  String get meRevokeOthersBody => 'Máy này vẫn đăng nhập.';

  @override
  String get meChangePinTitle => 'Đổi mã PIN';

  @override
  String get mePinCurrent => 'Mã PIN hiện tại';

  @override
  String get mePinNew => 'Mã PIN mới';

  @override
  String get mePinRepeat => 'Nhập lại mã PIN mới';

  @override
  String mePinWrong(int count) {
    return 'Mã PIN chưa đúng. Sai $count lần thì phải đăng nhập lại.';
  }

  @override
  String get mePinMismatch => 'Hai mã PIN mới chưa khớp.';

  @override
  String get mePinSame => 'Chọn mã PIN khác mã cũ nhé.';

  @override
  String get mePinInvalid => 'Mã PIN gồm 6 chữ số.';

  @override
  String get mePinChanged => 'Đã đổi mã PIN';

  @override
  String get meChangePasswordTitle => 'Đổi mật khẩu';

  @override
  String get mePasswordCurrent => 'Mật khẩu hiện tại';

  @override
  String get mePasswordNew => 'Mật khẩu mới';

  @override
  String get mePasswordRepeat => 'Nhập lại mật khẩu mới';

  @override
  String mePasswordHint(int count) {
    return 'Từ $count ký tự, có cả chữ và số.';
  }

  @override
  String get mePasswordWrong => 'Mật khẩu hiện tại chưa đúng.';

  @override
  String mePasswordWeak(int count) {
    return 'Dùng từ $count ký tự, có cả chữ và số, khác mật khẩu cũ.';
  }

  @override
  String get mePasswordMismatch => 'Hai mật khẩu mới chưa khớp.';

  @override
  String get mePasswordChanged => 'Đã đổi mật khẩu. Các máy khác đã đăng xuất.';

  @override
  String meBusyRetry(int minutes) {
    return 'Thử lại sau $minutes phút nhé.';
  }

  @override
  String get meNetworkError => 'Chưa kết nối được. Kiểm tra mạng nhé.';

  @override
  String get meSecAlways => 'Luôn bật';

  @override
  String get tagsSearch => 'Tìm nhãn';

  @override
  String get tagsAdd => 'Tạo nhãn';

  @override
  String get tagsName => 'Tên nhãn';

  @override
  String get tagsRenameTitle => 'Đổi tên nhãn';

  @override
  String get tagsRename => 'Đổi tên';

  @override
  String get tagsDelete => 'Xoá';

  @override
  String tagsDeleteTitle(String name) {
    return 'Xoá nhãn “$name”?';
  }

  @override
  String get tagsDeleteBody => 'Giao dịch vẫn còn, chỉ gỡ nhãn này.';

  @override
  String get tagsEmptyTitle => 'Chưa có nhãn nào';

  @override
  String get tagsEmptyBody => 'Gắn nhãn để gom giao dịch theo cách của bạn.';

  @override
  String get tagsNoMatch => 'Không có nhãn khớp';

  @override
  String get tagsLoadError => 'Không tải được nhãn';

  @override
  String tagsRowSemantics(String name, int count) {
    return '$name, $count giao dịch';
  }

  @override
  String tagsMore(String name) {
    return 'Tác vụ cho $name';
  }

  @override
  String get fbHeading => 'Bạn muốn nói gì với Freeva?';

  @override
  String get fbKindBug => 'Lỗi';

  @override
  String get fbKindIdea => 'Ý tưởng';

  @override
  String get fbKindPraise => 'Lời khen';

  @override
  String get fbAbout => 'Về phần nào?';

  @override
  String get fbTopicRecord => 'Ghi chi';

  @override
  String get fbTopicReports => 'Báo cáo';

  @override
  String get fbTopicWallets => 'Ví';

  @override
  String get fbTopicCategories => 'Danh mục';

  @override
  String get fbTopicAppearance => 'Giao diện';

  @override
  String get fbTopicOther => 'Khác';

  @override
  String get fbLabelBug => 'Bạn gặp lỗi gì?';

  @override
  String get fbLabelIdea => 'Ý tưởng của bạn';

  @override
  String get fbLabelPraise => 'Bạn thích điều gì?';

  @override
  String fbCount(int count) {
    return '$count/2000';
  }

  @override
  String get fbReply => 'Trả lời tôi qua email';

  @override
  String get fbSend => 'Gửi góp ý';

  @override
  String get fbSending => 'Đang gửi…';

  @override
  String get fbThanks => 'Cảm ơn bạn!';

  @override
  String get fbThanksReply => 'Freeva sẽ đọc và trả lời qua email.';

  @override
  String get fbThanksNoReply => 'Freeva sẽ đọc từng góp ý.';

  @override
  String get fbDone => 'Xong';

  @override
  String get fbError => 'Chưa gửi được. Thử lại nhé.';

  @override
  String get faqSearch => 'Tìm câu hỏi';

  @override
  String get faqNoMatch => 'Không có câu hỏi khớp';

  @override
  String get faqMissing => 'Chưa thấy câu trả lời?';

  @override
  String get faqSend => 'Gửi góp ý cho Freeva';

  @override
  String get notifyReminders => 'Nhắc nhở';

  @override
  String get notifyAlerts => 'Cảnh báo';

  @override
  String get notifyRecord => 'Nhắc ghi chi';

  @override
  String get notifyRecordSub => 'Mỗi ngày';

  @override
  String notifyRecordAt(String time) {
    return 'Mỗi ngày lúc $time';
  }

  @override
  String get notifyTimeTitle => 'Chọn giờ nhắc';

  @override
  String notifyTimePick(String time) {
    return 'Chọn $time';
  }

  @override
  String get notifyTimeHour => 'Giờ';

  @override
  String get notifyTimeMinute => 'Phút';

  @override
  String get notifyInboxDailyLogTitle => 'Ghi chi hôm nay';

  @override
  String get notifyInboxDailyLogBody => 'Hôm nay bạn chưa ghi khoản nào.';

  @override
  String get notifyDigest => 'Tổng kết chi tiêu';

  @override
  String get notifyDigestSub => 'Mỗi tuần hoặc mỗi tháng';

  @override
  String get notifyBudget => 'Ngân sách sắp hết';

  @override
  String get notifyBudgetSub => 'Khi chạm mốc bạn chọn';

  @override
  String notifyBudgetAt(String levels) {
    return 'Khi chạm $levels';
  }

  @override
  String get notifyBudgetLevels => 'mốc bạn chọn';

  @override
  String get notifyCard => 'Thẻ tín dụng';

  @override
  String get notifyCardSub => 'Sắp đến hạn, sắp chạm hạn mức';

  @override
  String get notifySession => 'Máy mới đăng nhập';

  @override
  String get notifyRecurring => 'Định kỳ và hóa đơn';

  @override
  String get notifyRecurringSub => 'Trước hạn và khi quá hạn';

  @override
  String get notifyGoal => 'Góp vào mục tiêu';

  @override
  String get notifyGoalSub => 'Khi đến hạn đóng góp';

  @override
  String get notifyDebt => 'Nợ đến hạn';

  @override
  String get notifyDebtSub => 'Trước hạn 3 ngày';

  @override
  String get notifyMonthReview => 'Soát tháng';

  @override
  String get notifyMonthReviewSub => 'Đầu mỗi tháng';

  @override
  String get notifyInsight => 'Insight mới';

  @override
  String get notifyInsightSub => 'Khi có gợi ý mới';

  @override
  String get notifyQuietTitle => 'Giờ yên';

  @override
  String get notifyQuietHours => 'Bật giờ yên';

  @override
  String get notifyQuietEdit => 'Khung giờ';

  @override
  String get notifyQuietStart => 'Bắt đầu giờ yên';

  @override
  String get notifyQuietEnd => 'Hết giờ yên';

  @override
  String notifyQuietWindow(String start, String end) {
    return '$start – $end';
  }

  @override
  String get notifyMarkAllRead => 'Đánh dấu đã đọc';

  @override
  String notifyInboxBudgetTitle(String month, String threshold) {
    return 'Ngân sách tháng $month đã chạm $threshold%';
  }

  @override
  String notifyInboxBudgetBody(String threshold) {
    return 'Bạn đã dùng đến $threshold% hạn mức của tháng.';
  }

  @override
  String get notifyInboxRecurringTitle => 'Định kỳ sắp chạy';

  @override
  String notifyInboxRecurringBody(String date) {
    return 'Một giao dịch định kỳ chạy vào $date.';
  }

  @override
  String get notifyInboxCardDueTitle => 'Thẻ sắp đến hạn';

  @override
  String notifyInboxCardDueBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thẻ đến hạn trong $count ngày.',
      one: 'Thẻ đến hạn trong 1 ngày.',
      zero: 'Thẻ đến hạn hôm nay.',
    );
    return '$_temp0';
  }

  @override
  String get notifyInboxCardHighDebtTitle => 'Dư nợ thẻ cao';

  @override
  String notifyInboxCardHighDebtBody(String threshold) {
    return 'Bạn đã dùng đến $threshold% hạn mức thẻ.';
  }

  @override
  String get notifyInboxCardNearLimitTitle => 'Thẻ sắp vượt hạn mức';

  @override
  String notifyInboxCardNearLimitBody(String threshold) {
    return 'Bạn đã dùng đến $threshold% hạn mức thẻ.';
  }

  @override
  String get authOr => 'hoặc';

  @override
  String get authContinueGoogle => 'Tiếp tục với Google';

  @override
  String get authContinueApple => 'Tiếp tục với Apple';

  @override
  String get authNoAccount => 'Chưa có tài khoản?';

  @override
  String get authHaveAccount => 'Đã có tài khoản?';

  @override
  String get authLaterLink => 'Để sau';

  @override
  String get authDone => 'Xong';

  @override
  String authVerifySent(String email) {
    return 'Freeva đã gửi link xác thực tới $email.';
  }

  @override
  String get authVerifyWhyTitle => 'Email đã xác thực giúp bạn';

  @override
  String get authVerifyWhyReset => 'Lấy lại mật khẩu';

  @override
  String get authVerifyWhyAlert => 'Nhận cảnh báo khi có đăng nhập lạ';

  @override
  String get authVerifyWhyNotice =>
      'Không bỏ lỡ thông báo quan trọng về tài khoản';

  @override
  String get authResendPrompt => 'Chưa nhận được?';

  @override
  String get authResendLink => 'Gửi lại';

  @override
  String get authVerificationSent => 'Đã gửi lại link xác thực.';

  @override
  String get authVerifyLater => 'Bạn có thể xác thực sau ở màn hình Cá nhân.';

  @override
  String get authSendResetLink => 'Gửi link đặt lại';

  @override
  String get authResetSentTitle => 'Kiểm tra email';

  @override
  String authResetSent(String email) {
    return 'Nếu $email có tài khoản, Freeva đã gửi link đặt lại.';
  }

  @override
  String get authBackToLogin => 'Về đăng nhập';

  @override
  String get authConfirmNewPassword => 'Nhập lại mật khẩu mới';

  @override
  String get authSaveAndLogin => 'Lưu và đăng nhập';

  @override
  String get authSocialSoon => 'Sắp có';

  @override
  String get authSocialEmailInUse =>
      'Email này đã có tài khoản Freeva. Hãy đăng nhập bằng email và mật khẩu.';

  @override
  String get authSocialNoAccount =>
      'Chưa có tài khoản Freeva cho lựa chọn này. Bấm lại đúng nút vừa chọn để tạo.';

  @override
  String get passwordWeak => 'Chưa đủ';

  @override
  String get passwordGood => 'Khá tốt';

  @override
  String get passwordStrong => 'Rất chắc chắn';

  @override
  String passwordRuleLength(int count) {
    return 'Ít nhất $count ký tự';
  }

  @override
  String get passwordRuleLetterDigit => 'Có cả chữ và số';

  @override
  String get passwordRuleSymbol => 'Thêm ký hiệu như ! @ # để mạnh hơn';

  @override
  String get passwordRuleMatch => 'Hai mật khẩu khớp nhau';

  @override
  String get passwordRuleMet => 'đã đạt';

  @override
  String get passwordRuleNotMet => 'chưa đạt';

  @override
  String get consentLabel => 'Đồng ý điều khoản';

  @override
  String get consentPrefix => 'Tôi đồng ý với ';

  @override
  String get consentTerms => 'Điều khoản sử dụng';

  @override
  String get consentAnd => ' và ';

  @override
  String get consentPrivacy => 'Chính sách bảo mật';

  @override
  String get consentSuffix => ' của Freeva.';

  @override
  String get authPinSetupTitle => 'Đặt mã PIN';

  @override
  String get authPinSetupSub => '6 số để mở khoá Freeva trên máy này.';

  @override
  String get authPinConfirmTitle => 'Nhập lại mã PIN';

  @override
  String get authPinConfirmSub => 'Nhập lại 6 số vừa đặt để chắc chắn.';

  @override
  String get authPinMismatch => 'Hai mã chưa khớp. Đặt lại từ đầu nhé.';

  @override
  String get authConfirm => 'Xác nhận';

  @override
  String get authBiometricTitleFace => 'Thiết lập Face ID';

  @override
  String get authBiometricSubFace => 'Mở khoá Freeva nhanh hơn với Face ID';

  @override
  String get authBiometricTitle => 'Mở khoá nhanh hơn';

  @override
  String get authBiometricSub =>
      'Dùng vân tay hoặc khuôn mặt thay cho nhập PIN.';

  @override
  String get authBiometricSetup => 'Thiết lập';

  @override
  String get authLockTitle => 'Nhập mã PIN';

  @override
  String get authLockWelcome => 'Chào mừng trở lại';

  @override
  String get authForgotPin => 'Quên mã PIN?';

  @override
  String get authForgotPinMessage =>
      'Bạn sẽ đăng nhập lại bằng email và mật khẩu.';

  @override
  String get authForgotPinConfirm => 'Đăng nhập lại';

  @override
  String get pinOfferTitle => 'Đăng nhập nhanh hơn?';

  @override
  String get pinOfferBody =>
      'Dùng mã PIN, khuôn mặt hoặc vân tay để khỏi nhập mật khẩu lần sau.';

  @override
  String get authCancel => 'Huỷ';

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Đã nhập $count trên $total số';
  }

  @override
  String get meSecPinSetTitle => 'Đặt mã PIN';

  @override
  String get meSecPinNone => 'Chưa đặt PIN';

  @override
  String get authUseFaceId => 'Mở bằng Face ID';

  @override
  String get meSecPinSetDone => 'Đã đặt mã PIN';

  @override
  String get welcomeTitleLine1 => 'Tiền rõ ràng.';

  @override
  String get welcomeTitleLine2 => 'Sống nhẹ nhàng.';

  @override
  String get welcomeSub => 'Ghi chi tiêu chỉ vài giây mỗi ngày.';

  @override
  String get welcomeStart => 'Bắt đầu';

  @override
  String get welcomeSampleBalance => 'Tổng số dư';

  @override
  String get welcomeSampleFood => 'Phở Thìn';

  @override
  String get welcomeSampleSalary => 'Lương';

  @override
  String get signUpTitle => 'Tạo tài khoản Freeva';

  @override
  String get signUpSub =>
      'Bắt đầu hành trình quản lý tài chính thông minh cùng Freeva.';

  @override
  String get authContinueEmail => 'Tiếp tục với email';

  @override
  String get signUpTermsPrefix => 'Tiếp tục nghĩa là bạn đồng ý với ';

  @override
  String get signUpTermsLink => 'Điều khoản';

  @override
  String get signUpTermsSuffix => '.';

  @override
  String onbProgress(int current, int total) {
    return '$current/$total';
  }

  @override
  String get onbGoalsTitle => 'Bạn muốn Freeva giúp gì cho mình?';

  @override
  String get onbGoalsIntro => 'Chọn một hoặc nhiều mục.';

  @override
  String get onbGoalTrack => 'Chi tiêu và ngân sách';

  @override
  String get onbGoalSave => 'Tiết kiệm';

  @override
  String get onbGoalDebt => 'Trả nợ';

  @override
  String get onbGoalAssets => 'Tài sản và đầu tư';

  @override
  String get onbSetupLater => 'Thiết lập sau';

  @override
  String get onbBudgetTitle => 'Thiết lập loại tiền tệ và ngân sách tháng';

  @override
  String onbBudgetMillion(String amount) {
    return '$amount triệu';
  }

  @override
  String incomeBandUnder(String amount) {
    return 'Dưới $amount triệu';
  }

  @override
  String incomeBandBetween(String from, String to) {
    return '$from – $to triệu';
  }

  @override
  String incomeBandOver(String amount) {
    return 'Trên $amount triệu';
  }

  @override
  String incomeBandUnderAmount(String amount) {
    return 'Dưới $amount';
  }

  @override
  String incomeBandOverAmount(String amount) {
    return 'Trên $amount';
  }

  @override
  String incomeBandRange(String from, String to, String symbol) {
    return '$from – $to $symbol';
  }

  @override
  String get incomeBandNone => 'Không muốn chia sẻ';

  @override
  String get onbDoneTitle => 'Hành trình tài chính của bạn bắt đầu từ đây!';

  @override
  String get onbDoneSub =>
      'Freeva đã sẵn sàng đồng hành cùng bạn trên hành trình quản lý tiền bạc thông minh và đạt được những mục tiêu tài chính.';

  @override
  String get onbDoneStart => 'Khám phá Freeva';

  @override
  String get dailyLogAskTitle => 'Nhắc ghi chi mỗi tối';

  @override
  String get dailyLogAskTime => 'Giờ nhắc';

  @override
  String get dailyLogAskOn => 'Bật';

  @override
  String get meIncome => 'Thu nhập hàng tháng';

  @override
  String get meIncomeNone => 'Chưa đặt';

  @override
  String get meIncomeFailed => 'Chưa lưu được, thử lại sau.';

  @override
  String get checklistTitle => 'Bắt đầu nào';

  @override
  String get checklistWallet => 'Thêm các ví của bạn';

  @override
  String get checklistAddWallet => 'Thêm ví';

  @override
  String get checklistExpense => 'Ghi khoản chi đầu tiên';

  @override
  String get checklistRecordNow => 'Ghi ngay';

  @override
  String get checklistPin => 'Khoá app bằng PIN';

  @override
  String get checklistLater => 'Để sau';

  @override
  String get checklistDebt => 'Ghi khoản nợ đang có';

  @override
  String get checklistAssets => 'Thêm tài sản đang có';

  @override
  String get checklistBudget => 'Đặt ngân sách tháng';

  @override
  String get checklistGoal => 'Đặt mục tiêu tiết kiệm';

  @override
  String get checklistNone => 'Không có';

  @override
  String get checklistHide => 'Ẩn thẻ này';

  @override
  String nextStepProgress(int done, int total) {
    return 'Đã xong $done/$total';
  }

  @override
  String get nextStepWallet => 'Thêm ví để xem số dư';

  @override
  String get nextStepExpenseHint => 'Ly cà phê sáng nay chẳng hạn.';

  @override
  String get nextStepPinHint => 'Chỉ mình bạn mở được Freeva.';

  @override
  String get nextStepBudgetSet => 'Đặt ngân sách';

  @override
  String get nextStepGoalSet => 'Đặt mục tiêu';

  @override
  String get nextStepAssetsAdd => 'Thêm';

  @override
  String get nextStepPinSet => 'Đặt PIN';

  @override
  String get nextStepAll => 'Xem tất cả';

  @override
  String authLockGreeting(String name) {
    return 'Chào $name';
  }

  @override
  String get syncTitle => 'Đồng bộ';

  @override
  String syncBannerBoth(int attention, int waiting) {
    return '$attention thay đổi cần bạn xem · $waiting thay đổi khác đang chờ gửi';
  }

  @override
  String syncBannerAttention(int count) {
    return '$count thay đổi cần bạn xem';
  }

  @override
  String syncBannerWaiting(int count) {
    return '$count thay đổi đang chờ gửi';
  }

  @override
  String get syncOffline => 'Chưa có mạng';

  @override
  String get syncUnavailable => 'Chưa gửi được';

  @override
  String get syncUnavailableSub => 'Thử lại sau';

  @override
  String get syncWaitingCard => 'Có thay đổi chờ gửi';

  @override
  String syncLastTime(String when) {
    return 'Lần cuối $when';
  }

  @override
  String get syncLastNever => 'Chưa đồng bộ lần nào';

  @override
  String syncToday(String time) {
    return 'hôm nay $time';
  }

  @override
  String syncOnDay(String date, String time) {
    return '$date $time';
  }

  @override
  String get syncRetry => 'Thử lại';

  @override
  String get syncEditAction => 'Sửa';

  @override
  String syncSending(int count) {
    return 'Đang gửi $count thay đổi';
  }

  @override
  String get syncSendingSub => 'Có thể dùng app như bình thường';

  @override
  String get syncAllDone => 'Đã đồng bộ hết';

  @override
  String syncSectionAttention(int count) {
    return 'CẦN BẠN XEM · $count';
  }

  @override
  String syncSectionWaiting(int count) {
    return 'ĐANG CHỜ GỬI · $count';
  }

  @override
  String syncSectionHolding(int count) {
    return 'ĐANG GIỮ TRÊN MÁY · $count';
  }

  @override
  String get syncActionAdd => 'Thêm';

  @override
  String get syncActionEdit => 'Sửa';

  @override
  String get syncActionDelete => 'Xoá';

  @override
  String get syncActionRestore => 'Khôi phục';

  @override
  String syncItemLine(String action, String detail) {
    return '$action · $detail';
  }

  @override
  String get syncReasonChanged => 'Đã đổi trên máy khác';

  @override
  String get syncReasonWallet => 'Ví đã bị xoá';

  @override
  String get syncReasonMissing => 'Giao dịch đã bị xoá ở máy khác';

  @override
  String get syncReasonInvalid => 'Dữ liệu không còn hợp lệ';

  @override
  String get syncReasonCategoryKind => 'Danh mục không hợp với loại giao dịch';

  @override
  String get transactionCategoryKind =>
      'Danh mục này không dùng cho loại giao dịch đã chọn. Hãy chọn danh mục khác.';

  @override
  String get syncReasonOther => 'Chưa gửi được · Thử lại sau';

  @override
  String get syncFooter => 'Dữ liệu vẫn nằm trên máy này cho tới khi gửi xong.';

  @override
  String get syncUpdateTitle => 'Cần cập nhật Freeva';

  @override
  String get syncUpdateBody => 'Để tiếp tục đồng bộ. Thay đổi vẫn được giữ.';

  @override
  String get syncUpdateAction => 'Cập nhật';

  @override
  String get syncUpdateOpenError =>
      'Chưa mở được cửa hàng ứng dụng. Hãy tự mở rồi cập nhật Freeva.';

  @override
  String get syncDiscardTitle => 'Bỏ thay đổi này?';

  @override
  String syncDiscardMessage(String name, String amount) {
    return 'Khoản $name $amount sẽ không được lưu.';
  }

  @override
  String syncDiscardMessageShort(String name) {
    return 'Khoản $name sẽ không được lưu.';
  }

  @override
  String get syncDiscardKeep => 'Giữ lại';

  @override
  String get syncDiscardConfirm => 'Bỏ';

  @override
  String syncDiscardSemantics(String name) {
    return 'Bỏ thay đổi $name';
  }

  @override
  String get syncChipReview => 'Cần xem lại';

  @override
  String get syncChipWaiting => 'Chờ đồng bộ';

  @override
  String get syncViewAction => 'Xem';

  @override
  String get syncCompareTitle => 'Chọn bản giữ lại';

  @override
  String syncCompareIntroA(String name) {
    return '$name vừa được sửa ở máy khác. Khác nhau chỗ ';
  }

  @override
  String get syncCompareIntroB => 'tô vàng';

  @override
  String get syncCompareIntroC => '.';

  @override
  String get syncCompareMine => 'Bản trên máy này';

  @override
  String syncCompareMineWhen(String when) {
    return 'Bạn sửa lúc $when';
  }

  @override
  String get syncCompareSaved => 'Bản đã lưu';

  @override
  String syncCompareSavedWhen(String when) {
    return 'Sửa ở máy khác lúc $when';
  }

  @override
  String get syncCompareSavedNoTime => 'Đã lưu trên máy chủ';

  @override
  String get syncCompareDeleted => 'Đã xoá';

  @override
  String get syncFieldAmount => 'Số tiền';

  @override
  String get syncFieldCategory => 'Danh mục';

  @override
  String get syncFieldNotes => 'Ghi chú';

  @override
  String get syncFieldDate => 'Ngày';

  @override
  String get syncFieldMerchant => 'Cửa hàng';

  @override
  String get syncKeepSaved => 'Giữ bản đã lưu';

  @override
  String get syncKeepMine => 'Giữ bản trên máy này';

  @override
  String get syncDupTitle => 'Có thể bạn đã ghi rồi';

  @override
  String get syncDupSub => 'Hai khoản này giống nhau.';

  @override
  String get syncDupJust => 'VỪA GHI';

  @override
  String get syncDupExisting => 'ĐÃ CÓ';

  @override
  String get syncDupKeepBoth => 'Giữ cả hai';

  @override
  String get syncDupDeleteNew => 'Xoá bản vừa ghi';

  @override
  String syncBannerOthersWaiting(Object count) {
    return '$count thay đổi khác đang chờ gửi';
  }

  @override
  String syncLastToday(Object time) {
    return 'Lần cuối $time hôm nay';
  }

  @override
  String get syncSectionSending => 'ĐANG GỬI';

  @override
  String get reportBarGeneralSuffix => '(chung)';

  @override
  String reportEmptyTitleMonth(Object month) {
    return 'Chưa có số liệu tháng $month';
  }

  @override
  String get meLegal => 'Điều khoản và chính sách';

  @override
  String meNotifyOnCount(Object count) {
    return '$count đang bật';
  }

  @override
  String get meProfileVerifiedWord => 'đã xác thực';

  @override
  String get meProfileEmailUnverified => 'Email · chưa xác thực';

  @override
  String get meEmailSendLink => 'Xác thực email';

  @override
  String get meEmailChipUnverified => 'Chưa xác thực';

  @override
  String get meEmailSent => 'Đã gửi link. Kiểm tra email rồi quay lại đây.';

  @override
  String get meEmailSendError => 'Chưa gửi được. Kiểm tra mạng rồi thử lại.';

  @override
  String get meDeleteAccount => 'Xoá tài khoản';

  @override
  String get meExportData => 'Xuất dữ liệu';

  @override
  String get meExportError => 'Chưa xuất được. Thử lại nhé.';

  @override
  String get meDeleteTitle => 'Xóa tài khoản?';

  @override
  String get meDeleteBody =>
      'Mọi dữ liệu của bạn sẽ bị xóa ngay và không khôi phục được.';

  @override
  String get meDeleteConfirm => 'Xóa vĩnh viễn';

  @override
  String get meDeleteExportFirst => 'Xuất dữ liệu trước';

  @override
  String get meDeletePasswordAsk => 'Cần xác nhận mật khẩu để xoá tài khoản';

  @override
  String get authAccountDeleted => 'Đã xóa tài khoản.';

  @override
  String get meDeleteError => 'Chưa xóa được. Dữ liệu của bạn vẫn còn nguyên.';

  @override
  String get meConfirmPasswordTitle => 'Nhập mật khẩu để tiếp tục';

  @override
  String get meChangeAvatar => 'Đổi ảnh đại diện';

  @override
  String get meAvatarCamera => 'Chụp ảnh mới';

  @override
  String get meAvatarPick => 'Chọn ảnh từ thư viện';

  @override
  String get meAvatarRemove => 'Xóa ảnh đại diện';

  @override
  String get meAvatarSaved => 'Đã cập nhật ảnh đại diện';

  @override
  String get meAvatarRemoved => 'Đã xóa ảnh đại diện';

  @override
  String get meAvatarUnreadable => 'Không đọc được ảnh này. Hãy thử ảnh khác.';

  @override
  String get meAvatarError => 'Chưa cập nhật được ảnh đại diện. Thử lại sau.';

  @override
  String get meSecurityValueFaceId => 'PIN · Face ID';

  @override
  String get meSecFaceId => 'Mở bằng Face ID';

  @override
  String get notifySessionSubAlways => 'Luôn báo để bạn kiểm tra';

  @override
  String get faqRecordQ => 'Ghi một khoản chi thế nào?';

  @override
  String get faqRecordA =>
      'Chạm nút + ở giữa thanh dưới, nhập số tiền, chọn danh mục rồi lưu. Ví và ngày lấy sẵn lần gần nhất.';

  @override
  String get faqTransferQ => 'Chuyển tiền giữa hai ví?';

  @override
  String get faqTransferA =>
      'Chạm nút +, chọn Chuyển, chọn ví đi và ví nhận rồi nhập số tiền. Số dư hai ví cập nhật cùng lúc.';

  @override
  String get faqDeletedQ => 'Xoá nhầm giao dịch thì sao?';

  @override
  String get faqDeletedA =>
      'Chạm Hoàn tác ngay khi vừa xoá. Sau đó vẫn khôi phục được trong Giao dịch, mục Đã xoá.';

  @override
  String get faqMonthQ => 'Tháng tài chính là gì?';

  @override
  String get faqMonthA =>
      'Là khoảng tính thu chi mỗi tháng. Nếu lương về ngày 5, chọn Tháng tính từ ngày 5 trong Cá nhân để số liệu khớp với bạn.';

  @override
  String get faqLockAppQ => 'Khoá app bằng PIN, Face ID';

  @override
  String get faqLockAppA =>
      'Vào Cá nhân, Bảo mật để đặt mã PIN. Có PIN rồi thì bật được Face ID. Không đặt PIN thì app không khoá.';

  @override
  String get faqSafeQ => 'Dữ liệu của tôi có an toàn?';

  @override
  String get faqSafeA =>
      'Dữ liệu lưu trong tài khoản Freeva của bạn nên đổi máy không mất. Bạn có thể khoá app bằng PIN để người khác không xem được.';

  @override
  String get homeOfflineHeading => 'Đang ngoại tuyến';

  @override
  String homeOfflineDetail(Object time) {
    return 'Số liệu lúc $time. Vẫn ghi chi được.';
  }

  @override
  String get offlineNoticeTitle => 'Không có mạng';

  @override
  String get offlineNoticeBody =>
      'Bạn vẫn có thể ghi giao dịch. Freeva sẽ gửi lại khi có mạng.';

  @override
  String offlinePendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thay đổi đang chờ gửi',
    );
    return '$_temp0';
  }

  @override
  String get homeCreditUsedLabel => 'Đã dùng';

  @override
  String homeCreditLimit(Object limit) {
    return 'Hạn mức $limit';
  }

  @override
  String homeOtherCurrencyMeta(Object currency, Object count) {
    return '$currency · $count ví';
  }

  @override
  String get homeTotalBalanceLabel => 'Tổng số dư';

  @override
  String authResetVerified(Object email) {
    return 'Đã xác thực $email';
  }

  @override
  String get currencyNameVnd => 'Đồng Việt Nam';

  @override
  String get currencyNameUsd => 'Đô la Mỹ';

  @override
  String get currencyNameEur => 'Euro';

  @override
  String get currencyNameJpy => 'Yên Nhật';

  @override
  String get currencyNameKrw => 'Won Hàn Quốc';

  @override
  String get currencyNameCny => 'Nhân dân tệ';

  @override
  String get currencyNameSgd => 'Đô la Singapore';

  @override
  String get currencyNameThb => 'Baht Thái';

  @override
  String get currencyNameAud => 'Đô la Úc';

  @override
  String get currencyNameGbp => 'Bảng Anh';

  @override
  String get currencyNameChf => 'Franc Thụy Sĩ';

  @override
  String get currencyNameCad => 'Đô la Canada';

  @override
  String get currencyNameHkd => 'Đô la Hong Kong';

  @override
  String get currencyNameInr => 'Rupee Ấn Độ';

  @override
  String get currencyNameSek => 'Krona Thụy Điển';

  @override
  String get currencyNameMxn => 'Peso Mexico';

  @override
  String get currencyNameNzd => 'Đô la New Zealand';

  @override
  String get currencyNameNok => 'Krone Na Uy';

  @override
  String get currencyNameTwd => 'Đô la Đài Loan';

  @override
  String get currencyNameBrl => 'Real Brazil';

  @override
  String get currencyNameZar => 'Rand Nam Phi';

  @override
  String get currencyNamePln => 'Złoty Ba Lan';

  @override
  String currencyCodeName(Object code, Object name) {
    return '$code · $name';
  }

  @override
  String get tagsViewTransactions => 'Xem giao dịch';

  @override
  String homeDisplayCurrencyAction(String currency) {
    return 'Xem tổng theo $currency';
  }

  @override
  String get homeDisplayCurrencyTitle => 'Xem tổng theo';

  @override
  String homeUnconvertedMissing(String currency) {
    return '$currency: chưa có tỷ giá, chạm để nhập';
  }

  @override
  String homeUnconvertedFractional(String currency) {
    return '$currency: tỷ giá không đổi chẵn, chạm để sửa';
  }

  @override
  String homeRateInputLabel(String from, String to) {
    return '1 $from = ? $to';
  }

  @override
  String get homeRateSaveFailed =>
      'Chưa lưu được. Kiểm tra tỷ giá rồi thử lại.';

  @override
  String get convertedRowTitle => 'Quy đổi';

  @override
  String convertedAmount(String amount) {
    return '≈ $amount';
  }

  @override
  String convertedRateLine(String from, String rate, String to, String time) {
    return '1 $from = $rate $to · tỷ giá bạn nhập lúc $time';
  }

  @override
  String get goalsAdd => 'Thêm mục tiêu';

  @override
  String get goalsEmptyTitle => 'Chưa có mục tiêu';

  @override
  String get goalsEmptyBody =>
      'Đặt một mục tiêu, Freeva tính giúp mỗi tháng cần để dành bao nhiêu.';

  @override
  String get goalsCreate => 'Tạo mục tiêu';

  @override
  String get goalsSaved => 'Đã để dành';

  @override
  String get goalsCountLabel => 'Mục tiêu';

  @override
  String get goalsNeededMonth => 'Tháng này cần góp';

  @override
  String get goalsOverdue => 'Quá hạn';

  @override
  String get goalsReached => 'Đã đủ';

  @override
  String get goalsArchivedLink => 'Mục tiêu đã lưu trữ';

  @override
  String get goalsLoadError => 'Không tải được mục tiêu';

  @override
  String get goalsNew => 'Mục tiêu mới';

  @override
  String get goalsEdit => 'Sửa mục tiêu';

  @override
  String get goalsFor => 'Để dành cho';

  @override
  String get goalKindEmergency => 'Quỹ khẩn cấp';

  @override
  String get goalKindHome => 'Mua nhà';

  @override
  String get goalKindCar => 'Mua xe';

  @override
  String get goalKindTravel => 'Du lịch';

  @override
  String get goalKindEducation => 'Học tập';

  @override
  String get goalKindWedding => 'Đám cưới';

  @override
  String get goalKindRetirement => 'Nghỉ hưu';

  @override
  String get goalKindChildren => 'Con cái';

  @override
  String get goalKindBusiness => 'Kinh doanh';

  @override
  String get goalKindHealth => 'Sức khỏe';

  @override
  String get goalKindCustom => 'Khác';

  @override
  String get goalName => 'Tên mục tiêu';

  @override
  String get goalNameMissing => 'Đặt tên cho mục tiêu nhé.';

  @override
  String get goalTarget => 'Số cần có';

  @override
  String get goalTargetMissing => 'Nhập số cần có.';

  @override
  String get goalCurrent => 'Đã có';

  @override
  String get goalDate => 'Ngày đạt';

  @override
  String get goalDateNone => 'Chưa đặt';

  @override
  String get goalDateClear => 'Bỏ ngày';

  @override
  String get goalWallet => 'Giữ ở ví';

  @override
  String get goalWalletMissing => 'Chọn ví giữ tiền.';

  @override
  String goalWalletValue(String name, String amount) {
    return '$name · còn $amount';
  }

  @override
  String goalNeedLine(String amount) {
    return 'Cần góp $amount mỗi tháng.';
  }

  @override
  String goalNeedLineShare(String amount, String percent) {
    return 'Cần góp $amount mỗi tháng, khoảng $percent% thu nhập.';
  }

  @override
  String get goalHave => 'Đã có';

  @override
  String goalOf(String amount) {
    return '/ $amount';
  }

  @override
  String goalProgressLine(String percent, String amount) {
    return '$percent% · còn thiếu $amount';
  }

  @override
  String goalProgressDone(String percent) {
    return '$percent% · đã đủ';
  }

  @override
  String get goalNeedPerMonth => 'Cần mỗi tháng';

  @override
  String get goalLeft => 'Còn';

  @override
  String goalMonths(int count) {
    return '$count tháng';
  }

  @override
  String goalLineActive(int months, String amount) {
    return 'Còn $months tháng · cần $amount mỗi tháng';
  }

  @override
  String get goalLineNoDate => 'Chưa đặt ngày đạt';

  @override
  String goalLineOverdue(String date, String amount) {
    return 'Hạn $date đã qua · còn thiếu $amount';
  }

  @override
  String goalLineReached(String date) {
    return 'Đã đủ từ $date';
  }

  @override
  String get goalContribute => 'Góp thêm';

  @override
  String get goalWithdraw => 'Rút ra';

  @override
  String get goalHistory => 'Lịch sử';

  @override
  String get goalHistoryContribute => 'Góp thêm';

  @override
  String get goalHistoryContributeTransfer => 'Góp từ ví khác';

  @override
  String get goalHistoryWithdraw => 'Rút ra';

  @override
  String get goalHistoryWithdrawTransfer => 'Rút về ví khác';

  @override
  String get goalHistoryAdjust => 'Sửa số đã có';

  @override
  String goalHistoryStays(String date) {
    return '$date · tiền đã ở sẵn trong ví';
  }

  @override
  String get goalHistoryEmpty => 'Chưa có lần góp nào';

  @override
  String get goalMoveIn => 'Góp vào';

  @override
  String get goalMoveOut => 'Rút ra';

  @override
  String goalMoveTitleIn(String name) {
    return 'Góp vào $name';
  }

  @override
  String goalMoveTitleOut(String name) {
    return 'Rút khỏi $name';
  }

  @override
  String get goalMoveAmount => 'Số tiền';

  @override
  String get goalMoveFrom => 'Lấy từ';

  @override
  String get goalMoveTo => 'Rút về';

  @override
  String goalMoveStaysIn(String wallet) {
    return 'Đã nằm trong $wallet';
  }

  @override
  String goalMoveStaysOut(String wallet) {
    return 'Giữ nguyên trong $wallet';
  }

  @override
  String get goalMoveOnlyRecord => 'Chỉ ghi nhận, không chuyển tiền';

  @override
  String goalMoveWalletLeft(String amount) {
    return 'Còn $amount';
  }

  @override
  String get goalMoveHint => 'Ghi thành chuyển ví, không tính là chi tiêu.';

  @override
  String goalMoveConfirmIn(String amount) {
    return 'Góp $amount';
  }

  @override
  String goalMoveConfirmOut(String amount) {
    return 'Rút $amount';
  }

  @override
  String get goalMoveTooMuch => 'Vượt số đã có của mục tiêu.';

  @override
  String get goalArchive => 'Lưu trữ mục tiêu';

  @override
  String get goalArchiveBody =>
      'Mục tiêu được cất đi, số đã có vẫn nằm trong ví.';

  @override
  String get goalSaveFailed => 'Chưa lưu được. Thử lại nhé.';

  @override
  String get goalConflict =>
      'Mục tiêu vừa đổi ở nơi khác. Mở lại để xem số mới.';

  @override
  String get goalsHomeTitle => 'Mục tiêu';

  @override
  String get goalsSeeAll => 'Xem tất cả';

  @override
  String goalPercent(String percent) {
    return '$percent%';
  }

  @override
  String get goalSaveAction => 'Lưu';

  @override
  String recDueTotal(String amount) {
    return 'Cần trả $amount';
  }

  @override
  String recDueCount(int count, String date) {
    return '$count hóa đơn đến $date · xem trên lịch';
  }

  @override
  String get recGroupDue => 'CẦN TRẢ';

  @override
  String get recGroupAuto => 'GHI TỰ ĐỘNG';

  @override
  String get recTagOverdue => 'Quá hạn';

  @override
  String get recTagToday => 'Hôm nay';

  @override
  String recTagDays(int days) {
    return 'Còn $days ngày';
  }

  @override
  String get recTagPaused => 'Tạm dừng';

  @override
  String recDueOn(String date) {
    return 'Hạn $date';
  }

  @override
  String get recOneOff => 'một lần';

  @override
  String recAbout(String amount) {
    return 'khoảng $amount';
  }

  @override
  String get recPaid => 'Ghi đã trả';

  @override
  String recPaidA11y(String name) {
    return 'Ghi đã trả $name';
  }

  @override
  String recDayOfMonth(String day) {
    return 'Ngày $day hằng tháng';
  }

  @override
  String get recEveryDay => 'Hằng ngày';

  @override
  String get recEveryWeek => 'Hằng tuần';

  @override
  String get recEveryMonth => 'Hằng tháng';

  @override
  String get recEveryYear => 'Hằng năm';

  @override
  String recEveryNDays(String count) {
    return 'Mỗi $count ngày';
  }

  @override
  String recEveryNWeeks(String count) {
    return 'Mỗi $count tuần';
  }

  @override
  String recEveryNMonths(String count) {
    return 'Mỗi $count tháng';
  }

  @override
  String recEveryNYears(String count) {
    return 'Mỗi $count năm';
  }

  @override
  String get recOnce => 'Một lần';

  @override
  String get recModeAuto => 'Ghi tự động';

  @override
  String get recModeAutoSub => 'Hợp với lương, tiền nhà';

  @override
  String get recModeRemind => 'Hỏi trước khi ghi';

  @override
  String get recModeRemindSub => 'Hợp với tiền điện, nước';

  @override
  String get recName => 'Tên';

  @override
  String get recVaries => 'Số tiền mỗi kỳ có thể khác';

  @override
  String get recVariesSub => 'Nhập số thật khi xác nhận';

  @override
  String get recRepeat => 'Lặp lại';

  @override
  String get recFirstDue => 'Hạn đầu tiên';

  @override
  String get recNextRun => 'Lần tới';

  @override
  String get recRemindBefore => 'Nhắc trước';

  @override
  String get recRemindSameDay => 'Đúng ngày';

  @override
  String recRemindDays(int count) {
    return '$count ngày';
  }

  @override
  String get recPayFrom => 'Trả từ ví';

  @override
  String get recPause => 'Tạm dừng';

  @override
  String get recPauseSub => 'Không ghi, không nhắc cho đến khi bật lại';

  @override
  String get recCountsBudget => 'Tính vào ngân sách';

  @override
  String get recCountsBudgetRepeat => 'Khoản lặp lại thường tính vào ngân sách';

  @override
  String get recCountsBudgetOnce => 'Khoản một lần thường không tính';

  @override
  String get recRemove => 'Xoá định kỳ';

  @override
  String recPaidTitle(String name) {
    return 'Đã trả $name?';
  }

  @override
  String get recRealAmount => 'Số tiền thật';

  @override
  String get recPaidOn => 'Ngày trả';

  @override
  String get recConfirm => 'Xác nhận đã trả';

  @override
  String get recLinkExisting => 'Đã ghi khoản chi này rồi? Chọn khoản đó';

  @override
  String get recPickExpense => 'Chọn khoản chi';

  @override
  String get recNoExpense => 'Chưa có khoản chi để gắn';

  @override
  String get recConfirmed => 'Đã ghi nhận khoản đã trả';

  @override
  String get recNeedWallet => 'Chọn ví để trả';

  @override
  String get recRemoveBody => 'Những khoản đã ghi trước đó vẫn còn.';

  @override
  String recRemindDaysShort(int count) {
    return '$count ngày';
  }

  @override
  String get recNeedCategory => 'Chọn danh mục';

  @override
  String get transactionAdjustment => 'Điều chỉnh';

  @override
  String get txKindAdjustment => 'điều chỉnh';

  @override
  String get txAdjustTitle => 'Điều chỉnh số dư';

  @override
  String get walletReconcileLink => 'Khớp số dư';

  @override
  String walletReconcileTitle(String name) {
    return 'Khớp số dư $name';
  }

  @override
  String get walletReconcileCurrent => 'Số dư trên app';

  @override
  String get walletReconcileCurrentDebt => 'Dư nợ trên app';

  @override
  String get walletReconcileField => 'Số dư thật trong app ngân hàng';

  @override
  String get walletReconcileFieldDebt => 'Dư nợ thật trong app ngân hàng';

  @override
  String get walletReconcileDiff => 'Chênh lệch';

  @override
  String get walletReconcileHint =>
      'Phần chênh ghi thành khoản điều chỉnh, không tính vào thu chi.';

  @override
  String get walletReconcileConfirm => 'Khớp số dư';

  @override
  String get walletReconcileDone => 'Đã khớp số dư';

  @override
  String get txAdjustEditTitle => 'Sửa điều chỉnh';

  @override
  String get txAdjustAmount => 'Số tiền điều chỉnh';

  @override
  String get txAdjustHint => 'Số dương làm ví tăng, số âm làm ví giảm.';

  @override
  String get walletReconcileFailed => 'Chưa khớp được số dư. Thử lại nhé.';

  @override
  String get meDebts => 'Vay và nợ';

  @override
  String get transactionDebt => 'Vay mượn';

  @override
  String get txKindDebt => 'vay mượn';

  @override
  String get txDebtTitle => 'Vay và nợ';

  @override
  String get txDebtReadOnly =>
      'Khoản này thuộc Vay và nợ, sửa ở đó không được.';

  @override
  String get debtsTabPeople => 'Người quen';

  @override
  String get debtsTabLoans => 'Khoản vay';

  @override
  String get debtsAdd => 'Ghi khoản mượn';

  @override
  String get debtsEmptyTitle => 'Chưa có khoản mượn nào';

  @override
  String get debtsEmptyBody =>
      'Cho bạn bè mượn hay mượn người thân, ghi lại để khỏi quên.';

  @override
  String get debtsLoadError => 'Chưa tải được khoản mượn';

  @override
  String get debtsOwedToYou => 'Người khác nợ bạn';

  @override
  String get debtsYouOwe => 'Bạn đang nợ';

  @override
  String get debtsGroupOwedToYou => 'Ai nợ bạn';

  @override
  String get debtsGroupYouOwe => 'Bạn nợ ai';

  @override
  String get debtsGroupSettled => 'Đã xong';

  @override
  String debtsSettledLink(int count) {
    return 'Đã xong ($count)';
  }

  @override
  String debtLentOn(String date) {
    return 'Cho mượn $date';
  }

  @override
  String debtBorrowedOn(String date) {
    return 'Mượn $date';
  }

  @override
  String debtDueOn(String date) {
    return 'hạn $date';
  }

  @override
  String get debtNoDue => 'không hạn';

  @override
  String get debtNoDueValue => 'Không hạn';

  @override
  String get debtLend => 'Cho mượn';

  @override
  String get debtBorrow => 'Đi mượn';

  @override
  String get debtHistoryBorrowed => 'Mượn';

  @override
  String get debtAmount => 'Số tiền';

  @override
  String get debtBorrower => 'Người mượn';

  @override
  String get debtLender => 'Người cho mượn';

  @override
  String get debtFromWallet => 'Lấy từ ví';

  @override
  String get debtFromWalletShort => 'Từ ví';

  @override
  String get debtToWallet => 'Vào ví';

  @override
  String debtWalletLeft(String wallet, String amount) {
    return '$wallet · còn $amount';
  }

  @override
  String get debtDate => 'Ngày';

  @override
  String get debtDueDate => 'Hạn trả';

  @override
  String get debtPickDate => 'Chọn ngày';

  @override
  String get debtDueBeforeDate => 'Hạn trả phải sau ngày mượn.';

  @override
  String get debtNote => 'Ghi chú';

  @override
  String get debtNoteHint => 'Thêm ghi chú';

  @override
  String get debtNotCounted => 'Không tính vào thu chi.';

  @override
  String get debtSave => 'Lưu';

  @override
  String get debtEditTitle => 'Sửa khoản mượn';

  @override
  String debtTheyOwe(String name) {
    return '$name còn nợ bạn';
  }

  @override
  String debtYouOweName(String name) {
    return 'Bạn còn nợ $name';
  }

  @override
  String debtOfPrincipal(String amount) {
    return '/ $amount';
  }

  @override
  String debtReceived(String amount) {
    return 'Đã thu $amount';
  }

  @override
  String debtPaid(String amount) {
    return 'Đã trả $amount';
  }

  @override
  String get debtLentDate => 'Ngày cho mượn';

  @override
  String get debtBorrowedDate => 'Ngày mượn';

  @override
  String get debtHistory => 'Lịch sử';

  @override
  String debtTheyPaid(String name) {
    return '$name trả';
  }

  @override
  String get debtYouPaid => 'Bạn trả';

  @override
  String debtInto(String date, String wallet) {
    return '$date · vào $wallet';
  }

  @override
  String debtOutOf(String date, String wallet) {
    return '$date · từ $wallet';
  }

  @override
  String get debtExistingHint => 'Không trừ ví, không tính vào thu chi.';

  @override
  String get debtRecordOnly => 'Chỉ ghi nhận';

  @override
  String get debtRecordOnlyLentHint => 'Không cộng vào ví';

  @override
  String get debtRecordOnlyBorrowedHint => 'Không trừ ví';

  @override
  String debtRecordOnlyLentNote(String name) {
    return '$name đã trả từ trước, không cộng vào ví.';
  }

  @override
  String debtRecordOnlyBorrowedNote(String name) {
    return 'Bạn đã trả $name từ trước, không trừ ví.';
  }

  @override
  String debtHistoryExisting(String date) {
    return '$date · đã có từ trước';
  }

  @override
  String debtHistoryRecordOnly(String date) {
    return '$date · chỉ ghi nhận';
  }

  @override
  String get debtCurrency => 'Tiền tệ';

  @override
  String get debtRecordReceived => 'Ghi tiền nhận lại';

  @override
  String get debtRecordPaid => 'Ghi tiền đã trả';

  @override
  String debtPayTheyTitle(String name) {
    return '$name trả bạn';
  }

  @override
  String debtPayYouTitle(String name) {
    return 'Bạn trả $name';
  }

  @override
  String get debtHalf => 'Một nửa';

  @override
  String debtAll(String amount) {
    return 'Tất cả $amount';
  }

  @override
  String get debtSettleHintLent => 'Thu đủ thì khoản này chuyển sang Đã xong.';

  @override
  String get debtSettleHintBorrowed =>
      'Trả đủ thì khoản này chuyển sang Đã xong.';

  @override
  String get debtTooMuch => 'Số này nhiều hơn số còn nợ.';

  @override
  String get loansAdd => 'Thêm khoản vay';

  @override
  String get loansLoadError => 'Chưa tải được khoản vay';

  @override
  String get loansEmptyTitle => 'Chưa có khoản vay';

  @override
  String get loansEmptyBody =>
      'Vay mua nhà, mua xe hay vay tiêu dùng, ghi lại để theo dõi lịch trả.';

  @override
  String get loansOwed => 'Còn nợ';

  @override
  String get loansPaidPrincipal => 'Đã trả gốc';

  @override
  String get loansDueThisMonth => 'Tháng này cần trả';

  @override
  String get loanPaidOff => 'Đã trả xong';

  @override
  String loanRateYear(String rate) {
    return '$rate%/năm';
  }

  @override
  String loanNextOn(String date) {
    return 'kỳ tới $date';
  }

  @override
  String get loanEdit => 'Sửa khoản vay';

  @override
  String get loanEditShort => 'Sửa';

  @override
  String loanPaidPercent(String percent) {
    return 'Đã trả $percent% gốc';
  }

  @override
  String loanDoneBy(String month) {
    return 'xong vào $month';
  }

  @override
  String get loanNextPeriod => 'Kỳ tới';

  @override
  String loanNextOnTitle(String date) {
    return 'Kỳ tới · $date';
  }

  @override
  String loanSplit(String principal, String interest) {
    return 'Gốc $principal · lãi $interest';
  }

  @override
  String loanInterestOnly(String amount) {
    return 'Lãi kỳ này $amount';
  }

  @override
  String get loanRecordPayment => 'Ghi lần trả';

  @override
  String get loanHow => 'Cách tính';

  @override
  String loanHowText(String rate, String frequency) {
    return 'Lãi $rate%/năm trên số còn nợ, trả $frequency. Lãi tính trước, phần còn lại trừ vào gốc.';
  }

  @override
  String get loanSchedule => 'Lịch trả';

  @override
  String get loanFullSchedule => 'Xem cả lịch';

  @override
  String get loanNextTag => 'Kỳ tới';

  @override
  String loanPeriod(int index) {
    return 'Kỳ $index';
  }

  @override
  String get loanKindMortgage => 'Vay mua nhà';

  @override
  String get loanKindPersonal => 'Vay tiêu dùng';

  @override
  String get loanKindOther => 'Khác';

  @override
  String get loanFreqWeekly => 'Hằng tuần';

  @override
  String get loanFreqMonthly => 'Hằng tháng';

  @override
  String get loanFreqQuarterly => 'Hằng quý';

  @override
  String get loanFreqYearly => 'Hằng năm';

  @override
  String get loanName => 'Tên';

  @override
  String get loanAmountGroup => 'Số tiền';

  @override
  String get loanPrincipal => 'Số vay ban đầu';

  @override
  String get loanRate => 'Lãi suất';

  @override
  String get loanRateUnit => '%/năm';

  @override
  String get loanInstallment => 'Trả mỗi kỳ';

  @override
  String get loanFrequency => 'Kỳ trả';

  @override
  String get loanNextDue => 'Kỳ tới';

  @override
  String get loanStart => 'Bắt đầu';

  @override
  String get loanEnd => 'Kết thúc';

  @override
  String get loanPayFrom => 'Trả từ ví';

  @override
  String get loanInstallmentHint =>
      'Để trống \"Trả mỗi kỳ\", Freeva tự tính theo ngày kết thúc.';

  @override
  String get loanSave => 'Lưu khoản vay';

  @override
  String get loanOwedTooMuch => 'Số còn nợ không lớn hơn số vay ban đầu.';

  @override
  String loanPayTitle(String date) {
    return 'Trả kỳ $date';
  }

  @override
  String get loanPrincipalPart => 'Tiền gốc';

  @override
  String get loanInterestPart => 'Tiền lãi';

  @override
  String loanWalletLeft(String amount) {
    return 'còn $amount';
  }

  @override
  String get loanPrincipalHint => 'Chỉ tiền gốc làm giảm số còn nợ.';

  @override
  String loanBelowInterest(String amount) {
    return 'Số trả chưa hơn tiền lãi mỗi kỳ ($amount), nên nợ sẽ không giảm.';
  }

  @override
  String get loanNoSchedule =>
      'Số trả mỗi kỳ quá thấp nên chưa lập được lịch trả.';

  @override
  String get loanTooMuch => 'Tiền gốc nhiều hơn số còn nợ.';

  @override
  String get notifyInboxBillDueTitle => 'Hóa đơn sắp đến hạn';

  @override
  String get notifyInboxBillOverdueTitle => 'Hóa đơn quá hạn';

  @override
  String get notifyInboxDebtDueTitle => 'Sắp đến hạn trả nợ';

  @override
  String get notifyInboxDebtDueLentTitle => 'Sắp đến hạn thu nợ';

  @override
  String get notifyInboxDebtOverdueTitle => 'Khoản đi mượn quá hạn';

  @override
  String get notifyInboxDebtOverdueLentTitle => 'Khoản cho mượn quá hạn';

  @override
  String notifyInboxDebtDueBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Đến hạn trong $days ngày.',
      zero: 'Đến hạn hôm nay.',
    );
    return '$_temp0';
  }

  @override
  String notifyInboxDebtOverdueBody(int days) {
    return 'Đã quá hạn $days ngày.';
  }

  @override
  String get transactionRefund => 'Hoàn tiền';

  @override
  String get txKindRefund => 'hoàn tiền';

  @override
  String get txRefundTitle => 'Hoàn tiền';

  @override
  String txRefundedNote(String amount) {
    return 'đã hoàn $amount';
  }

  @override
  String get txDetailRefunded => 'Đã hoàn';

  @override
  String get txDetailRefundOf => 'Hoàn cho';

  @override
  String get refundAction => 'Ghi hoàn tiền';

  @override
  String get refundActionSub => 'Đổi trả, hoàn một phần';

  @override
  String refundTitle(String name) {
    return 'Hoàn tiền $name';
  }

  @override
  String refundSpent(String amount, String date) {
    return 'Đã chi $amount · $date';
  }

  @override
  String get refundAmount => 'Số tiền hoàn';

  @override
  String refundAll(String amount) {
    return 'Hoàn toàn bộ $amount';
  }

  @override
  String get refundToWallet => 'Vào ví';

  @override
  String get refundDate => 'Ngày';

  @override
  String refundHint(String category, int month) {
    return 'Trừ vào chi $category tháng $month, không tính là thu.';
  }

  @override
  String get refundTooMuch => 'Số hoàn lớn hơn số còn lại của khoản chi.';

  @override
  String get refundSave => 'Ghi hoàn tiền';

  @override
  String get refundSaved => 'Đã ghi hoàn tiền';

  @override
  String get refundDeleteTitle => 'Xoá khoản chi này?';

  @override
  String refundDeleteBody(String amount) {
    return 'Khoản này đã được hoàn $amount.';
  }

  @override
  String get refundDeleteCascade => 'Xoá cả hoàn tiền';

  @override
  String refundDeleteCascadeSub(String amount) {
    return 'Ví bớt đi $amount';
  }

  @override
  String get refundDeleteKeep => 'Giữ hoàn tiền';

  @override
  String get refundDeleteKeepSub => 'Chuyển thành một khoản thu';

  @override
  String get installmentAction => 'Chuyển thành trả góp';

  @override
  String get installmentActionSub => 'Chia nhiều kỳ trên thẻ';

  @override
  String get installmentTitle => 'Trả góp';

  @override
  String get installmentCount => 'Số kỳ';

  @override
  String get installmentOther => 'Khác';

  @override
  String get installmentOtherTitle => 'Số kỳ';

  @override
  String installmentOtherLabel(int min, int max) {
    return 'Từ $min đến $max';
  }

  @override
  String get installmentEach => 'Mỗi kỳ';

  @override
  String get installmentEditEach => 'Số trả mỗi kỳ';

  @override
  String get installmentFirst => 'Kỳ đầu';

  @override
  String installmentMore(int count, String date) {
    return '… thêm $count kỳ, xong $date';
  }

  @override
  String installmentHint(int month) {
    return 'Khoản mua vẫn tính một lần vào tháng $month. Mỗi kỳ cộng vào số phải trả của thẻ.';
  }

  @override
  String get installmentCreate => 'Tạo lịch trả góp';

  @override
  String get installmentCreated => 'Đã tạo lịch trả góp';

  @override
  String installmentEachInvalid(int count) {
    return 'Số này chưa chia vừa $count kỳ đúng bằng giá mua.';
  }

  @override
  String get installmentFirstTooEarly => 'Kỳ đầu không được trước ngày mua.';

  @override
  String get installmentPreviewError =>
      'Chưa xem được lịch. Kiểm tra kết nối nhé.';

  @override
  String get installmentConflict => 'Khoản này không chuyển trả góp được nữa.';

  @override
  String get installmentLeft => 'Còn phải trả';

  @override
  String installmentPaidOf(int past, int count, String wallet) {
    return 'Đã trả $past/$count kỳ · $wallet';
  }

  @override
  String get installmentEachAdds => 'Mỗi kỳ cộng vào số phải trả của thẻ.';

  @override
  String get installmentClose => 'Kết thúc trả góp';

  @override
  String get installmentCloseSub => 'Dùng khi đã trả hết sớm';

  @override
  String get installmentCloseTitle => 'Kết thúc trả góp?';

  @override
  String get installmentCloseBody =>
      'Các kỳ còn lại không cộng vào số phải trả của thẻ nữa. Khoản mua giữ nguyên.';

  @override
  String get installmentCloseConfirm => 'Kết thúc';

  @override
  String get installmentClosed => 'Đã kết thúc trả góp';

  @override
  String get installmentClosedTag => 'Đã kết thúc';

  @override
  String get installmentLoadError => 'Chưa tải được lịch trả góp';

  @override
  String installmentRowSub(int index, int count, String date, String amount) {
    return 'Kỳ $index/$count · $date · $amount';
  }

  @override
  String creditDueThisPeriod(String date) {
    return 'Phải trả kỳ này · $date';
  }

  @override
  String creditDaysLeftTag(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count ngày',
      zero: 'Hôm nay',
    );
    return '$_temp0';
  }

  @override
  String creditIncludes(String installment, String minimum) {
    return 'Gồm $installment trả góp · tối thiểu $minimum';
  }

  @override
  String creditMinimumOnly(String minimum) {
    return 'Tối thiểu $minimum';
  }

  @override
  String get creditNextPeriod => 'Chưa chốt, trả ở kỳ sau';

  @override
  String creditIncludesNoMin(String installment) {
    return 'Gồm $installment trả góp';
  }

  @override
  String get installmentView => 'Xem lịch trả góp';

  @override
  String get installmentViewSub => 'Các kỳ và số còn phải trả';

  @override
  String get dataExportTitle => 'Xuất dữ liệu';

  @override
  String get dataExportTable => 'Bảng giao dịch';

  @override
  String get dataExportTableHint => 'CSV, mở bằng Excel';

  @override
  String get dataExportFull => 'Bản sao đầy đủ';

  @override
  String get dataExportFullHint => 'JSON, để cất giữ';

  @override
  String get dataExportFullNote =>
      'Gồm toàn bộ dữ liệu tài khoản, không lọc. Dùng để lưu giữ, không phải để đọc.';

  @override
  String get dataExportPeriodThisMonth => 'Tháng này';

  @override
  String get dataExportPeriod3Months => '3 tháng';

  @override
  String get dataExportPeriodThisYear => 'Năm nay';

  @override
  String get dataExportPeriodAll => 'Tất cả';

  @override
  String get dataExportPeriodCustom => 'Tuỳ chọn';

  @override
  String get dataExportWallets => 'Ví';

  @override
  String get dataExportAllWallets => 'Tất cả ví';

  @override
  String dataExportSummaryRange(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giao dịch',
      zero: 'Không có giao dịch',
    );
    return '$from – $to · $_temp0';
  }

  @override
  String dataExportSummaryAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giao dịch',
      zero: 'Không có giao dịch',
    );
    return 'Tất cả · $_temp0';
  }

  @override
  String dataExportTooMany(String count) {
    return 'Quá $count giao dịch. Chọn khoảng ngắn hơn hoặc ít ví hơn.';
  }

  @override
  String get dataExportButton => 'Xuất file';

  @override
  String get meImportData => 'Nhập dữ liệu';

  @override
  String get importTitle => 'Nhập giao dịch';

  @override
  String get importSourceHeading => 'Nguồn dữ liệu';

  @override
  String get importSourceMoneyLover => 'Money Lover';

  @override
  String get importSourceMoneyLoverHint =>
      'Xuất file CSV trong app Money Lover';

  @override
  String get importSourceMisa => 'Sổ thu chi MISA';

  @override
  String get importSourceMisaHint => 'Xuất file CSV trong app MISA';

  @override
  String get importSourceOther => 'Nguồn dữ liệu khác';

  @override
  String get importSourceOtherHint => 'Bạn chọn cột ngày, số tiền';

  @override
  String importSourceNote(String count) {
    return 'Tối đa $count dòng mỗi lần. Giao dịch đã có sẽ được bỏ qua.';
  }

  @override
  String get importPickFile => 'Chọn file CSV';

  @override
  String get importProblemUnreadable =>
      'Không đọc được file này. Hãy chọn file CSV.';

  @override
  String get importProblemEmpty => 'File này chưa có dòng nào.';

  @override
  String importProblemTooMany(String count) {
    return 'File có hơn $count dòng. Hãy chia nhỏ rồi nhập từng phần.';
  }

  @override
  String get importProblemTooLarge =>
      'File quá lớn. Hãy chia nhỏ rồi nhập từng phần.';

  @override
  String get importError => 'Chưa nhập được';

  @override
  String get importColumnsTitle => 'Chọn cột';

  @override
  String importFileRows(int count) {
    return '$count dòng';
  }

  @override
  String get importColumnsHeader => 'CỘT TRONG FILE';

  @override
  String get importFieldDate => 'Ngày';

  @override
  String get importFieldAmount => 'Số tiền';

  @override
  String get importFieldType => 'Thu hay chi';

  @override
  String get importFieldCategory => 'Danh mục';

  @override
  String get importFieldWallet => 'Ví';

  @override
  String get importFieldNotes => 'Ghi chú';

  @override
  String get importColumnNone => 'Không dùng';

  @override
  String get importDateFormat => 'Kiểu ngày';

  @override
  String get importNumberFormat => 'Kiểu số';

  @override
  String get importFirstRow => 'Dòng đầu đọc được';

  @override
  String get importNext => 'Tiếp';

  @override
  String get importMapTitle => 'Ghép ví và danh mục';

  @override
  String importMapRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count mục chưa ghép.',
      one: 'Còn $count mục chưa ghép.',
    );
    return '$_temp0';
  }

  @override
  String get importMapWallets => 'VÍ TRONG FILE';

  @override
  String get importMapCategories => 'DANH MỤC TRONG FILE';

  @override
  String get importMapAllRows => 'Mọi dòng trong file';

  @override
  String get importMapChoose => 'Chọn';

  @override
  String get importMapPreview => 'Xem trước';

  @override
  String get importPickWallet => 'Chọn ví';

  @override
  String get importPickCategory => 'Chọn danh mục';

  @override
  String get importPreviewTitle => 'Xem trước';

  @override
  String get importReady => 'Sẵn sàng';

  @override
  String get importDuplicate => 'Trùng';

  @override
  String get importInvalid => 'Lỗi';

  @override
  String get importFilterAll => 'Tất cả';

  @override
  String get importNoRows => 'Không có dòng nào';

  @override
  String get importDuplicatesToggle => 'Vẫn nhập khoản trùng';

  @override
  String get importDuplicatesHint => 'Thường bạn không cần bật';

  @override
  String importCommit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nhập $count giao dịch',
      one: 'Nhập $count giao dịch',
    );
    return '$_temp0';
  }

  @override
  String get importTagDuplicate => 'Trùng';

  @override
  String get importTagDate => 'Thiếu ngày';

  @override
  String get importTagAmount => 'Sai số tiền';

  @override
  String get importTagType => 'Loại chưa hỗ trợ';

  @override
  String get importTagWallet => 'Chưa chọn ví';

  @override
  String get importTagCategory => 'Chưa chọn danh mục';

  @override
  String get importTagCategoryKind => 'Sai loại danh mục';

  @override
  String get importTagCurrency => 'Lệch tiền tệ';

  @override
  String get importTagTransfer => 'Thiếu dòng đối ứng';

  @override
  String get importTagSameWallet => 'Cùng một ví';

  @override
  String get importTagOther => 'Không đọc được';

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã nhập $count giao dịch',
      one: 'Đã nhập $count giao dịch',
    );
    return '$_temp0';
  }

  @override
  String importDoneSkipBoth(int duplicates, int invalid) {
    return 'Bỏ qua $duplicates khoản trùng và $invalid dòng lỗi.';
  }

  @override
  String importDoneSkipDuplicates(int count) {
    return 'Bỏ qua $count khoản trùng.';
  }

  @override
  String importDoneSkipInvalid(int count) {
    return 'Bỏ qua $count dòng lỗi.';
  }

  @override
  String get importDoneView => 'Xem giao dịch';

  @override
  String get importUndo => 'Hoàn tác lần nhập';

  @override
  String get importDoneKept => 'Khoản bạn đã sửa sau khi nhập sẽ được giữ lại.';

  @override
  String importUndone(int count) {
    return 'Đã hoàn tác $count giao dịch';
  }

  @override
  String get importUndoError => 'Chưa hoàn tác được';

  @override
  String get moneyKeyThousand => 'Thêm ba số 0';

  @override
  String get meGroupFinance => 'Quản lý tài chính';

  @override
  String get meGroupDataHelp => 'Dữ liệu và hỗ trợ';

  @override
  String get meBudgetShort => 'Ngân sách';

  @override
  String get meCalendarShort => 'Lịch';

  @override
  String get meMoneyTitle => 'Thiết lập tài chính';

  @override
  String get mePurpose => 'Mục đích sử dụng';

  @override
  String get mePurposeHint => 'Tổng quan sẽ xếp theo điều bạn chọn.';

  @override
  String mePurposeCount(int count) {
    return '$count mục';
  }

  @override
  String get meMoneyHint =>
      'Lương về giữa tháng? Đặt theo ngày lương để ngân sách và báo cáo tính đúng kỳ.';

  @override
  String get meNetWorth => 'Tài sản ròng';

  @override
  String get netWorthTitle => 'Tài sản ròng';

  @override
  String netWorthToday(String date) {
    return 'Hôm nay · $date';
  }

  @override
  String netWorthDate(String date) {
    return '$date';
  }

  @override
  String netWorthChange(String amount, String window) {
    String _temp0 = intl.Intl.selectLogic(window, {
      'week': 'trong 7 ngày',
      'month': 'trong 30 ngày',
      'quarter': 'trong 3 tháng',
      'half': 'trong 6 tháng',
      'year': 'trong 1 năm',
      'other': 'từ trước tới nay',
    });
    return '$amount $_temp0';
  }

  @override
  String netWorthRange(String window) {
    String _temp0 = intl.Intl.selectLogic(window, {
      'week': '7 ngày',
      'month': '30 ngày',
      'quarter': '3 tháng',
      'half': '6 tháng',
      'year': '1 năm',
      'other': 'Tất cả',
    });
    return '$_temp0';
  }

  @override
  String get netWorthRangeSemantics => 'Khoảng thời gian';

  @override
  String get netWorthAssets => 'Tài sản';

  @override
  String get netWorthDebts => 'Nợ';

  @override
  String get netWorthInAssets => 'Trong tài sản';

  @override
  String get netWorthWallets => 'Ví';

  @override
  String get netWorthInvestments => 'Đầu tư';

  @override
  String netWorthChartSemantics(String range, String from, String to) {
    return 'Tài sản ròng $range, từ $from đến $to';
  }

  @override
  String get transactionInvestment => 'Đầu tư';

  @override
  String get txKindInvestment => 'đầu tư';

  @override
  String get txInvestmentTitle => 'Đầu tư';

  @override
  String get txInvestmentReadOnly =>
      'Khoản này thuộc Đầu tư, sửa ở đó không được.';

  @override
  String get meInvestments => 'Đầu tư';

  @override
  String get investmentOversell => 'Số đã bán không được vượt số còn giữ.';

  @override
  String get investmentUnsupported => 'Khoản đầu tư này không cho thao tác đó.';

  @override
  String get investmentsTitle => 'Đầu tư';

  @override
  String get investmentsEmptyTitle => 'Chưa có khoản đầu tư';

  @override
  String get investmentsEmptyBody =>
      'Ghi vàng, cổ phiếu, tiền gửi… để thấy tài sản của bạn ở một chỗ.';

  @override
  String get investmentsTotal => 'Tổng giá trị đầu tư';

  @override
  String get investmentsCost => 'Vốn';

  @override
  String get investmentsGain => 'Lãi/lỗ dự kiến';

  @override
  String get investmentsValue => 'Giá trị';

  @override
  String get investmentsAllocation => 'Tỷ trọng theo danh mục';

  @override
  String get investmentsKinds => 'Danh mục';

  @override
  String get investmentsUnpriced => 'Chưa có giá';

  @override
  String investmentKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'gold': 'Vàng',
      'stock': 'Cổ phiếu',
      'fund': 'Chứng chỉ quỹ',
      'savings_deposit': 'Tiền gửi',
      'real_estate': 'Bất động sản',
      'crypto': 'Crypto',
      'other': 'Khác',
    });
    return '$_temp0';
  }

  @override
  String investmentsSemantics(
    String kind,
    String value,
    String cost,
    String gain,
  ) {
    return '$kind, giá trị $value, vốn $cost, lãi lỗ dự kiến $gain';
  }

  @override
  String get investmentAdd => 'Thêm khoản đầu tư';

  @override
  String get investmentNewTitle => 'Khoản đầu tư mới';

  @override
  String get investmentName => 'Tên tài sản';

  @override
  String get depositPlaceLabel => 'Nơi gửi (không bắt buộc)';

  @override
  String depositAutoName(int months, String rate) {
    return 'Tiền gửi $months tháng · $rate/năm';
  }

  @override
  String depositKindCount(int count) {
    return '$count khoản gửi';
  }

  @override
  String depositKindNext(String date) {
    return 'Gần nhất đáo hạn $date';
  }

  @override
  String investmentNameOf(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'gold': 'Loại vàng',
      'stock': 'Mã cổ phiếu',
      'fund': 'Tên quỹ',
      'savings_deposit': 'Tên khoản gửi',
      'real_estate': 'Tên bất động sản',
      'crypto': 'Tên coin',
      'other': 'Tên tài sản',
    });
    return '$_temp0';
  }

  @override
  String get investmentGoldByChi => 'Tính theo chỉ';

  @override
  String get investmentGoldByLuong => 'Tính theo lượng';

  @override
  String get investmentQuantity => 'Số lượng';

  @override
  String investmentUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'chi': 'chỉ',
      'luong': 'lượng',
      'share': 'cổ phiếu',
      'unit': 'CCQ',
      'coin': 'coin',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String investmentUnitPrice(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'chi': 'Giá mua một chỉ',
      'luong': 'Giá mua một lượng',
      'share': 'Giá mua một cổ phiếu',
      'unit': 'Giá mua một CCQ',
      'coin': 'Giá mua một coin',
      'other': 'Giá mua',
    });
    return '$_temp0';
  }

  @override
  String get investmentBuyDate => 'Ngày mua';

  @override
  String get investmentTotalMoney => 'Tổng tiền';

  @override
  String get investmentFromWallet => 'Lấy từ ví';

  @override
  String investmentWalletLeft(String amount) {
    return 'Còn $amount';
  }

  @override
  String walletCreditDebt(String amount) {
    return 'Dư nợ $amount';
  }

  @override
  String walletCreditAvailable(String amount) {
    return 'Khả dụng $amount';
  }

  @override
  String get investmentExisting => 'Đã có từ trước';

  @override
  String get investmentExistingHint => 'Không trừ ví';

  @override
  String get investmentNote => 'Ghi chú (không bắt buộc)';

  @override
  String get investmentSave => 'Lưu khoản đầu tư';

  @override
  String get investmentPurchasePrice => 'Giá mua';

  @override
  String investmentAveragePrice(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'chi': 'một chỉ',
      'luong': 'một lượng',
      'share': 'một cổ phiếu',
      'unit': 'một CCQ',
      'coin': 'một coin',
      'other': 'một đơn vị',
    });
    return 'Giá bình quân $_temp0';
  }

  @override
  String get investmentDepositAmount => 'Số tiền gửi';

  @override
  String get investmentRate => 'Lãi suất/năm';

  @override
  String get investmentDepositDate => 'Ngày gửi';

  @override
  String get investmentMaturity => 'Ngày đáo hạn';

  @override
  String get depositTerm => 'Kỳ hạn';

  @override
  String depositTermMonths(int months) {
    return '$months tháng';
  }

  @override
  String get investmentPickDate => 'Chọn ngày';

  @override
  String investmentHolding(String kind) {
    return '$kind đang giữ';
  }

  @override
  String get investmentTradesHeader => 'Các lần mua';

  @override
  String investmentTradesCount(int count) {
    return '$count lần';
  }

  @override
  String investmentTradesMore(int count) {
    return 'Xem thêm $count lần mua';
  }

  @override
  String get investmentTradesLess => 'Thu gọn';

  @override
  String get investmentExistingTag => 'Có sẵn';

  @override
  String get investmentBuyMore => 'Mua thêm';

  @override
  String get investmentSell => 'Bán';

  @override
  String get investmentUpdatePrice => 'Cập nhật giá';

  @override
  String investmentPerUnit(String price, String unit) {
    return '$price/$unit';
  }

  @override
  String investmentTradePrice(String price, String unit) {
    return 'Giá $price/$unit';
  }

  @override
  String investmentTradeCost(String price, String unit) {
    return 'Giá vốn $price/$unit';
  }

  @override
  String get investmentExistingBox => 'có sẵn';

  @override
  String get investmentSold => 'Đã bán';

  @override
  String investmentSoldLine(String quantity, String gain) {
    return '$quantity · chốt lãi $gain';
  }

  @override
  String investmentSoldGain(String gain) {
    return 'Chốt lãi $gain';
  }

  @override
  String investmentSellTitle(String name) {
    return 'Bán $name';
  }

  @override
  String investmentHeld(String quantity) {
    return 'Đang giữ $quantity';
  }

  @override
  String get investmentReceive => 'Tiền nhận';

  @override
  String get investmentSellQty => 'Số lượng bán';

  @override
  String investmentSellPrice(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'chi': 'Giá bán một chỉ',
      'luong': 'Giá bán một lượng',
      'share': 'Giá bán một cổ phiếu',
      'unit': 'Giá bán một CCQ',
      'coin': 'Giá bán một coin',
      'other': 'Giá bán',
    });
    return '$_temp0';
  }

  @override
  String investmentSellAll(String quantity) {
    return 'Bán hết $quantity';
  }

  @override
  String get investmentSellDate => 'Ngày bán';

  @override
  String get investmentToWallet => 'Tiền về ví';

  @override
  String investmentRealized(String gain) {
    return 'Lãi chốt $gain';
  }

  @override
  String investmentSellButton(String quantity, String amount) {
    return 'Bán $quantity · $amount';
  }

  @override
  String investmentPriceTitle(String name) {
    return 'Giá $name';
  }

  @override
  String investmentPriceOne(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'chi': 'Giá một chỉ',
      'luong': 'Giá một lượng',
      'share': 'Giá một cổ phiếu',
      'unit': 'Giá một CCQ',
      'coin': 'Giá một coin',
      'other': 'Giá',
    });
    return '$_temp0';
  }

  @override
  String investmentPricePrev(String price, String date) {
    return 'Giá trước $price · $date';
  }

  @override
  String get investmentQuoteDate => 'Ngày báo giá';

  @override
  String get investmentSavePrice => 'Lưu giá';

  @override
  String get depositValueToday => 'Số tiền gửi';

  @override
  String get depositPrincipal => 'Gốc';

  @override
  String get depositInterest => 'Lãi dự kiến';

  @override
  String depositDaysLeft(int count) {
    return 'Còn $count ngày';
  }

  @override
  String depositMaturesOn(String date) {
    return 'Đáo hạn $date';
  }

  @override
  String get depositMaturedTag => 'Đã đáo hạn';

  @override
  String get depositRateLabel => 'Lãi suất';

  @override
  String depositRatePerYear(String rate) {
    return '$rate/năm';
  }

  @override
  String depositMaturityLeft(String date, int days) {
    return '$date · còn $days ngày';
  }

  @override
  String depositMatured(String date) {
    return '$date · đã đáo hạn';
  }

  @override
  String get depositWithdraw => 'Rút tiền gửi';

  @override
  String get depositEdit => 'Sửa khoản';

  @override
  String get depositDelete => 'Xoá khoản';

  @override
  String get depositReceive => 'Tiền nhận về';

  @override
  String get depositWithdrawDate => 'Ngày rút';

  @override
  String get depositToWallet => 'Về ví';

  @override
  String depositWithdrawButton(String amount) {
    return 'Rút $amount';
  }

  @override
  String get depositDeleteTitle => 'Xoá khoản này?';

  @override
  String get depositDeleteBody =>
      'Khoản tiền gửi sẽ bị xoá và tiền gốc trả lại ví đã lấy.';

  @override
  String get depositEditTitle => 'Sửa khoản gửi';

  @override
  String get depositEditSave => 'Lưu';

  @override
  String get depositMaturityRow => 'Đáo hạn';

  @override
  String get depositNoteRow => 'Ghi chú';

  @override
  String get depositNoteNone => 'Không có';

  @override
  String get depositPayout => 'Nhận khi đáo hạn';

  @override
  String get depositMaturedPaidTitle => 'Khoản gửi đã đáo hạn';

  @override
  String depositMaturedPaidBody(String name, String amount, String wallet) {
    return '$name: $amount đã được cộng vào ví $wallet.';
  }

  @override
  String get depositMaturedChoiceTitle => 'Khoản gửi đã đáo hạn';

  @override
  String depositMaturedChoiceBody(String name, String amount) {
    return '$name đã đáo hạn, bạn nhận về $amount (gồm gốc và lãi). Chuyển vào ví hoặc gửi tiếp?';
  }

  @override
  String get depositMaturedToWallet => 'Chuyển vào ví';

  @override
  String get depositMaturedRenew => 'Tái gửi';

  @override
  String get depositMaturedLater => 'Để sau';

  @override
  String tradeTitle(String date) {
    return 'Lần mua $date';
  }

  @override
  String tradeCardTitle(String name) {
    return '$name · giá trị hiện tại';
  }

  @override
  String tradeQuantityTimes(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get tradeCurrentPrice => 'Giá hiện tại';

  @override
  String get tradeNoteRow => 'Ghi chú';

  @override
  String get tradeEdit => 'Sửa';

  @override
  String get tradeDelete => 'Xoá';

  @override
  String get tradeEditTitle => 'Sửa lần mua';

  @override
  String get tradeDeleteLink => 'Xoá lần mua này';

  @override
  String tradeDeleteTitle(String date) {
    return 'Xoá lần mua $date?';
  }

  @override
  String tradeDeleteLine(String quantity, String name) {
    return '$quantity $name';
  }

  @override
  String tradeRefund(String wallet) {
    return 'Trả lại $wallet';
  }

  @override
  String get tradeDeleteConfirm => 'Xoá lần mua';

  @override
  String get tradeKeep => 'Giữ lại';

  @override
  String get tradeSave => 'Lưu';

  @override
  String get tradePriceRow => 'Giá mua';

  @override
  String get serverConfigErrorTitle => 'Chưa tải được cài đặt';

  @override
  String get serverConfigErrorMessage => 'Kiểm tra mạng rồi thử lại.';

  @override
  String get commonAnd => 'và';

  @override
  String get autoSuggestTitle => 'Gợi ý tự động';

  @override
  String get autoSuggestOn => 'Bật';

  @override
  String get autoSuggestOff => 'Tắt';

  @override
  String get autoSuggestSubtitle => 'Danh mục, phân tích, dự báo';

  @override
  String get autoSuggestPrivacy =>
      'Chỉ tính trên sổ của bạn, không gửi ra ngoài.';

  @override
  String autoSuggestMerchants(int count) {
    return 'Cửa hàng đã nhớ · $count';
  }

  @override
  String autoSuggestForget(String merchant) {
    return 'Quên $merchant';
  }

  @override
  String get autoSuggestClear => 'Xoá dữ liệu đã học';

  @override
  String get autoSuggestClearTitle => 'Xoá dữ liệu đã học?';

  @override
  String autoSuggestClearBody(int count) {
    return '$count cửa hàng đã nhớ sẽ bị xoá. Giao dịch vẫn giữ nguyên.';
  }

  @override
  String get autoSuggestDelete => 'Xoá';

  @override
  String get autoSuggestError => 'Chưa lưu được. Thử lại nhé.';

  @override
  String autoSuggestSeeAll(int count) {
    return 'Xem cả $count';
  }

  @override
  String txSuggestTitle(String category) {
    return 'Xếp vào $category?';
  }

  @override
  String txSuggestHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Như $count lần trước ở đây',
    );
    return '$_temp0';
  }

  @override
  String get txSuggestUse => 'Dùng';

  @override
  String importFilterSuggested(int count) {
    return 'Gợi ý $count';
  }

  @override
  String get importSuggestHint => 'Danh mục đoán theo cửa hàng. Chạm để đổi.';

  @override
  String get importPickSheetLabel => 'Đổi danh mục';

  @override
  String get importPickSuggested => 'Gợi ý';

  @override
  String get importPickOther => 'Hoặc chọn danh mục khác';

  @override
  String importApplySame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Áp dụng cho $count khoản ở đây',
    );
    return '$_temp0';
  }

  @override
  String importApplySameHint(String merchant) {
    return 'Các khoản $merchant trong tệp';
  }

  @override
  String get importPickDone => 'Xong';

  @override
  String get insightsSettings => 'Cài đặt gợi ý';

  @override
  String get insightsEyebrow => 'Đáng chú ý';

  @override
  String insightsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Xem cả $count',
      one: 'Xem phân tích',
    );
    return '$_temp0';
  }

  @override
  String get insightsEmpty => 'Chưa có điều gì đáng chú ý';

  @override
  String get insightsEmptyBody => 'Ghi thêm vài ngày để so với tháng trước.';

  @override
  String insightBudgetCategory(String category, int percent) {
    return '$category đã dùng $percent% ngân sách';
  }

  @override
  String insightBudgetMonth(int percent) {
    return 'Chi tháng này đã dùng $percent% ngân sách';
  }

  @override
  String insightDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'còn $count ngày',
    );
    return '$_temp0';
  }

  @override
  String insightOutlier(String amount, String place, int times) {
    return 'Khoản $amount ở $place cao gấp $times lần mức thường';
  }

  @override
  String insightCategoryUp(String category, int percent) {
    return '$category tăng $percent% so với cùng kỳ tháng trước';
  }

  @override
  String insightCategoryDown(String category, int percent) {
    return '$category giảm $percent% so với cùng kỳ tháng trước';
  }

  @override
  String insightCategoryMore(String category) {
    return '$category tháng này nhiều hơn tháng trước';
  }

  @override
  String insightCategoryLess(String category) {
    return '$category tháng này ít hơn tháng trước';
  }

  @override
  String insightTrendUp(int days, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Chi $days ngày đầu tháng nhiều hơn tháng trước $percent%',
    );
    return '$_temp0';
  }

  @override
  String insightTrendDown(int days, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Chi $days ngày đầu tháng ít hơn tháng trước $percent%',
    );
    return '$_temp0';
  }

  @override
  String get insightTrendMore => 'Chi tháng này nhiều hơn tháng trước';

  @override
  String get insightTrendLess => 'Chi tháng này ít hơn tháng trước';

  @override
  String get insightThisMonth => 'Tháng này';

  @override
  String get insightLastMonth => 'Tháng trước';

  @override
  String get insightThisOne => 'Khoản này';

  @override
  String get insightUsual => 'Thường';

  @override
  String spendForecastSpent(String amount) {
    return 'Đã chi $amount';
  }

  @override
  String spendForecastBudget(String amount) {
    return 'Ngân sách $amount';
  }

  @override
  String get spendForecastToday => 'Hôm nay';

  @override
  String get spendForecastLastMonth => 'Tháng trước';

  @override
  String spendForecastChart(int days, String spent, String forecast) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Đã chi $spent sau $days ngày, dự báo $forecast cuối tháng',
    );
    return '$_temp0';
  }

  @override
  String spendForecastChartBudget(
    int days,
    String spent,
    String forecast,
    String budget,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Đã chi $spent sau $days ngày, dự báo $forecast cuối tháng, ngân sách $budget',
    );
    return '$_temp0';
  }

  @override
  String get spendForecastExcludedChange => 'Đổi';

  @override
  String spendDueLine(String name, String date) {
    return '$name · $date';
  }

  @override
  String spendPerDayFormula(String amount, int days) {
    return '$amount × $days ngày';
  }

  @override
  String get goalForecastPace => 'Với mức góp gần đây';

  @override
  String goalForecastExpected(String month) {
    return 'Dự kiến đạt $month';
  }

  @override
  String goalForecastLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trễ $count tháng',
    );
    return '$_temp0';
  }

  @override
  String goalForecastEarly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sớm $count tháng',
    );
    return '$_temp0';
  }

  @override
  String get goalForecastOnTime => 'Kịp hạn';

  @override
  String get goalForecastToday => 'Hôm nay';

  @override
  String get goalForecastDue => 'Hạn';

  @override
  String get goalForecastWhen => 'Dự kiến';

  @override
  String goalForecastAverage(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Góp trung bình $amount mỗi tháng trong $months tháng qua.',
    );
    return '$_temp0';
  }

  @override
  String goalForecastCatchUp(String amount) {
    return 'Góp $amount mỗi tháng để kịp hạn.';
  }

  @override
  String get goalForecastNotYet => 'Chưa đủ dữ liệu để dự kiến';

  @override
  String get goalForecastNotYetBody => 'Góp lần đầu để xem ngày đạt.';

  @override
  String get goalForecastPastMonthsBody =>
      'Ngày đạt tính theo số góp các tháng trước, chưa tính tháng này.';

  @override
  String get goalDue => 'Hạn';

  @override
  String get homeNetWorth => 'Tài sản ròng';

  @override
  String homeNetWorthChange(String change) {
    return '$change tháng này';
  }

  @override
  String get homeAssets => 'Có';

  @override
  String get homeDebts => 'Nợ';

  @override
  String homeAssetsInvestShare(int percent) {
    return 'Đầu tư chiếm $percent%';
  }

  @override
  String homeAssetsWallets(int count) {
    return 'Trong $count ví';
  }

  @override
  String homeDebtsShare(int percent) {
    return 'Bằng $percent% tài sản';
  }

  @override
  String get homeDebtsShareOver => 'Hơn 10 lần tài sản';

  @override
  String get homeDebtsNone => 'Chưa có khoản nợ';

  @override
  String get homeAssetsBreakdownHint => 'Xem chi tiết';

  @override
  String get homeAssetsPartsTitle => 'Có gồm';

  @override
  String get homeDebtsPartsTitle => 'Nợ gồm';

  @override
  String get homePartLent => 'Tiền cho mượn';

  @override
  String get homePartCards => 'Thẻ tín dụng';

  @override
  String get homePartLoans => 'Khoản vay';

  @override
  String get homePartBorrowed => 'Tiền đang mượn';

  @override
  String get homePartsTotal => 'Tổng';

  @override
  String homeMonthSpent(String month) {
    return 'Đã chi tháng $month';
  }

  @override
  String homeMonthLeftLine(String amount) {
    return 'Còn lại $amount';
  }

  @override
  String homeMonthOverLine(String amount) {
    return 'Vượt $amount';
  }

  @override
  String homeMonthPerDay(String amount) {
    return 'Khoảng $amount/ngày';
  }

  @override
  String get paceShort => 'Thiếu tiền';

  @override
  String get paceOver => 'Đã vượt';

  @override
  String get paceLikelyOver => 'Dễ vượt';

  @override
  String get paceFast => 'Hơi nhanh';

  @override
  String get paceOnTrack => 'Đúng nhịp';

  @override
  String paceForecastShare(String percent) {
    return 'Dự báo cả tháng $percent%';
  }

  @override
  String paceForecastOver(String percent) {
    return 'Dự báo vượt $percent%';
  }

  @override
  String paceForecastOverTop(String percent, String category) {
    return 'Dự báo vượt $percent%, chủ yếu $category';
  }

  @override
  String get homeMonthUsed => 'đã dùng';

  @override
  String get homeMonthSetBudget => 'Đặt ngân sách';

  @override
  String get homeMonthSeeCategories => 'Xem theo danh mục';

  @override
  String get spendingScreen => 'Chi tiêu tháng';

  @override
  String spendingTitle(String month) {
    return 'Chi tiêu tháng $month';
  }

  @override
  String get spendingSpent => 'Đã chi';

  @override
  String get spendingOverBy => 'Vượt';

  @override
  String get spendingPerDay => 'Nên chi/ngày';

  @override
  String get spendingDaysLeft => 'Ngày còn lại';

  @override
  String spendingOfTotal(String percent) {
    return '$percent% tổng chi';
  }

  @override
  String get spendingBudgetLeft => 'Ngân sách còn';

  @override
  String spendingOfBudgetAmount(String percent, String amount) {
    return '$percent% ngân sách $amount';
  }

  @override
  String get spendingFromWallet => 'theo tiền trong ví';

  @override
  String get spendingForecastMonth => 'Dự báo cả tháng';

  @override
  String spendingExcluded(String name, String amount) {
    return 'Không tính $name $amount';
  }

  @override
  String spendingOfLimit(String percent, String amount) {
    return '$percent% hạn mức $amount';
  }

  @override
  String spendingAllCategories(int count) {
    return 'Xem cả $count danh mục';
  }

  @override
  String get spendingEditBudget => 'Sửa ngân sách';

  @override
  String spendingShortMonth(String month) {
    return 'Dự báo tháng $month';
  }

  @override
  String spendingShortAmount(String amount) {
    return 'Sẽ thiếu khoảng $amount';
  }

  @override
  String spendingShortBefore(String date, String due) {
    return 'Với mức chi hiện nay, ví sẽ hết tiền từ ngày $date, trước ngày đến hạn $due.';
  }

  @override
  String spendingShortOn(String due) {
    return 'Với mức chi hiện nay, ví sẽ không đủ tiền vào ngày đến hạn $due.';
  }

  @override
  String spendingShortFrom(String date) {
    return 'Với mức chi hiện nay, ví sẽ hết tiền từ ngày $date.';
  }

  @override
  String get spendingShortWallet => 'Trong ví';

  @override
  String get spendingShortIncome => 'Sắp nhận';

  @override
  String spendingShortDue(String date) {
    return 'Phải trả $date';
  }

  @override
  String get spendingShortDues => 'Phải trả';

  @override
  String spendingShortMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count khoản khác',
    );
    return '$_temp0';
  }

  @override
  String get spendingShortDaily => 'Chi hằng ngày';

  @override
  String spendingShortDailyLeft(String amount, int days) {
    return '$amount × $days ngày còn lại';
  }

  @override
  String get spendingShortTotal => 'Thiếu khoảng';

  @override
  String get spendingShortCalendar => 'Xem lịch trả';

  @override
  String get spendingShortAddIncome => 'Thêm thu';

  @override
  String spendForecastEnd(String amount) {
    return 'Dự báo $amount';
  }

  @override
  String get spendingByCategory => 'Theo danh mục';

  @override
  String get spendingNoBudgetTitle => 'Chưa có ngân sách tháng này';

  @override
  String get spendingNoBudgetBody => 'Đặt ngân sách để kiểm soát chi tiêu.';

  @override
  String get spendingMakeBudget => 'Lập ngân sách';

  @override
  String get spendingEmpty => 'Tháng này chưa có khoản chi nào';

  @override
  String get homeUpcomingTitle => 'Sắp phải trả';

  @override
  String homeUpcomingCount(int count, String date) {
    return '$count khoản đến $date';
  }

  @override
  String homeUpcomingDays(String name, int days) {
    return '$name còn $days ngày';
  }

  @override
  String homeUpcomingToday(String name) {
    return '$name hôm nay';
  }

  @override
  String homeUpcomingOverdue(String name) {
    return '$name quá hạn';
  }

  @override
  String get homeUpcomingRecurring => 'Định kỳ';

  @override
  String get homeCardUsed => 'đã dùng';

  @override
  String homeCardDue(String name, String date) {
    return '$name · hạn $date';
  }

  @override
  String get homeGoalsTile => 'Mục tiêu';

  @override
  String get homeInvestTile => 'Đầu tư';

  @override
  String homeInvestGain(String amount) {
    return 'Lãi $amount';
  }

  @override
  String homeInvestVsCost(String amount) {
    return '$amount';
  }

  @override
  String homeInvestLoss(String amount) {
    return 'Lỗ $amount';
  }

  @override
  String get authLinkInvalid =>
      'Link không hợp lệ. Hãy mở lại link trong email.';

  @override
  String get authLinkSignOutTitle => 'Đặt lại mật khẩu?';

  @override
  String get authLinkSignOutBody =>
      'Bạn sẽ được đăng xuất khỏi máy này để đặt mật khẩu mới. Dữ liệu vẫn nằm trong tài khoản của bạn.';

  @override
  String get authLinkSignOutUnsynced =>
      'Bạn sẽ được đăng xuất khỏi máy này để đặt mật khẩu mới. Thay đổi chưa đồng bộ trên máy này sẽ mất.';

  @override
  String get authLinkSignOutConfirm => 'Đặt lại';

  @override
  String get authLinkSignOutFailed =>
      'Chưa đăng xuất được. Hãy thử mở lại link trong email.';

  @override
  String get authRequestNewLink => 'Yêu cầu link mới';

  @override
  String get authLinkExpiredTitle => 'Link đã hết hạn';

  @override
  String get authLinkExpiredBody =>
      'Link đặt lại mật khẩu chỉ dùng được một lần trong 30 phút. Hãy yêu cầu link mới.';

  @override
  String get setupWalletsTitle => 'Ví của bạn';

  @override
  String get setupWalletsHeading => 'Thiết lập ví và tài khoản';

  @override
  String get setupWalletsPickType => 'Chọn loại ví';

  @override
  String get setupWalletsAddMore => 'Thêm ví khác';

  @override
  String get setupWalletsNeedOne => 'Thêm ít nhất một ví để tiếp tục.';

  @override
  String get setupWalletsDone => 'Xong';

  @override
  String setupWalletsTotal(int count) {
    return 'Tổng $count ví';
  }

  @override
  String get importOfferTitle =>
      'Nhập dữ liệu từ ứng dụng cũ hoặc nguồn ghi chép hiện có';

  @override
  String get importOfferBody =>
      'Giữ lại lịch sử chi tiêu, số dư ví vẫn như bạn vừa nhập.';

  @override
  String get importOfferOther => 'Bảng tính, ghi chép khác';

  @override
  String get importOfferOtherHint => 'Lưu thành file CSV';

  @override
  String get importOfferFileHeading => 'File cần có';

  @override
  String importOfferRuleCsv(String rows) {
    return 'File CSV, tối đa $rows dòng mỗi lần';
  }

  @override
  String get importOfferRuleColumns => 'Mỗi dòng có ngày và số tiền';

  @override
  String get importOfferRuleOptional => 'Thu chi, danh mục, ví: không bắt buộc';

  @override
  String get importOfferRuleDuplicates => 'Khoản đã có sẽ tự bỏ qua';

  @override
  String get importOfferStart => 'Nhập dữ liệu';

  @override
  String get importOfferSkip => 'Bỏ qua';

  @override
  String get consentTitle => 'Dữ liệu cá nhân của bạn';

  @override
  String get consentSubtitle => 'Những dữ liệu được sử dụng';

  @override
  String get consentFinancialTitle => 'Dữ liệu tài chính';

  @override
  String get consentNecessary => 'Cần thiết';

  @override
  String get consentFinancialBody =>
      'Để ghi thu chi, tính số dư, ngân sách và báo cáo cho bạn. Không bán, không quảng cáo.';

  @override
  String get consentOptionalHeader => 'Tùy chọn';

  @override
  String get consentSmartTitle => 'Gợi ý thông minh';

  @override
  String get consentSmartSubtitle => 'Nhớ cửa hàng, dự báo chi tiêu';

  @override
  String get consentImproveTitle => 'Cải thiện app';

  @override
  String get consentImproveSubtitle => 'Gửi báo lỗi ẩn danh';

  @override
  String get consentReadPolicy => 'Đọc chính sách bảo mật';

  @override
  String get consentLegalBasis =>
      'Theo Luật Bảo vệ dữ liệu cá nhân 2025 và Nghị định 356/2025/NĐ-CP';

  @override
  String get consentWithdrawHint =>
      'Bạn có thể rút lại ở Cá nhân → Quyền riêng tư';

  @override
  String get consentAgree => 'Đồng ý và tiếp tục';

  @override
  String get consentDecline => 'Không đồng ý';

  @override
  String get consentDeclineTitle => 'Chưa đồng ý?';

  @override
  String get consentDeclineBody =>
      'Freeva cần dữ liệu tài chính của bạn để dùng được.';

  @override
  String get consentReview => 'Xem lại';

  @override
  String get consentSignOut => 'Đăng xuất';

  @override
  String get consentDeleteAccount => 'Xóa tài khoản';

  @override
  String get consentSaveError => 'Chưa lưu được. Thử lại nhé.';

  @override
  String get consentLoadErrorTitle => 'Chưa tải được';

  @override
  String get consentLoadErrorBody => 'Kiểm tra kết nối rồi thử lại.';

  @override
  String get privacyGroupAllow => 'Cho phép';

  @override
  String privacyAgreedOn(String date) {
    return 'Đã đồng ý $date';
  }

  @override
  String privacySwitchedOnSince(String date) {
    return 'Đã bật từ $date';
  }

  @override
  String get privacySwitchedOff => 'Đang tắt';

  @override
  String get privacyGroupData => 'Dữ liệu của bạn';

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get privacyStop => 'Ngừng cho phép xử lý dữ liệu';

  @override
  String privacySwitchedOffToast(String name) {
    return 'Đã tắt $name';
  }

  @override
  String get privacyForgetLearned => 'Xóa dữ liệu đã học';

  @override
  String get withdrawTitle => 'Ngừng cho phép xử lý dữ liệu?';

  @override
  String get withdrawBody =>
      'Freeva sẽ không dùng dữ liệu của bạn nữa. Tài khoản và dữ liệu vẫn được giữ, bạn có thể cho phép lại vào lúc khác.';

  @override
  String get withdrawExportFirst => 'Xuất dữ liệu trước';

  @override
  String get withdrawConfirm => 'Ngừng cho phép';

  @override
  String get pausedTitle => 'Freeva đang tạm dừng';

  @override
  String get pausedBody =>
      'Bạn đã ngừng cho phép xử lý dữ liệu. Dữ liệu của bạn vẫn được giữ nguyên.';

  @override
  String get pausedAllowAgain => 'Cho phép lại';

  @override
  String get pausedExport => 'Xuất dữ liệu';

  @override
  String get quickActionExpense => 'Ghi khoản chi';

  @override
  String get quickActionIncome => 'Ghi khoản thu';

  @override
  String get loadingTagline => 'Hành trình tự do tài chính của bạn.';

  @override
  String get loadingData => 'Đang tải dữ liệu';

  @override
  String get passwordLockSubtitle => 'Nhập mật khẩu để tiếp tục';

  @override
  String get socialLockSubtitle => 'Đăng nhập lại để tiếp tục';

  @override
  String get lockOtherAccount => 'Tạo tài khoản mới';

  @override
  String get lockSignOutTitle => 'Đăng xuất để tạo tài khoản mới?';

  @override
  String get lockSignOutBody =>
      'Bạn vẫn có thể đăng nhập lại tài khoản này sau.';

  @override
  String get lockSignOutConfirm => 'Đăng xuất';

  @override
  String get authOtherAccount =>
      'Hãy đăng nhập đúng tài khoản đang dùng trên máy này.';

  @override
  String get categorySubTitle => 'Danh mục con';

  @override
  String get categorySubAdd => 'Thêm danh mục con';

  @override
  String get categorySubEdit => 'Sửa danh mục con';

  @override
  String get categorySubSave => 'Lưu';

  @override
  String get categoryEmojiLabel => 'Emoji của bạn';

  @override
  String get categoryEmojiHint => 'Hoặc nhập emoji của bạn';

  @override
  String get creditPaidPeriod => 'Đã trả kỳ này';

  @override
  String get creditNextDue => 'Kỳ sau đến hạn';

  @override
  String creditNextDueOn(String date) {
    return 'Kỳ sau đến hạn $date';
  }

  @override
  String get creditOverdue => 'Quá hạn';

  @override
  String get walletPaidPeriod => 'đã trả kỳ này';

  @override
  String walletOverdue(String date) {
    return 'quá hạn $date';
  }

  @override
  String homeCardPaid(String name) {
    return '$name · đã trả kỳ này';
  }

  @override
  String homeCardOverdue(String name, String date) {
    return '$name · quá hạn $date';
  }

  @override
  String get offlineUnlockReason =>
      'Không có mạng. Xác nhận bằng khoá máy để mở Freeva';

  @override
  String get passwordLockWrong => 'Mật khẩu không đúng.';

  @override
  String get categoryEmojiValue => 'Emoji';

  @override
  String get notifyInboxEarlier => 'Trước đó';

  @override
  String get notifyInboxSettings => 'Cài đặt thông báo';

  @override
  String get notifyInboxChoose => 'Chọn thông báo muốn nhận';

  @override
  String get notifyInboxUnread => 'Chưa đọc';

  @override
  String notifyInboxCardDueNamed(String name) {
    return '$name sắp đến hạn';
  }

  @override
  String notifyInboxCardPayBy(String amount, String date) {
    return 'Phải trả $amount trước $date.';
  }

  @override
  String notifyInboxCardDueOn(String date) {
    return 'Đến hạn $date.';
  }

  @override
  String notifyInboxCardOwed(String amount, String date) {
    return 'Dư nợ $amount, đến hạn $date.';
  }

  @override
  String notifyInboxCardPaid(String date) {
    return 'Đã trả kỳ đến hạn $date.';
  }

  @override
  String notifyInboxCardNearLimitNamed(String name) {
    return '$name sắp chạm hạn mức';
  }

  @override
  String notifyInboxCardHighDebtNamed(String name) {
    return '$name dư nợ cao';
  }

  @override
  String notifyInboxCardUsed(String percent) {
    return 'Đã dùng $percent% hạn mức.';
  }

  @override
  String notifyInboxBillDueNamed(String name, String date) {
    return '$name đến hạn $date';
  }

  @override
  String notifyInboxBillOverdueNamed(String name) {
    return '$name quá hạn';
  }

  @override
  String notifyInboxAbout(String amount) {
    return 'Khoảng $amount';
  }

  @override
  String notifyInboxBillDaysLeft(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'còn $days ngày',
      zero: 'đến hạn hôm nay',
    );
    return '$amount · $_temp0';
  }

  @override
  String notifyInboxBillDaysLate(String amount, int days) {
    return '$amount · quá hạn $days ngày';
  }

  @override
  String notifyInboxAmountDue(String amount, String date) {
    return '$amount · hạn $date';
  }

  @override
  String notifyInboxRecurringNamed(String name) {
    return '$name sắp chạy';
  }

  @override
  String notifyInboxRecurringAmount(String amount, String date) {
    return '$amount · chạy ngày $date';
  }

  @override
  String notifyInboxDebtLentDue(String name) {
    return '$name sắp đến hạn trả';
  }

  @override
  String notifyInboxDebtLentOverdue(String name) {
    return '$name quá hạn trả';
  }

  @override
  String notifyInboxDebtBorrowedDue(String name) {
    return 'Sắp đến hạn trả $name';
  }

  @override
  String notifyInboxDebtBorrowedOverdue(String name) {
    return 'Quá hạn trả $name';
  }

  @override
  String notifyInboxDebtLentBody(String amount, String date) {
    return 'Còn nợ bạn $amount · hạn $date';
  }

  @override
  String notifyInboxDebtBorrowedBody(String amount, String date) {
    return 'Bạn còn nợ $amount · hạn $date';
  }

  @override
  String notifyInboxBudgetSpent(String spent, String limit) {
    return 'Đã chi $spent trên $limit.';
  }
}
