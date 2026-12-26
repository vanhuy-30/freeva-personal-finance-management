import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Freeva'**
  String get appTitle;

  /// Product-approved splash copy; keep unchanged across locales.
  ///
  /// In en, this message translates to:
  /// **'Your financial freedom journey'**
  String get splashTagline;

  /// Official brand wordmark; keep unchanged across locales.
  ///
  /// In en, this message translates to:
  /// **'FREEVA'**
  String get brandWordmark;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegister;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check the fields and try again.'**
  String get authInvalidInput;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in, or use Forgot password.'**
  String get authEmailTaken;

  /// No description provided for @authInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid, already used, or expired.'**
  String get authInvalidToken;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in {seconds} seconds.'**
  String authRateLimited(int seconds);

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your connection and retry.'**
  String get authNetworkError;

  /// No description provided for @authOfflineRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to unlock'**
  String get authOfflineRequired;

  /// No description provided for @authPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change hasn\'t been sent. Sign in again to send it.} other{{count} changes haven\'t been sent. Sign in again to send them.}}'**
  String authPendingChanges(int count);

  /// No description provided for @authStorageError.
  ///
  /// In en, this message translates to:
  /// **'Secure storage is unavailable. Please retry.'**
  String get authStorageError;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete. Check service configuration or use your PIN if biometrics are unavailable.'**
  String get authUnavailable;

  /// No description provided for @authWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. After {count} failed attempts, sign in again.'**
  String authWrongPin(int count);

  /// No description provided for @authExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired, was revoked, or PIN attempts exceeded. Please sign in again.'**
  String get authExpired;

  /// No description provided for @authAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'This account is locked for now. Contact Freeva support to unlock it.'**
  String get authAccountLocked;

  /// No description provided for @authBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock Freeva'**
  String get authBiometricReason;

  /// No description provided for @authUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get authUseBiometric;

  /// No description provided for @authSessions.
  ///
  /// In en, this message translates to:
  /// **'Manage sessions'**
  String get authSessions;

  /// No description provided for @authCurrentSession.
  ///
  /// In en, this message translates to:
  /// **'Current session'**
  String get authCurrentSession;

  /// No description provided for @authOtherSession.
  ///
  /// In en, this message translates to:
  /// **'Other session'**
  String get authOtherSession;

  /// No description provided for @authSessionExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String authSessionExpiry(String date);

  /// No description provided for @authRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke session'**
  String get authRevoke;

  /// No description provided for @authRevokeAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out all sessions'**
  String get authRevokeAll;

  /// No description provided for @authLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get authLockNow;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authLogout;

  /// No description provided for @authContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get authVerifyTitle;

  /// No description provided for @authRecoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authRecoverTitle;

  /// No description provided for @authRecoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and Freeva sends a reset link.'**
  String get authRecoverSubtitle;

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get authNewPasswordTitle;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one.'**
  String get authPasswordChanged;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don’t match. Please try again.'**
  String get authPasswordMismatch;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get authBack;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial profile'**
  String get profileTitle;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get profileVietnamese;

  /// No description provided for @profileEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileEnglish;

  /// No description provided for @profileCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get profileCurrency;

  /// No description provided for @profileCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to new data by default; existing amounts are not converted.'**
  String get profileCurrencyHint;

  /// No description provided for @profileTimezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get profileTimezone;

  /// No description provided for @profileFiscalDay.
  ///
  /// In en, this message translates to:
  /// **'Financial month start day'**
  String get profileFiscalDay;

  /// No description provided for @profileFiscalHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a day from 1 to 28 so each financial month starts on the same day.'**
  String get profileFiscalHint;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileCancel.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get profileCancel;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get profileLoadError;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Changes could not be saved. Please try again.'**
  String get profileSaveError;

  /// No description provided for @profileConflict.
  ///
  /// In en, this message translates to:
  /// **'Your profile changed on another device. Reload before editing.'**
  String get profileConflict;

  /// No description provided for @profileReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get profileReload;

  /// No description provided for @profileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the language, currency, time zone and start day (1–28).'**
  String get profileInvalid;

  /// No description provided for @profileBack.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get profileBack;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'My wallets'**
  String get walletTitle;

  /// No description provided for @walletAdd.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get walletAdd;

  /// No description provided for @walletEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit wallet'**
  String get walletEdit;

  /// No description provided for @walletCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get walletCash;

  /// No description provided for @walletBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get walletBank;

  /// No description provided for @walletEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-wallet'**
  String get walletEwallet;

  /// No description provided for @walletCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get walletCredit;

  /// No description provided for @walletName.
  ///
  /// In en, this message translates to:
  /// **'Wallet name'**
  String get walletName;

  /// No description provided for @walletType.
  ///
  /// In en, this message translates to:
  /// **'Wallet type'**
  String get walletType;

  /// No description provided for @walletInitialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get walletInitialBalance;

  /// No description provided for @walletHide.
  ///
  /// In en, this message translates to:
  /// **'Hide wallet'**
  String get walletHide;

  /// No description provided for @walletHiddenEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hidden wallets.'**
  String get walletHiddenEmpty;

  /// No description provided for @walletInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the name and amounts.'**
  String get walletInvalid;

  /// No description provided for @walletConflict.
  ///
  /// In en, this message translates to:
  /// **'This wallet changed elsewhere. Open it again to edit.'**
  String get walletConflict;

  /// No description provided for @walletError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the wallet. Try again.'**
  String get walletError;

  /// No description provided for @transactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionTitle;

  /// No description provided for @transactionRecord.
  ///
  /// In en, this message translates to:
  /// **'Record transaction'**
  String get transactionRecord;

  /// No description provided for @transactionExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get transactionExpense;

  /// No description provided for @transactionIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactionIncome;

  /// No description provided for @transactionTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionTransfer;

  /// No description provided for @transactionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transactionAll;

  /// No description provided for @transactionAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transactionAmount;

  /// No description provided for @transactionWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get transactionWallet;

  /// No description provided for @transactionDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination wallet'**
  String get transactionDestination;

  /// No description provided for @transactionCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionCategory;

  /// No description provided for @transactionAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get transactionAllCategories;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @transactionNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get transactionNotes;

  /// No description provided for @transactionMerchant.
  ///
  /// In en, this message translates to:
  /// **'Payee / merchant'**
  String get transactionMerchant;

  /// No description provided for @transactionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get transactionTags;

  /// No description provided for @transactionTagCreate.
  ///
  /// In en, this message translates to:
  /// **'Create tag'**
  String get transactionTagCreate;

  /// No description provided for @transactionTagCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new tag'**
  String get transactionTagCreateTitle;

  /// No description provided for @transactionTagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get transactionTagName;

  /// No description provided for @transactionTagLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} tags'**
  String transactionTagLimit(int count);

  /// No description provided for @transactionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get transactionSave;

  /// No description provided for @transactionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactionEdit;

  /// No description provided for @transactionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get transactionCopy;

  /// No description provided for @transactionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get transactionDelete;

  /// No description provided for @transactionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get transactionRestore;

  /// No description provided for @transactionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get transactionDeleteTitle;

  /// No description provided for @transactionDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The transaction is soft-deleted and no longer counts toward the balance.'**
  String get transactionDeleteBody;

  /// No description provided for @transactionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get transactionCancel;

  /// No description provided for @transactionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get transactionEmpty;

  /// No description provided for @transactionDeletedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deleted transactions.'**
  String get transactionDeletedEmpty;

  /// No description provided for @transactionNoWallet.
  ///
  /// In en, this message translates to:
  /// **'Create your first wallet'**
  String get transactionNoWallet;

  /// No description provided for @transactionNoWalletBody.
  ///
  /// In en, this message translates to:
  /// **'Cash or a bank account both work, then you can record right away.'**
  String get transactionNoWalletBody;

  /// No description provided for @transactionCreateWallet.
  ///
  /// In en, this message translates to:
  /// **'Create wallet'**
  String get transactionCreateWallet;

  /// No description provided for @transactionShowDeleted.
  ///
  /// In en, this message translates to:
  /// **'Show deleted transactions'**
  String get transactionShowDeleted;

  /// No description provided for @transactionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get transactionSearch;

  /// No description provided for @transactionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the amount, wallet, category, date, or exchange rate. Expenses need a category. A cross-currency transfer accepts only an exact rate.'**
  String get transactionInvalid;

  /// No description provided for @transactionConflict.
  ///
  /// In en, this message translates to:
  /// **'This transaction changed elsewhere. Reload the list before editing again.'**
  String get transactionConflict;

  /// No description provided for @transactionError.
  ///
  /// In en, this message translates to:
  /// **'Could not load or save transactions. Please try again.'**
  String get transactionError;

  /// No description provided for @transactionReloadRequired.
  ///
  /// In en, this message translates to:
  /// **'The data is stale. Reload before recording again.'**
  String get transactionReloadRequired;

  /// No description provided for @transactionRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get transactionRate;

  /// No description provided for @transactionRateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a manual rate. The destination amount must match the smallest currency unit exactly.'**
  String get transactionRateHint;

  /// No description provided for @transactionLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get transactionLoadMore;

  /// No description provided for @categoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoryTitle;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEdit;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoryColor;

  /// No description provided for @categoryIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoryIcon;

  /// No description provided for @categoryHiddenEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hidden categories.'**
  String get categoryHiddenEmpty;

  /// No description provided for @categoryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the category name.'**
  String get categoryInvalid;

  /// No description provided for @categoryConflict.
  ///
  /// In en, this message translates to:
  /// **'This category changed elsewhere. Open it again to edit.'**
  String get categoryConflict;

  /// No description provided for @categoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the category. Try again.'**
  String get categoryError;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial report'**
  String get reportTitle;

  /// No description provided for @reportOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get reportOverview;

  /// No description provided for @reportThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get reportThisMonth;

  /// No description provided for @reportNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get reportNetWorth;

  /// No description provided for @reportAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get reportAssets;

  /// No description provided for @reportLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get reportLiabilities;

  /// No description provided for @reportWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get reportWeek;

  /// No description provided for @reportMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get reportMonth;

  /// No description provided for @reportRange.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get reportRange;

  /// No description provided for @reportPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get reportPrevious;

  /// No description provided for @reportNext.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get reportNext;

  /// No description provided for @reportApply.
  ///
  /// In en, this message translates to:
  /// **'Show this range'**
  String get reportApply;

  /// No description provided for @reportError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the report. Please try again.'**
  String get reportError;

  /// No description provided for @reportInvalid.
  ///
  /// In en, this message translates to:
  /// **'That date range isn\'t valid.'**
  String get reportInvalid;

  /// No description provided for @reportPeriod.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String reportPeriod(String from, String to);

  /// No description provided for @reportAmount.
  ///
  /// In en, this message translates to:
  /// **'{label}: {amount} {currency}'**
  String reportAmount(String label, String amount, String currency);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get settingsBack;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Language, currency, and time zone'**
  String get settingsProfile;

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'System access'**
  String get settingsPermissions;

  /// No description provided for @settingsBiometric.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get settingsBiometric;

  /// No description provided for @settingsBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to change biometric unlock'**
  String get settingsBiometricReason;

  /// No description provided for @settingsBiometricOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsBiometricOn;

  /// No description provided for @settingsBiometricOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsBiometricOff;

  /// No description provided for @settingsBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no biometrics available.'**
  String get settingsBiometricUnavailable;

  /// No description provided for @settingsBiometricPin.
  ///
  /// In en, this message translates to:
  /// **'Set up a PIN on the lock screen before enabling biometrics.'**
  String get settingsBiometricPin;

  /// No description provided for @settingsBiometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometrics were not confirmed. The setting was not changed.'**
  String get settingsBiometricFailed;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get settingsFaq;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service (draft)'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy (draft)'**
  String get settingsPrivacy;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsStorageError.
  ///
  /// In en, this message translates to:
  /// **'Settings could not be saved on this device. Please try again.'**
  String get settingsStorageError;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// No description provided for @tosTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get tosTitle;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @legalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this text. Try again later.'**
  String get legalLoadFailed;

  /// No description provided for @balanceHiddenMask.
  ///
  /// In en, this message translates to:
  /// **'••••'**
  String get balanceHiddenMask;

  /// No description provided for @balanceHide.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get balanceHide;

  /// No description provided for @balanceShow.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get balanceShow;

  /// No description provided for @settingsPrivacyControls.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacyControls;

  /// No description provided for @settingsHideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get settingsHideBalances;

  /// No description provided for @settingsHideBalancesHelp.
  ///
  /// In en, this message translates to:
  /// **'Masks amounts shown on this device. Fields you are editing still show what you type.'**
  String get settingsHideBalancesHelp;

  /// No description provided for @settingsSessionAlerts.
  ///
  /// In en, this message translates to:
  /// **'New sign-in alerts'**
  String get settingsSessionAlerts;

  /// No description provided for @settingsSessionAlertsHelp.
  ///
  /// In en, this message translates to:
  /// **'Warns on this device when another session appears. The alert does not include an email, balance, or device name.'**
  String get settingsSessionAlertsHelp;

  /// No description provided for @sessionAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'New sign-in'**
  String get sessionAlertTitle;

  /// No description provided for @sessionAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Another session signed in. Open Freeva to review it and revoke it if it was not you.'**
  String get sessionAlertBody;

  /// No description provided for @sessionAlertReview.
  ///
  /// In en, this message translates to:
  /// **'Review sessions'**
  String get sessionAlertReview;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navRecord.
  ///
  /// In en, this message translates to:
  /// **'Record transaction'**
  String get navRecord;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @balanceHiddenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get balanceHiddenSemantics;

  /// No description provided for @keypadDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keypadDelete;

  /// No description provided for @keypadDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal point'**
  String get keypadDecimal;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @homeDatePattern.
  ///
  /// In en, this message translates to:
  /// **'EEEE, MMM d'**
  String get homeDatePattern;

  /// No description provided for @homeMonthPattern.
  ///
  /// In en, this message translates to:
  /// **'MMMM'**
  String get homeMonthPattern;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingAnon.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get homeGreetingAnon;

  /// No description provided for @seasonGreetingLine.
  ///
  /// In en, this message translates to:
  /// **'{greeting} · {day}'**
  String seasonGreetingLine(String greeting, String day);

  /// No description provided for @seasonTetTitle.
  ///
  /// In en, this message translates to:
  /// **'Happy Lunar New Year'**
  String get seasonTetTitle;

  /// No description provided for @seasonTetDay.
  ///
  /// In en, this message translates to:
  /// **'Lunar New Year\'s Day'**
  String get seasonTetDay;

  /// No description provided for @seasonTetLoading.
  ///
  /// In en, this message translates to:
  /// **'New year, new journey.'**
  String get seasonTetLoading;

  /// No description provided for @seasonNewYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello {year}'**
  String seasonNewYearTitle(String year);

  /// No description provided for @seasonNewYearDay.
  ///
  /// In en, this message translates to:
  /// **'January 1'**
  String get seasonNewYearDay;

  /// No description provided for @seasonNewYearLoading.
  ///
  /// In en, this message translates to:
  /// **'Hello {year}.'**
  String seasonNewYearLoading(String year);

  /// No description provided for @seasonNationalTitle.
  ///
  /// In en, this message translates to:
  /// **'Proud of Vietnam'**
  String get seasonNationalTitle;

  /// No description provided for @seasonNationalDay.
  ///
  /// In en, this message translates to:
  /// **'National Day'**
  String get seasonNationalDay;

  /// No description provided for @seasonReunificationDay.
  ///
  /// In en, this message translates to:
  /// **'Reunification Day'**
  String get seasonReunificationDay;

  /// No description provided for @seasonNationalLoading.
  ///
  /// In en, this message translates to:
  /// **'Proud of Vietnam.'**
  String get seasonNationalLoading;

  /// No description provided for @seasonMidAutumnTitle.
  ///
  /// In en, this message translates to:
  /// **'Happy Mid-Autumn'**
  String get seasonMidAutumnTitle;

  /// No description provided for @seasonMidAutumnDay.
  ///
  /// In en, this message translates to:
  /// **'Mid-Autumn Festival'**
  String get seasonMidAutumnDay;

  /// No description provided for @seasonMidAutumnLoading.
  ///
  /// In en, this message translates to:
  /// **'Full moon, big dreams.'**
  String get seasonMidAutumnLoading;

  /// No description provided for @seasonChristmasTitle.
  ///
  /// In en, this message translates to:
  /// **'Merry Christmas'**
  String get seasonChristmasTitle;

  /// No description provided for @seasonChristmasDay.
  ///
  /// In en, this message translates to:
  /// **'December 25'**
  String get seasonChristmasDay;

  /// No description provided for @seasonChristmasLoading.
  ///
  /// In en, this message translates to:
  /// **'A warm winter.'**
  String get seasonChristmasLoading;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get homeSearch;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, some unread'**
  String get homeNotificationsUnread;

  /// No description provided for @homeOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'{amount} {currency} · {count} wallets'**
  String homeOtherCurrency(String amount, String currency, int count);

  /// No description provided for @homeIncomeMonth.
  ///
  /// In en, this message translates to:
  /// **'Income in {month}'**
  String homeIncomeMonth(String month);

  /// No description provided for @homeExpenseMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String homeExpenseMonth(String month);

  /// No description provided for @homeQuickIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get homeQuickIncome;

  /// No description provided for @homeQuickTransfer.
  ///
  /// In en, this message translates to:
  /// **'Move money'**
  String get homeQuickTransfer;

  /// No description provided for @homeQuickWallets.
  ///
  /// In en, this message translates to:
  /// **'My wallets'**
  String get homeQuickWallets;

  /// No description provided for @homeQuickInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get homeQuickInvestments;

  /// No description provided for @homeQuickMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get homeQuickMore;

  /// No description provided for @homeQuickLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get homeQuickLess;

  /// No description provided for @homeSpendOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get homeSpendOther;

  /// No description provided for @homeSpendEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending yet.'**
  String get homeSpendEmpty;

  /// No description provided for @homeSpendRecord.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get homeSpendRecord;

  /// No description provided for @homeOtherCurrencySpend.
  ///
  /// In en, this message translates to:
  /// **'{currency} wallets: {amount} {currency} spent this month'**
  String homeOtherCurrencySpend(String currency, String amount);

  /// No description provided for @homeReviewMonth.
  ///
  /// In en, this message translates to:
  /// **'Look back at {month}'**
  String homeReviewMonth(String month);

  /// No description provided for @homeReviewLine.
  ///
  /// In en, this message translates to:
  /// **'Spent {expense} · Earned {income}'**
  String homeReviewLine(String expense, String income);

  /// No description provided for @homeReviewTopIncrease.
  ///
  /// In en, this message translates to:
  /// **'{category} rose the most'**
  String homeReviewTopIncrease(String category);

  /// No description provided for @homeReviewOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget by {percent}%'**
  String homeReviewOverBudget(int percent);

  /// No description provided for @homeCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get homeCreditTitle;

  /// No description provided for @homeCreditDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String homeCreditDue(String date);

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeSeeTransactions.
  ///
  /// In en, this message translates to:
  /// **'See transactions'**
  String get homeSeeTransactions;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your transactions will show here'**
  String get homeRecentEmpty;

  /// No description provided for @homePendingSync.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get homePendingSync;

  /// No description provided for @homeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your balance'**
  String get homeErrorTitle;

  /// No description provided for @homeErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe.'**
  String get homeErrorBody;

  /// No description provided for @homeSpokenExpense.
  ///
  /// In en, this message translates to:
  /// **'minus {amount} {currency}'**
  String homeSpokenExpense(String amount, String currency);

  /// No description provided for @homeSpokenIncome.
  ///
  /// In en, this message translates to:
  /// **'plus {amount} {currency}'**
  String homeSpokenIncome(String amount, String currency);

  /// No description provided for @homeSpokenRow.
  ///
  /// In en, this message translates to:
  /// **'{amount}, {title}, {detail}'**
  String homeSpokenRow(String amount, String title, String detail);

  /// No description provided for @homeUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get homeUncategorized;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications to show'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alerts will show here.'**
  String get notificationsEmptyBody;

  /// No description provided for @homeSpokenVnd.
  ///
  /// In en, this message translates to:
  /// **'dong'**
  String get homeSpokenVnd;

  /// No description provided for @txSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get txSearchAction;

  /// No description provided for @txFilterAction.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get txFilterAction;

  /// No description provided for @txFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Filters on'**
  String get txFilterActive;

  /// No description provided for @txPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get txPeriodThisWeek;

  /// No description provided for @txPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get txPeriodThisMonth;

  /// No description provided for @txPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get txPeriodLastMonth;

  /// No description provided for @txPeriodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get txPeriodCustom;

  /// No description provided for @txPeriodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get txPeriodAllTime;

  /// No description provided for @txMonthChip.
  ///
  /// In en, this message translates to:
  /// **'{month}'**
  String txMonthChip(String month);

  /// No description provided for @txRangeChip.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String txRangeChip(String from, String to);

  /// No description provided for @txToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get txToday;

  /// No description provided for @txDayHeader.
  ///
  /// In en, this message translates to:
  /// **'{day} · {date}'**
  String txDayHeader(String day, String date);

  /// No description provided for @txDayWithTime.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String txDayWithTime(String day, String time);

  /// No description provided for @txChipRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String txChipRemove(String label);

  /// No description provided for @txFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get txFilterReset;

  /// No description provided for @txFilterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get txFilterPeriod;

  /// No description provided for @txFilterWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get txFilterWallets;

  /// No description provided for @txFilterCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get txFilterCategories;

  /// No description provided for @txFilterTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get txFilterTags;

  /// No description provided for @txFilterAny.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txFilterAny;

  /// No description provided for @txFilterDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get txFilterDeleted;

  /// No description provided for @txFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Show {count} transactions'**
  String txFilterApply(int count);

  /// No description provided for @txFilterApplyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Show transactions'**
  String get txFilterApplyUnknown;

  /// No description provided for @txFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get txFilterDone;

  /// No description provided for @txNoResultTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions'**
  String get txNoResultTitle;

  /// No description provided for @txNoResultBody.
  ///
  /// In en, this message translates to:
  /// **'Try removing a filter.'**
  String get txNoResultBody;

  /// No description provided for @txNoResultClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get txNoResultClear;

  /// No description provided for @txEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get txEmptyTitle;

  /// No description provided for @txEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your first expense takes seconds.'**
  String get txEmptyBody;

  /// No description provided for @txEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get txEmptyAction;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search transactions or features'**
  String get txSearchHint;

  /// No description provided for @txSearchCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get txSearchCancel;

  /// No description provided for @txSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get txSearchClear;

  /// No description provided for @txSearchResults.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String txSearchResults(int count);

  /// No description provided for @txSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search by store, note or amount.'**
  String get txSearchPrompt;

  /// No description provided for @searchFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get searchFeaturesTitle;

  /// No description provided for @searchQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick open'**
  String get searchQuickTitle;

  /// No description provided for @txDetailCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txDetailCategory;

  /// No description provided for @txDetailWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get txDetailWallet;

  /// No description provided for @txDetailDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDetailDate;

  /// No description provided for @txBeforeWalletStart.
  ///
  /// In en, this message translates to:
  /// **'This date is before the wallet was set up. The transaction goes into history and reports; the wallet balance stays as it is.'**
  String get txBeforeWalletStart;

  /// No description provided for @txDetailTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get txDetailTags;

  /// No description provided for @txDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get txDetailNotes;

  /// No description provided for @txDetailFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get txDetailFrom;

  /// No description provided for @txDetailTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get txDetailTo;

  /// No description provided for @txDetailDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get txDetailDelete;

  /// No description provided for @txDetailCopy.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get txDetailCopy;

  /// No description provided for @txDetailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get txDetailEdit;

  /// No description provided for @txKindExpense.
  ///
  /// In en, this message translates to:
  /// **'expense'**
  String get txKindExpense;

  /// No description provided for @txKindIncome.
  ///
  /// In en, this message translates to:
  /// **'income'**
  String get txKindIncome;

  /// No description provided for @txKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'transfer'**
  String get txKindTransfer;

  /// No description provided for @txDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted {kind}'**
  String txDeletedToast(String kind);

  /// No description provided for @txRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get txRestoredToast;

  /// No description provided for @txTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get txTrashTitle;

  /// No description provided for @txTrashBody.
  ///
  /// In en, this message translates to:
  /// **'Restore to bring it back to your list.'**
  String get txTrashBody;

  /// No description provided for @txTrashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get txTrashRestore;

  /// No description provided for @txTrashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing deleted'**
  String get txTrashEmpty;

  /// No description provided for @txLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load transactions'**
  String get txLoadFailed;

  /// No description provided for @txTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txTransferTitle;

  /// No description provided for @txAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get txAmountLabel;

  /// No description provided for @txTransferAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount to move'**
  String get txTransferAmountLabel;

  /// No description provided for @txDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDateLabel;

  /// No description provided for @txMoreButton.
  ///
  /// In en, this message translates to:
  /// **'Note, store, tags'**
  String get txMoreButton;

  /// No description provided for @txSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get txSaveExpense;

  /// No description provided for @txSaveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save income'**
  String get txSaveIncome;

  /// No description provided for @txSaveTransfer.
  ///
  /// In en, this message translates to:
  /// **'Save transfer'**
  String get txSaveTransfer;

  /// No description provided for @txSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get txSaveChanges;

  /// No description provided for @txEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {kind}'**
  String txEditTitle(String kind);

  /// No description provided for @txMerchantLabel.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get txMerchantLabel;

  /// No description provided for @txMerchantHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Corner Café'**
  String get txMerchantHint;

  /// No description provided for @txNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get txNotesHint;

  /// No description provided for @txAddTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get txAddTag;

  /// No description provided for @txPickCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get txPickCategory;

  /// No description provided for @txFindCategory.
  ///
  /// In en, this message translates to:
  /// **'Find a category'**
  String get txFindCategory;

  /// No description provided for @txFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get txFrequent;

  /// No description provided for @txNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get txNewCategory;

  /// No description provided for @txNewCategoryCta.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get txNewCategoryCta;

  /// No description provided for @txNewCategoryCtaNamed.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String txNewCategoryCtaNamed(String name);

  /// No description provided for @txNewCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get txNewCategoryName;

  /// No description provided for @txNewCategoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get txNewCategoryNameHint;

  /// No description provided for @txNewCategoryExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a category with this name'**
  String get txNewCategoryExists;

  /// No description provided for @txNewCategoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create it. Try again.'**
  String get txNewCategoryFailed;

  /// No description provided for @txNewCategoryNoteExpense.
  ///
  /// In en, this message translates to:
  /// **'Added to your expense categories. Change its icon and colour in Categories.'**
  String get txNewCategoryNoteExpense;

  /// No description provided for @txNewCategoryNoteIncome.
  ///
  /// In en, this message translates to:
  /// **'Added to your income categories. Change its icon and colour in Categories.'**
  String get txNewCategoryNoteIncome;

  /// No description provided for @txNewCategoryCreate.
  ///
  /// In en, this message translates to:
  /// **'Create and pick'**
  String get txNewCategoryCreate;

  /// No description provided for @txFindOrCreateTag.
  ///
  /// In en, this message translates to:
  /// **'Find or create a tag'**
  String get txFindOrCreateTag;

  /// No description provided for @txCreateTag.
  ///
  /// In en, this message translates to:
  /// **'Create tag “{name}”'**
  String txCreateTag(String name);

  /// No description provided for @txSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get txSelected;

  /// No description provided for @txSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap direction'**
  String get txSwap;

  /// No description provided for @txPickWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get txPickWallet;

  /// No description provided for @txWalletSubExpense.
  ///
  /// In en, this message translates to:
  /// **'The expense comes out of this wallet'**
  String get txWalletSubExpense;

  /// No description provided for @txWalletSubIncome.
  ///
  /// In en, this message translates to:
  /// **'The income goes into this wallet'**
  String get txWalletSubIncome;

  /// No description provided for @txRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate at {time}'**
  String txRateLabel(String time);

  /// No description provided for @txRateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate'**
  String get txRateEmpty;

  /// No description provided for @txRateValue.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String txRateValue(String from, String rate, String to);

  /// No description provided for @txReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get txReceived;

  /// No description provided for @txRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get txRateTitle;

  /// No description provided for @txDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get txDateTitle;

  /// No description provided for @txDateTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get txDateTimeTitle;

  /// No description provided for @txTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get txTimeLabel;

  /// No description provided for @txTimeNone.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get txTimeNone;

  /// No description provided for @txTimeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear time'**
  String get txTimeClear;

  /// No description provided for @txDateTimeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get txDateTimeDone;

  /// No description provided for @txYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get txYesterday;

  /// No description provided for @txTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get txTomorrow;

  /// No description provided for @txSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved {kind}'**
  String txSavedToast(String kind);

  /// No description provided for @txDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this {kind}?'**
  String txDiscardTitle(String kind);

  /// No description provided for @txDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The amount and note won\'t be saved.'**
  String get txDiscardBody;

  /// No description provided for @txKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get txKeepEditing;

  /// No description provided for @txDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get txDiscard;

  /// No description provided for @txAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount first.'**
  String get txAmountMissing;

  /// No description provided for @txPickDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose the wallet that receives it.'**
  String get txPickDestination;

  /// No description provided for @txCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick a category for this expense.'**
  String get txCategoryMissing;

  /// No description provided for @txRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'This rate doesn\'t work for this amount.'**
  String get txRateInvalid;

  /// No description provided for @walletTotal.
  ///
  /// In en, this message translates to:
  /// **'Total balance · {count, plural, =1{1 wallet} other{{count} wallets}}'**
  String walletTotal(int count);

  /// No description provided for @walletOtherTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {count, plural, =1{1 wallet} other{{count} wallets}}'**
  String walletOtherTotal(String amount, int count);

  /// No description provided for @walletSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get walletSort;

  /// No description provided for @walletSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrange wallets'**
  String get walletSortTitle;

  /// No description provided for @walletSortHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag, or use the arrows.'**
  String get walletSortHint;

  /// No description provided for @walletSortDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get walletSortDone;

  /// No description provided for @walletMoveUpNamed.
  ///
  /// In en, this message translates to:
  /// **'Move {name} up'**
  String walletMoveUpNamed(String name);

  /// No description provided for @walletMoveDownNamed.
  ///
  /// In en, this message translates to:
  /// **'Move {name} down'**
  String walletMoveDownNamed(String name);

  /// No description provided for @walletSortFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the order. Try again.'**
  String get walletSortFailed;

  /// No description provided for @walletHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden wallets'**
  String get walletHiddenTitle;

  /// No description provided for @walletHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'History stays. Restore any time.'**
  String get walletHiddenHint;

  /// No description provided for @walletRestoreShort.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get walletRestoreShort;

  /// No description provided for @walletRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} is back'**
  String walletRestored(String name);

  /// No description provided for @walletRestoreNamed.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String walletRestoreNamed(String name);

  /// No description provided for @walletDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String walletDueOn(String date);

  /// No description provided for @walletTypeCurrency.
  ///
  /// In en, this message translates to:
  /// **'{type} · {currency}'**
  String walletTypeCurrency(String type, String currency);

  /// No description provided for @walletMonthIn.
  ///
  /// In en, this message translates to:
  /// **'In, month {month}'**
  String walletMonthIn(String month);

  /// No description provided for @walletMonthOut.
  ///
  /// In en, this message translates to:
  /// **'Out, month {month}'**
  String walletMonthOut(String month);

  /// No description provided for @walletRecordFrom.
  ///
  /// In en, this message translates to:
  /// **'Record from here'**
  String get walletRecordFrom;

  /// No description provided for @walletTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get walletTransfer;

  /// No description provided for @walletEditCard.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get walletEditCard;

  /// No description provided for @walletNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get walletNoTransactions;

  /// No description provided for @walletNoTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Record the first one from this wallet.'**
  String get walletNoTransactionsBody;

  /// No description provided for @creditNoTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Record the first one from this card.'**
  String get creditNoTransactionsBody;

  /// No description provided for @walletNotFound.
  ///
  /// In en, this message translates to:
  /// **'This wallet isn\'t here'**
  String get walletNotFound;

  /// No description provided for @walletEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No wallets yet'**
  String get walletEmptyTitle;

  /// No description provided for @walletEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first wallet to start.'**
  String get walletEmptyBody;

  /// No description provided for @creditDebtLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance owed · Credit card'**
  String get creditDebtLabel;

  /// No description provided for @creditAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get creditAvailableLabel;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {amount}'**
  String creditLimit(String amount);

  /// No description provided for @creditDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get creditDueTitle;

  /// No description provided for @creditDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{1 day left} other{{count} days left}}'**
  String creditDaysLeft(int count);

  /// No description provided for @creditCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement closes'**
  String get creditCloseTitle;

  /// No description provided for @creditCloseValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day} each month'**
  String creditCloseValue(int day);

  /// No description provided for @creditNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get creditNotSet;

  /// No description provided for @creditRecordFrom.
  ///
  /// In en, this message translates to:
  /// **'Record from card'**
  String get creditRecordFrom;

  /// No description provided for @cardPayPeriod.
  ///
  /// In en, this message translates to:
  /// **'This period {amount}'**
  String cardPayPeriod(String amount);

  /// No description provided for @cardPayHint.
  ///
  /// In en, this message translates to:
  /// **'Money moves from the wallet to the card, it isn’t a new expense.'**
  String get cardPayHint;

  /// No description provided for @cardPayOver.
  ///
  /// In en, this message translates to:
  /// **'That’s more than what’s owed, the rest stays on the card.'**
  String get cardPayOver;

  /// No description provided for @cardPaySaved.
  ///
  /// In en, this message translates to:
  /// **'Card payment saved'**
  String get cardPaySaved;

  /// No description provided for @creditPay.
  ///
  /// In en, this message translates to:
  /// **'Pay card'**
  String get creditPay;

  /// No description provided for @walletLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load wallets'**
  String get walletLoadError;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Card name'**
  String get cardName;

  /// No description provided for @walletCurrencyField.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get walletCurrencyField;

  /// No description provided for @walletCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose currency'**
  String get walletCurrencyTitle;

  /// No description provided for @walletCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get walletCurrentBalance;

  /// No description provided for @creditCurrentDebt.
  ///
  /// In en, this message translates to:
  /// **'Current balance owed'**
  String get creditCurrentDebt;

  /// No description provided for @creditInitialDebt.
  ///
  /// In en, this message translates to:
  /// **'Starting balance owed'**
  String get creditInitialDebt;

  /// No description provided for @creditDebtHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the total you owe on the card. If a closed statement is still unpaid, enter it in the field above so Freeva shows the amount to pay and lowers it as you pay the card.'**
  String get creditDebtHelp;

  /// No description provided for @creditStatementDue.
  ///
  /// In en, this message translates to:
  /// **'Closed statement still to pay'**
  String get creditStatementDue;

  /// No description provided for @creditStatementDueInvalid.
  ///
  /// In en, this message translates to:
  /// **'Cannot be more than the total owed.'**
  String get creditStatementDueInvalid;

  /// No description provided for @creditStatementRemaining.
  ///
  /// In en, this message translates to:
  /// **'Closed statement to pay'**
  String get creditStatementRemaining;

  /// No description provided for @creditLimitField.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get creditLimitField;

  /// No description provided for @creditMinimumField.
  ///
  /// In en, this message translates to:
  /// **'Minimum payment'**
  String get creditMinimumField;

  /// No description provided for @creditMinimumTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimum payment'**
  String get creditMinimumTitle;

  /// No description provided for @creditCloseField.
  ///
  /// In en, this message translates to:
  /// **'Statement day'**
  String get creditCloseField;

  /// No description provided for @creditDueField.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get creditDueField;

  /// No description provided for @creditDayValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String creditDayValue(int day);

  /// No description provided for @creditPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get creditPickDay;

  /// No description provided for @creditOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Limit, minimum payment, and days can stay empty.'**
  String get creditOptionalHint;

  /// No description provided for @walletSave.
  ///
  /// In en, this message translates to:
  /// **'Save wallet'**
  String get walletSave;

  /// No description provided for @creditSave.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get creditSave;

  /// No description provided for @walletSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get walletSaveChanges;

  /// No description provided for @walletLockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Type · Currency'**
  String get walletLockedLabel;

  /// No description provided for @walletLockedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{type}, {currency}, locked because the wallet has transactions'**
  String walletLockedSemantics(String type, String currency);

  /// No description provided for @walletHiddenToast.
  ///
  /// In en, this message translates to:
  /// **'{name} hidden'**
  String walletHiddenToast(String name);

  /// No description provided for @walletNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get walletNameMissing;

  /// No description provided for @walletAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'That amount doesn\'t look right.'**
  String get walletAmountInvalid;

  /// No description provided for @dayDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose statement payment day'**
  String get dayDueTitle;

  /// No description provided for @dayCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose statement closing day'**
  String get dayCloseTitle;

  /// No description provided for @dayMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get dayMonthly;

  /// No description provided for @dayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Pick day {day}'**
  String dayConfirm(int day);

  /// No description provided for @dayClear.
  ///
  /// In en, this message translates to:
  /// **'Leave empty'**
  String get dayClear;

  /// No description provided for @dayCloseMark.
  ///
  /// In en, this message translates to:
  /// **'Statement day'**
  String get dayCloseMark;

  /// No description provided for @dayDueMark.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get dayDueMark;

  /// No description provided for @dayMarkedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}, {mark}'**
  String dayMarkedSemantics(int day, String mark);

  /// No description provided for @categoryTabExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryTabExpense;

  /// No description provided for @categoryTabIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryTabIncome;

  /// No description provided for @categoryTabs.
  ///
  /// In en, this message translates to:
  /// **'Category type'**
  String get categoryTabs;

  /// No description provided for @categoryChildCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subcategory} other{{count} subcategories}}'**
  String categoryChildCount(int count);

  /// No description provided for @categoryHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden categories'**
  String get categoryHiddenTitle;

  /// No description provided for @categoryHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Past transactions keep these categories.'**
  String get categoryHiddenHint;

  /// No description provided for @categoryRestoreShort.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get categoryRestoreShort;

  /// No description provided for @categoryRestoreNamed.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String categoryRestoreNamed(String name);

  /// No description provided for @categoryRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} is back'**
  String categoryRestored(String name);

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoryEmptyTitle;

  /// No description provided for @categoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add one to get started.'**
  String get categoryEmptyBody;

  /// No description provided for @categoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load categories'**
  String get categoryLoadError;

  /// No description provided for @categoryIconFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryIconFood;

  /// No description provided for @categoryIconCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get categoryIconCoffee;

  /// No description provided for @categoryIconGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryIconGroceries;

  /// No description provided for @categoryIconShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryIconShopping;

  /// No description provided for @categoryIconClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get categoryIconClothes;

  /// No description provided for @categoryIconGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get categoryIconGifts;

  /// No description provided for @categoryIconTransport.
  ///
  /// In en, this message translates to:
  /// **'Car, motorbike'**
  String get categoryIconTransport;

  /// No description provided for @categoryIconBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get categoryIconBus;

  /// No description provided for @categoryIconFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get categoryIconFuel;

  /// No description provided for @categoryIconTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryIconTravel;

  /// No description provided for @categoryIconHousing.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryIconHousing;

  /// No description provided for @categoryIconRepair.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get categoryIconRepair;

  /// No description provided for @categoryIconElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get categoryIconElectricity;

  /// No description provided for @categoryIconWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get categoryIconWater;

  /// No description provided for @categoryIconInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get categoryIconInternet;

  /// No description provided for @categoryIconPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get categoryIconPhone;

  /// No description provided for @categoryIconHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryIconHealth;

  /// No description provided for @categoryIconMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get categoryIconMedicine;

  /// No description provided for @categoryIconSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categoryIconSports;

  /// No description provided for @categoryIconFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get categoryIconFamily;

  /// No description provided for @categoryIconPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get categoryIconPets;

  /// No description provided for @categoryIconBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty'**
  String get categoryIconBeauty;

  /// No description provided for @categoryIconEducation.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get categoryIconEducation;

  /// No description provided for @categoryIconBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get categoryIconBooks;

  /// No description provided for @categoryIconMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryIconMusic;

  /// No description provided for @categoryIconEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get categoryIconEntertainment;

  /// No description provided for @categoryIconGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get categoryIconGames;

  /// No description provided for @categoryIconSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get categoryIconSalary;

  /// No description provided for @categoryIconBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get categoryIconBonus;

  /// No description provided for @categoryIconInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investing'**
  String get categoryIconInvestment;

  /// No description provided for @categoryIconWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryIconWork;

  /// No description provided for @categoryIconOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get categoryIconOtherIncome;

  /// No description provided for @categoryIconBills.
  ///
  /// In en, this message translates to:
  /// **'Taxes, fees'**
  String get categoryIconBills;

  /// No description provided for @categoryIconInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get categoryIconInsurance;

  /// No description provided for @categoryIconSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get categoryIconSubscription;

  /// No description provided for @categoryIconOtherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryIconOtherExpense;

  /// No description provided for @categoryColorNone.
  ///
  /// In en, this message translates to:
  /// **'No colour'**
  String get categoryColorNone;

  /// No description provided for @categoryColorBrandPrimary.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get categoryColorBrandPrimary;

  /// No description provided for @categoryColorBlueDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep blue'**
  String get categoryColorBlueDeep;

  /// No description provided for @categoryColorBrandSecondary.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get categoryColorBrandSecondary;

  /// No description provided for @categoryColorOceanDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep ocean'**
  String get categoryColorOceanDeep;

  /// No description provided for @categoryColorBrandAccent.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get categoryColorBrandAccent;

  /// No description provided for @categoryColorVioletDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep violet'**
  String get categoryColorVioletDeep;

  /// No description provided for @categoryColorSuccess.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get categoryColorSuccess;

  /// No description provided for @categoryColorWarning.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get categoryColorWarning;

  /// No description provided for @categoryColorBlueLight.
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get categoryColorBlueLight;

  /// No description provided for @categoryColorBrandHighlight.
  ///
  /// In en, this message translates to:
  /// **'Light sky'**
  String get categoryColorBrandHighlight;

  /// No description provided for @categoryColorVioletLight.
  ///
  /// In en, this message translates to:
  /// **'Light violet'**
  String get categoryColorVioletLight;

  /// No description provided for @categoryColorGreenLight.
  ///
  /// In en, this message translates to:
  /// **'Light green'**
  String get categoryColorGreenLight;

  /// No description provided for @categoryColorYellowLight.
  ///
  /// In en, this message translates to:
  /// **'Light yellow'**
  String get categoryColorYellowLight;

  /// No description provided for @categoryColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get categoryColorPink;

  /// No description provided for @categoryColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get categoryColorOrange;

  /// No description provided for @categoryColorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get categoryColorBrown;

  /// No description provided for @categoryColorLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get categoryColorLime;

  /// No description provided for @categoryColorOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get categoryColorOlive;

  /// No description provided for @categoryColorPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get categoryColorPlum;

  /// No description provided for @categoryColorGray.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get categoryColorGray;

  /// No description provided for @categoryIconGroupFood.
  ///
  /// In en, this message translates to:
  /// **'Food · shopping'**
  String get categoryIconGroupFood;

  /// No description provided for @categoryIconGroupHome.
  ///
  /// In en, this message translates to:
  /// **'Getting around · home'**
  String get categoryIconGroupHome;

  /// No description provided for @categoryIconGroupLife.
  ///
  /// In en, this message translates to:
  /// **'Health · family · fun'**
  String get categoryIconGroupLife;

  /// No description provided for @categoryIconGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Income · money'**
  String get categoryIconGroupMoney;

  /// No description provided for @categoryPickParent.
  ///
  /// In en, this message translates to:
  /// **'Pick a main category'**
  String get categoryPickParent;

  /// No description provided for @categoryNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get categoryNameMissing;

  /// No description provided for @categoryMoreIcons.
  ///
  /// In en, this message translates to:
  /// **'More icons'**
  String get categoryMoreIcons;

  /// No description provided for @categoryIconSearch.
  ///
  /// In en, this message translates to:
  /// **'Search: fuel, pets…'**
  String get categoryIconSearch;

  /// No description provided for @categoryIconSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search icons'**
  String get categoryIconSearchLabel;

  /// No description provided for @categoryIconDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get categoryIconDone;

  /// No description provided for @categoryIconNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No icons match.'**
  String get categoryIconNoMatch;

  /// No description provided for @categorySave.
  ///
  /// In en, this message translates to:
  /// **'Save category'**
  String get categorySave;

  /// No description provided for @categorySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get categorySaveChanges;

  /// No description provided for @categoryHideShort.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get categoryHideShort;

  /// No description provided for @categoryDeleteShort.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoryDeleteShort;

  /// No description provided for @categoryChildrenBlock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subcategory left} other{{count} subcategories left}}'**
  String categoryChildrenBlock(int count);

  /// No description provided for @categoryHiddenToast.
  ///
  /// In en, this message translates to:
  /// **'{name} hidden'**
  String categoryHiddenToast(String name);

  /// No description provided for @categoryDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String categoryDeletedToast(String name);

  /// No description provided for @categoryDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String categoryDeleteQuestion(String name);

  /// No description provided for @categoryDeleteNoUndo.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get categoryDeleteNoUndo;

  /// No description provided for @categoryDeleteMove.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. {count, plural, =1{1 transaction moves} other{{count} transactions move}} to:'**
  String categoryDeleteMove(int count);

  /// No description provided for @categoryMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move transactions to'**
  String get categoryMoveTo;

  /// No description provided for @reportYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get reportYear;

  /// No description provided for @reportYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String reportYearTitle(String year);

  /// No description provided for @reportMonthTitlePattern.
  ///
  /// In en, this message translates to:
  /// **'MMMM, yyyy'**
  String get reportMonthTitlePattern;

  /// No description provided for @reportShortDatePattern.
  ///
  /// In en, this message translates to:
  /// **'MM/dd'**
  String get reportShortDatePattern;

  /// No description provided for @reportRangeDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String reportRangeDays(int count);

  /// No description provided for @reportAverageDay.
  ///
  /// In en, this message translates to:
  /// **'Average spend/day'**
  String get reportAverageDay;

  /// No description provided for @reportBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly budget'**
  String get reportBudgetSet;

  /// No description provided for @reportBudgetSoon.
  ///
  /// In en, this message translates to:
  /// **'Budgets are coming soon'**
  String get reportBudgetSoon;

  /// No description provided for @reportTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending trend'**
  String get reportTrendTitle;

  /// No description provided for @reportTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get reportTotalIncome;

  /// No description provided for @reportTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total spending'**
  String get reportTotalExpense;

  /// No description provided for @reportSavings.
  ///
  /// In en, this message translates to:
  /// **'Saved (income − spending)'**
  String get reportSavings;

  /// No description provided for @reportSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get reportSavingsRate;

  /// No description provided for @reportWalletTotal.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get reportWalletTotal;

  /// No description provided for @reportCompareSame.
  ///
  /// In en, this message translates to:
  /// **'vs same period'**
  String get reportCompareSame;

  /// No description provided for @reportCompareWeekStart.
  ///
  /// In en, this message translates to:
  /// **'vs start of week'**
  String get reportCompareWeekStart;

  /// No description provided for @reportCompareMonthStart.
  ///
  /// In en, this message translates to:
  /// **'vs start of month'**
  String get reportCompareMonthStart;

  /// No description provided for @reportCompareYearStart.
  ///
  /// In en, this message translates to:
  /// **'vs start of year'**
  String get reportCompareYearStart;

  /// No description provided for @reportCompareChange.
  ///
  /// In en, this message translates to:
  /// **'{change} vs {previous}'**
  String reportCompareChange(String change, String previous);

  /// No description provided for @reportVsWeekDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Compared with day 1 of last week} other{Compared with the first {days} days of last week}}'**
  String reportVsWeekDays(int days);

  /// No description provided for @reportVsWeek.
  ///
  /// In en, this message translates to:
  /// **'Compared with last week'**
  String get reportVsWeek;

  /// No description provided for @reportVsMonthDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Compared with {month} 1} other{Compared with {month} 1–{days}}}'**
  String reportVsMonthDays(int days, String month);

  /// No description provided for @reportVsMonth.
  ///
  /// In en, this message translates to:
  /// **'Compared with {month}'**
  String reportVsMonth(String month);

  /// No description provided for @reportVsPeriodDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Compared with day 1 of the last period} other{Compared with the first {days} days of the last period}}'**
  String reportVsPeriodDays(int days);

  /// No description provided for @reportVsPeriod.
  ///
  /// In en, this message translates to:
  /// **'Compared with the last period'**
  String get reportVsPeriod;

  /// No description provided for @reportVsYearSame.
  ///
  /// In en, this message translates to:
  /// **'Compared with the same days of {year}'**
  String reportVsYearSame(String year);

  /// No description provided for @reportVsYear.
  ///
  /// In en, this message translates to:
  /// **'Compared with {year}'**
  String reportVsYear(String year);

  /// No description provided for @reportComparePeriod.
  ///
  /// In en, this message translates to:
  /// **'vs last period'**
  String get reportComparePeriod;

  /// No description provided for @reportBudgetUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the budget used'**
  String reportBudgetUsed(String percent);

  /// No description provided for @reportBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String reportBudgetLeft(String amount);

  /// No description provided for @reportBudgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String reportBudgetOver(String amount);

  /// No description provided for @reportNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get reportNoChange;

  /// No description provided for @reportCompareNoData.
  ///
  /// In en, this message translates to:
  /// **'No data for the period before'**
  String get reportCompareNoData;

  /// No description provided for @reportTrendPartial.
  ///
  /// In en, this message translates to:
  /// **'* {elapsed} of {total} days so far, left out of the average'**
  String reportTrendPartial(int elapsed, int total);

  /// No description provided for @reportTrendSameWeek.
  ///
  /// In en, this message translates to:
  /// **'Same days last week ({days}): '**
  String reportTrendSameWeek(int days);

  /// No description provided for @reportTrendSameMonth.
  ///
  /// In en, this message translates to:
  /// **'Same days of month {month} ({days}): '**
  String reportTrendSameMonth(String month, int days);

  /// No description provided for @reportTrendSameYear.
  ///
  /// In en, this message translates to:
  /// **'Same days of {year} ({days}): '**
  String reportTrendSameYear(String year, int days);

  /// No description provided for @reportCompareWeek.
  ///
  /// In en, this message translates to:
  /// **'vs last week'**
  String get reportCompareWeek;

  /// No description provided for @reportCompareMonth.
  ///
  /// In en, this message translates to:
  /// **'vs {month}'**
  String reportCompareMonth(String month);

  /// No description provided for @reportCompareYear.
  ///
  /// In en, this message translates to:
  /// **'vs last year'**
  String get reportCompareYear;

  /// No description provided for @reportChangePoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String reportChangePoints(String points);

  /// No description provided for @reportFlowTitleWeek.
  ///
  /// In en, this message translates to:
  /// **'Cash flow this week'**
  String get reportFlowTitleWeek;

  /// No description provided for @reportFlowTitleMonth.
  ///
  /// In en, this message translates to:
  /// **'Cash flow this month'**
  String get reportFlowTitleMonth;

  /// No description provided for @reportFlowTitleYear.
  ///
  /// In en, this message translates to:
  /// **'Cash flow this year'**
  String get reportFlowTitleYear;

  /// No description provided for @reportFlowTitleRange.
  ///
  /// In en, this message translates to:
  /// **'Cash flow in the period'**
  String get reportFlowTitleRange;

  /// No description provided for @reportFlowSubDay.
  ///
  /// In en, this message translates to:
  /// **'Income − spending, running total'**
  String get reportFlowSubDay;

  /// No description provided for @reportFlowSubWeek.
  ///
  /// In en, this message translates to:
  /// **'Income − spending, running total by week'**
  String get reportFlowSubWeek;

  /// No description provided for @reportFlowSubMonth.
  ///
  /// In en, this message translates to:
  /// **'Income − spending, running total by month'**
  String get reportFlowSubMonth;

  /// No description provided for @reportFlowZero.
  ///
  /// In en, this message translates to:
  /// **'Zero'**
  String get reportFlowZero;

  /// No description provided for @reportFlowToday.
  ///
  /// In en, this message translates to:
  /// **'{date} · today'**
  String reportFlowToday(String date);

  /// No description provided for @reportFlowBiggestIncome.
  ///
  /// In en, this message translates to:
  /// **'Biggest income · {date}'**
  String reportFlowBiggestIncome(String date);

  /// No description provided for @reportFlowBiggestExpense.
  ///
  /// In en, this message translates to:
  /// **'Biggest spend · {date}'**
  String reportFlowBiggestExpense(String date);

  /// No description provided for @reportFlowBiggestIncomeNone.
  ///
  /// In en, this message translates to:
  /// **'Biggest income'**
  String get reportFlowBiggestIncomeNone;

  /// No description provided for @reportFlowBiggestExpenseNone.
  ///
  /// In en, this message translates to:
  /// **'Biggest spend'**
  String get reportFlowBiggestExpenseNone;

  /// No description provided for @reportFlowNone.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get reportFlowNone;

  /// No description provided for @reportFlowEmpty.
  ///
  /// In en, this message translates to:
  /// **'No income or spending in this period'**
  String get reportFlowEmpty;

  /// No description provided for @reportFlowEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The cash flow chart appears once you record a transaction.'**
  String get reportFlowEmptyBody;

  /// No description provided for @reportFlowSemantics.
  ///
  /// In en, this message translates to:
  /// **'Running net cash flow: now {last}, highest {high}, lowest {low}'**
  String reportFlowSemantics(String last, String high, String low);

  /// No description provided for @reportTrendOngoing.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get reportTrendOngoing;

  /// No description provided for @reportBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get reportBreakdownTitle;

  /// No description provided for @reportBreakdownPageExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending breakdown'**
  String get reportBreakdownPageExpense;

  /// No description provided for @reportBreakdownPageIncome.
  ///
  /// In en, this message translates to:
  /// **'Income breakdown'**
  String get reportBreakdownPageIncome;

  /// No description provided for @reportBreakdownCount.
  ///
  /// In en, this message translates to:
  /// **'{count} categories'**
  String reportBreakdownCount(int count);

  /// No description provided for @reportBreakdownNote.
  ///
  /// In en, this message translates to:
  /// **'Subcategories are counted in their parent. Tap a row to see its transactions.'**
  String get reportBreakdownNote;

  /// No description provided for @reportInWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get reportInWeek;

  /// No description provided for @reportInMonth.
  ///
  /// In en, this message translates to:
  /// **'In month {month}'**
  String reportInMonth(String month);

  /// No description provided for @reportInYear.
  ///
  /// In en, this message translates to:
  /// **'In {year}'**
  String reportInYear(String year);

  /// No description provided for @reportInRange.
  ///
  /// In en, this message translates to:
  /// **'In the chosen range'**
  String get reportInRange;

  /// No description provided for @reportDetail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get reportDetail;

  /// No description provided for @reportDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt and loans'**
  String get reportDebtTitle;

  /// No description provided for @reportDebtChange.
  ///
  /// In en, this message translates to:
  /// **'Debt changed by'**
  String get reportDebtChange;

  /// No description provided for @reportDebtFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get reportDebtFalling;

  /// No description provided for @reportDebtRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get reportDebtRising;

  /// No description provided for @reportDebtPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get reportDebtPaid;

  /// No description provided for @reportDebtBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed or spent on cards'**
  String get reportDebtBorrowed;

  /// No description provided for @reportDebtDue.
  ///
  /// In en, this message translates to:
  /// **'Next loan payment: {amount} on {date}'**
  String reportDebtDue(String amount, String date);

  /// No description provided for @reportDebtDueNoAmount.
  ///
  /// In en, this message translates to:
  /// **'A loan payment is due {date}'**
  String reportDebtDueNoAmount(String date);

  /// No description provided for @reportInvestTitle.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get reportInvestTitle;

  /// No description provided for @reportInvestPnlMonth.
  ///
  /// In en, this message translates to:
  /// **'Gain/loss in the month'**
  String get reportInvestPnlMonth;

  /// No description provided for @reportInvestPnl.
  ///
  /// In en, this message translates to:
  /// **'Gain/loss'**
  String get reportInvestPnl;

  /// No description provided for @reportInvestAdded.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get reportInvestAdded;

  /// No description provided for @reportInvestWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn or sold'**
  String get reportInvestWithdrawn;

  /// No description provided for @reportTrendAverageWeeks.
  ///
  /// In en, this message translates to:
  /// **'Average of {count} weeks'**
  String reportTrendAverageWeeks(int count);

  /// No description provided for @reportTrendAverageMonths.
  ///
  /// In en, this message translates to:
  /// **'Average of {count} months'**
  String reportTrendAverageMonths(int count);

  /// No description provided for @reportTrendAverageYears.
  ///
  /// In en, this message translates to:
  /// **'Average of {count} years'**
  String reportTrendAverageYears(int count);

  /// No description provided for @reportViewExpense.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get reportViewExpense;

  /// No description provided for @reportViewIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get reportViewIncome;

  /// No description provided for @reportViewWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get reportViewWallet;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportOther;

  /// No description provided for @reportOtherCount.
  ///
  /// In en, this message translates to:
  /// **'Other · {count} categories'**
  String reportOtherCount(int count);

  /// No description provided for @reportFlowIn.
  ///
  /// In en, this message translates to:
  /// **'In +{amount}'**
  String reportFlowIn(String amount);

  /// No description provided for @reportFlowOut.
  ///
  /// In en, this message translates to:
  /// **'Out −{amount}'**
  String reportFlowOut(String amount);

  /// No description provided for @reportFlowTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfers {amount}'**
  String reportFlowTransfer(String amount);

  /// No description provided for @reportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data for {period}'**
  String reportEmptyTitle(String period);

  /// No description provided for @reportEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Record a transaction to see your numbers.'**
  String get reportEmptyHint;

  /// No description provided for @reportBackWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get reportBackWeek;

  /// No description provided for @reportBackMonth.
  ///
  /// In en, this message translates to:
  /// **'Back to this month'**
  String get reportBackMonth;

  /// No description provided for @reportBackYear.
  ///
  /// In en, this message translates to:
  /// **'Back to this year'**
  String get reportBackYear;

  /// No description provided for @reportUnitThousand.
  ///
  /// In en, this message translates to:
  /// **'k'**
  String get reportUnitThousand;

  /// No description provided for @reportUnitMillion.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get reportUnitMillion;

  /// No description provided for @reportUnitBillion.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get reportUnitBillion;

  /// No description provided for @reportTrendSemantics.
  ///
  /// In en, this message translates to:
  /// **'Spending, last {count}: {items}'**
  String reportTrendSemantics(int count, String items);

  /// No description provided for @reportMonthShort.
  ///
  /// In en, this message translates to:
  /// **'M{month}'**
  String reportMonthShort(String month);

  /// No description provided for @reportRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a date range'**
  String get reportRangeTitle;

  /// No description provided for @reportQuick7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get reportQuick7;

  /// No description provided for @reportQuick30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get reportQuick30;

  /// No description provided for @reportQuickQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get reportQuickQuarter;

  /// No description provided for @reportWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Mon,Tue,Wed,Thu,Fri,Sat,Sun'**
  String get reportWeekdays;

  /// No description provided for @reportRangePickStart.
  ///
  /// In en, this message translates to:
  /// **'Pick the first day'**
  String get reportRangePickStart;

  /// No description provided for @reportRangePickEnd.
  ///
  /// In en, this message translates to:
  /// **'Now pick the last day'**
  String get reportRangePickEnd;

  /// No description provided for @reportDayFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String reportDayFrom(String date);

  /// No description provided for @reportDayTo.
  ///
  /// In en, this message translates to:
  /// **'To {date}'**
  String reportDayTo(String date);

  /// No description provided for @reportDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String reportDayToday(String date);

  /// No description provided for @reportShareExpense.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of spending'**
  String reportShareExpense(String percent);

  /// No description provided for @reportShareIncome.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of income'**
  String reportShareIncome(String percent);

  /// No description provided for @reportShareCount.
  ///
  /// In en, this message translates to:
  /// **'{share} · {count} transactions'**
  String reportShareCount(String share, int count);

  /// No description provided for @reportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get reportTransactions;

  /// No description provided for @reportLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get reportLoadMore;

  /// No description provided for @reportSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get reportSortNewest;

  /// No description provided for @reportSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get reportSortOldest;

  /// No description provided for @reportSortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get reportSortLargest;

  /// No description provided for @reportSortSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get reportSortSmallest;

  /// No description provided for @reportSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort transactions'**
  String get reportSortLabel;

  /// No description provided for @reportLargestError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load transactions'**
  String get reportLargestError;

  /// No description provided for @meTitle.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get meTitle;

  /// No description provided for @meGroupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get meGroupApp;

  /// No description provided for @meWallets.
  ///
  /// In en, this message translates to:
  /// **'My wallets'**
  String get meWallets;

  /// No description provided for @meCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get meCategories;

  /// No description provided for @meTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get meTags;

  /// No description provided for @meRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get meRecurring;

  /// No description provided for @meCalendar.
  ///
  /// In en, this message translates to:
  /// **'Money calendar'**
  String get meCalendar;

  /// No description provided for @meCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get meCurrency;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Money calendar'**
  String get calendarTitle;

  /// No description provided for @calendarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load calendar'**
  String get calendarLoadError;

  /// No description provided for @calendarUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up this month'**
  String get calendarUpcoming;

  /// No description provided for @calendarUpcomingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing else coming up.'**
  String get calendarUpcomingEmpty;

  /// No description provided for @calendarDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get calendarDayEmpty;

  /// No description provided for @calendarAutoOn.
  ///
  /// In en, this message translates to:
  /// **'Posts itself on {date}'**
  String calendarAutoOn(String date);

  /// No description provided for @calendarDayA11y.
  ///
  /// In en, this message translates to:
  /// **'{date}, {count, plural, one{1 item} other{{count} items}}'**
  String calendarDayA11y(String date, int count);

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarSectionTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get calendarSectionTransactions;

  /// No description provided for @calendarSectionRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get calendarSectionRecurring;

  /// No description provided for @calendarSectionBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get calendarSectionBills;

  /// No description provided for @billsStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billsStatusPaid;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring and bills'**
  String get recurringTitle;

  /// No description provided for @recurringAdd.
  ///
  /// In en, this message translates to:
  /// **'Add recurring'**
  String get recurringAdd;

  /// No description provided for @recurringSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get recurringSave;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recurring yet'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add rent, salary, or a bill like electricity so Freeva posts or reminds you on time.'**
  String get recurringEmptyBody;

  /// No description provided for @recurringLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load recurring'**
  String get recurringLoadError;

  /// No description provided for @recurringAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get recurringAmount;

  /// No description provided for @recurringWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get recurringWallet;

  /// No description provided for @recurringCounterWallet.
  ///
  /// In en, this message translates to:
  /// **'To wallet'**
  String get recurringCounterWallet;

  /// No description provided for @recurringCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recurringCategory;

  /// No description provided for @recurringTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get recurringTypeExpense;

  /// No description provided for @recurringTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get recurringTypeIncome;

  /// No description provided for @recurringTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get recurringTypeTransfer;

  /// No description provided for @meBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get meBudget;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get budgetTitle;

  /// No description provided for @budgetSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get budgetSave;

  /// No description provided for @budgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSaved;

  /// No description provided for @budgetCleared.
  ///
  /// In en, this message translates to:
  /// **'Budget removed'**
  String get budgetCleared;

  /// No description provided for @budgetLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the budget'**
  String get budgetLoadError;

  /// No description provided for @budgetOverallLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetOverallLimit;

  /// No description provided for @budgetCategoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Category limit'**
  String get budgetCategoryLimit;

  /// No description provided for @budgetTapToSet.
  ///
  /// In en, this message translates to:
  /// **'Tap to set'**
  String get budgetTapToSet;

  /// No description provided for @budgetCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get budgetCategoriesTitle;

  /// No description provided for @budgetCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: set a limit for each expense category.'**
  String get budgetCategoriesHint;

  /// No description provided for @budgetAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get budgetAddCategory;

  /// No description provided for @budgetNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No expense categories left to add'**
  String get budgetNoCategories;

  /// No description provided for @budgetUnknownCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get budgetUnknownCategory;

  /// No description provided for @budgetClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove budget?'**
  String get budgetClearTitle;

  /// No description provided for @budgetClearBody.
  ///
  /// In en, this message translates to:
  /// **'The spent bar on Home will hide until you set a budget again.'**
  String get budgetClearBody;

  /// No description provided for @budgetClearAction.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get budgetClearAction;

  /// No description provided for @budgetUsedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used this month'**
  String budgetUsedThisMonth(String percent);

  /// No description provided for @budgetSeeSpending.
  ///
  /// In en, this message translates to:
  /// **'See spending'**
  String get budgetSeeSpending;

  /// No description provided for @budgetCategoryUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String budgetCategoryUsed(String percent);

  /// No description provided for @budgetCategoryLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetCategoryLeft(String amount);

  /// No description provided for @budgetCategoryOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetCategoryOver(String amount);

  /// No description provided for @budgetCategoryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the {name} limit'**
  String budgetCategoryRemove(String name);

  /// No description provided for @budgetThresholdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert thresholds'**
  String get budgetThresholdsTitle;

  /// No description provided for @budgetThresholdsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me as I near my budget'**
  String get budgetThresholdsSheetTitle;

  /// No description provided for @budgetThresholdsDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Default is {levels}.'**
  String budgetThresholdsDefaultHint(String levels);

  /// No description provided for @budgetScopeDefault.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get budgetScopeDefault;

  /// No description provided for @budgetScopeMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get budgetScopeMonth;

  /// No description provided for @budgetScopeMonthHint.
  ///
  /// In en, this message translates to:
  /// **'Using the default limit. Saving creates an override for this month only.'**
  String get budgetScopeMonthHint;

  /// No description provided for @budgetScopeMonthOverrideHint.
  ///
  /// In en, this message translates to:
  /// **'This month has its own limit, not the default.'**
  String get budgetScopeMonthOverrideHint;

  /// No description provided for @budgetClearMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this month’s override?'**
  String get budgetClearMonthTitle;

  /// No description provided for @budgetClearMonthBody.
  ///
  /// In en, this message translates to:
  /// **'This month will use the default limit again (if one is set).'**
  String get budgetClearMonthBody;

  /// No description provided for @budgetClearMonthAction.
  ///
  /// In en, this message translates to:
  /// **'Remove month override'**
  String get budgetClearMonthAction;

  /// No description provided for @budgetMonthCleared.
  ///
  /// In en, this message translates to:
  /// **'Month override removed'**
  String get budgetMonthCleared;

  /// No description provided for @meFiscal.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get meFiscal;

  /// No description provided for @meFiscalDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String meFiscalDay(int day);

  /// No description provided for @meGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get meGoals;

  /// No description provided for @meTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get meTheme;

  /// No description provided for @meFestiveDecor.
  ///
  /// In en, this message translates to:
  /// **'Holiday decorations'**
  String get meFestiveDecor;

  /// No description provided for @meThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get meThemeLight;

  /// No description provided for @meThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get meThemeDark;

  /// No description provided for @meThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get meThemeSystem;

  /// No description provided for @meLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get meLanguage;

  /// No description provided for @meNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get meNotifications;

  /// No description provided for @meSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get meSecurity;

  /// No description provided for @meSecurityValueBiometric.
  ///
  /// In en, this message translates to:
  /// **'PIN · biometrics'**
  String get meSecurityValueBiometric;

  /// No description provided for @meSecurityValuePin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get meSecurityValuePin;

  /// No description provided for @meFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get meFaq;

  /// No description provided for @meFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get meFeedback;

  /// No description provided for @meSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get meSoon;

  /// No description provided for @meLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get meLogout;

  /// No description provided for @meLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of this device?'**
  String get meLogoutTitle;

  /// No description provided for @meLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays in your account.'**
  String get meLogoutBody;

  /// No description provided for @meProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get meProfileTitle;

  /// No description provided for @meProfileName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get meProfileName;

  /// No description provided for @meProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get meProfileEmail;

  /// No description provided for @meChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get meChange;

  /// No description provided for @meSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get meSave;

  /// No description provided for @meSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get meSaved;

  /// No description provided for @meSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get meSaveError;

  /// No description provided for @meConflict.
  ///
  /// In en, this message translates to:
  /// **'This changed on another device. Reload and try again.'**
  String get meConflict;

  /// No description provided for @meAvatarSemantics.
  ///
  /// In en, this message translates to:
  /// **'Profile picture, initial {letter}'**
  String meAvatarSemantics(String letter);

  /// No description provided for @meSecUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get meSecUnlock;

  /// No description provided for @meSecPin.
  ///
  /// In en, this message translates to:
  /// **'PIN lock'**
  String get meSecPin;

  /// No description provided for @meSecPinSub.
  ///
  /// In en, this message translates to:
  /// **'When you reopen Freeva'**
  String get meSecPinSub;

  /// No description provided for @meSecBiometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get meSecBiometric;

  /// No description provided for @meSecChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get meSecChangePin;

  /// No description provided for @meSecLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get meSecLogin;

  /// No description provided for @meSecSessions.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get meSecSessions;

  /// No description provided for @meSecChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get meSecChangePassword;

  /// No description provided for @meSessionThis.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get meSessionThis;

  /// No description provided for @meSessionInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get meSessionInUse;

  /// No description provided for @meSessionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get meSessionUnknown;

  /// No description provided for @meSessionSince.
  ///
  /// In en, this message translates to:
  /// **'Signed in {date}'**
  String meSessionSince(String date);

  /// No description provided for @meSessionActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get meSessionActiveNow;

  /// No description provided for @meSessionActiveHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}} ago'**
  String meSessionActiveHours(int count);

  /// No description provided for @meSessionActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}} ago'**
  String meSessionActiveDays(int count);

  /// No description provided for @meRevoke.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get meRevoke;

  /// No description provided for @meRevokeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Sign out {device}'**
  String meRevokeSemantics(String device);

  /// No description provided for @meRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device?'**
  String get meRevokeTitle;

  /// No description provided for @meRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'That device will need to sign in again.'**
  String get meRevokeBody;

  /// No description provided for @meRevokeOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get meRevokeOthers;

  /// No description provided for @meRevokeOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices?'**
  String get meRevokeOthersTitle;

  /// No description provided for @meRevokeOthersBody.
  ///
  /// In en, this message translates to:
  /// **'This device stays signed in.'**
  String get meRevokeOthersBody;

  /// No description provided for @meChangePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get meChangePinTitle;

  /// No description provided for @mePinCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get mePinCurrent;

  /// No description provided for @mePinNew.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get mePinNew;

  /// No description provided for @mePinRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat new PIN'**
  String get mePinRepeat;

  /// No description provided for @mePinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. After {count} misses you sign in again.'**
  String mePinWrong(int count);

  /// No description provided for @mePinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The new PINs don\'t match.'**
  String get mePinMismatch;

  /// No description provided for @mePinSame.
  ///
  /// In en, this message translates to:
  /// **'Pick a different PIN.'**
  String get mePinSame;

  /// No description provided for @mePinInvalid.
  ///
  /// In en, this message translates to:
  /// **'A PIN is 6 digits.'**
  String get mePinInvalid;

  /// No description provided for @mePinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get mePinChanged;

  /// No description provided for @meChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get meChangePasswordTitle;

  /// No description provided for @mePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get mePasswordCurrent;

  /// No description provided for @mePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get mePasswordNew;

  /// No description provided for @mePasswordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get mePasswordRepeat;

  /// No description provided for @mePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters, with letters and digits.'**
  String mePasswordHint(int count);

  /// No description provided for @mePasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t your current password.'**
  String get mePasswordWrong;

  /// No description provided for @mePasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters with letters and digits, different from the old one.'**
  String mePasswordWeak(int count);

  /// No description provided for @mePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The new passwords don\'t match.'**
  String get mePasswordMismatch;

  /// No description provided for @mePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices were signed out.'**
  String get mePasswordChanged;

  /// No description provided for @meBusyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again in {minutes} min.'**
  String meBusyRetry(int minutes);

  /// No description provided for @meNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Freeva. Check your connection.'**
  String get meNetworkError;

  /// No description provided for @meSecAlways.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get meSecAlways;

  /// No description provided for @tagsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get tagsSearch;

  /// No description provided for @tagsAdd.
  ///
  /// In en, this message translates to:
  /// **'Create tag'**
  String get tagsAdd;

  /// No description provided for @tagsName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagsName;

  /// No description provided for @tagsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get tagsRenameTitle;

  /// No description provided for @tagsRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get tagsRename;

  /// No description provided for @tagsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tagsDelete;

  /// No description provided for @tagsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String tagsDeleteTitle(String name);

  /// No description provided for @tagsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Transactions stay; only this tag comes off.'**
  String get tagsDeleteBody;

  /// No description provided for @tagsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagsEmptyTitle;

  /// No description provided for @tagsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tag transactions to group them your way.'**
  String get tagsEmptyBody;

  /// No description provided for @tagsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No tag matches'**
  String get tagsNoMatch;

  /// No description provided for @tagsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load tags'**
  String get tagsLoadError;

  /// No description provided for @tagsRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count} transactions'**
  String tagsRowSemantics(String name, int count);

  /// No description provided for @tagsMore.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String tagsMore(String name);

  /// No description provided for @fbHeading.
  ///
  /// In en, this message translates to:
  /// **'What would you like to tell Freeva?'**
  String get fbHeading;

  /// No description provided for @fbKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get fbKindBug;

  /// No description provided for @fbKindIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get fbKindIdea;

  /// No description provided for @fbKindPraise.
  ///
  /// In en, this message translates to:
  /// **'Praise'**
  String get fbKindPraise;

  /// No description provided for @fbAbout.
  ///
  /// In en, this message translates to:
  /// **'Which part?'**
  String get fbAbout;

  /// No description provided for @fbTopicRecord.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get fbTopicRecord;

  /// No description provided for @fbTopicReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get fbTopicReports;

  /// No description provided for @fbTopicWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get fbTopicWallets;

  /// No description provided for @fbTopicCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get fbTopicCategories;

  /// No description provided for @fbTopicAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get fbTopicAppearance;

  /// No description provided for @fbTopicOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get fbTopicOther;

  /// No description provided for @fbLabelBug.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get fbLabelBug;

  /// No description provided for @fbLabelIdea.
  ///
  /// In en, this message translates to:
  /// **'Your idea'**
  String get fbLabelIdea;

  /// No description provided for @fbLabelPraise.
  ///
  /// In en, this message translates to:
  /// **'What do you like?'**
  String get fbLabelPraise;

  /// No description provided for @fbCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/2000'**
  String fbCount(int count);

  /// No description provided for @fbReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to me by email'**
  String get fbReply;

  /// No description provided for @fbSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get fbSend;

  /// No description provided for @fbSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get fbSending;

  /// No description provided for @fbThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get fbThanks;

  /// No description provided for @fbThanksReply.
  ///
  /// In en, this message translates to:
  /// **'Freeva will read it and reply by email.'**
  String get fbThanksReply;

  /// No description provided for @fbThanksNoReply.
  ///
  /// In en, this message translates to:
  /// **'Freeva will read every message.'**
  String get fbThanksNoReply;

  /// No description provided for @fbDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get fbDone;

  /// No description provided for @fbError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Try again.'**
  String get fbError;

  /// No description provided for @faqSearch.
  ///
  /// In en, this message translates to:
  /// **'Search questions'**
  String get faqSearch;

  /// No description provided for @faqNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No question matches'**
  String get faqNoMatch;

  /// No description provided for @faqMissing.
  ///
  /// In en, this message translates to:
  /// **'Not finding your answer?'**
  String get faqMissing;

  /// No description provided for @faqSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback to Freeva'**
  String get faqSend;

  /// No description provided for @notifyReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifyReminders;

  /// No description provided for @notifyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notifyAlerts;

  /// No description provided for @notifyRecord.
  ///
  /// In en, this message translates to:
  /// **'Log reminder'**
  String get notifyRecord;

  /// No description provided for @notifyRecordSub.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get notifyRecordSub;

  /// No description provided for @notifyRecordAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String notifyRecordAt(String time);

  /// No description provided for @notifyTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a reminder time'**
  String get notifyTimeTitle;

  /// No description provided for @notifyTimePick.
  ///
  /// In en, this message translates to:
  /// **'Pick {time}'**
  String notifyTimePick(String time);

  /// No description provided for @notifyTimeHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get notifyTimeHour;

  /// No description provided for @notifyTimeMinute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get notifyTimeMinute;

  /// No description provided for @notifyInboxDailyLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log today'**
  String get notifyInboxDailyLogTitle;

  /// No description provided for @notifyInboxDailyLogBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t logged anything today.'**
  String get notifyInboxDailyLogBody;

  /// No description provided for @notifyDigest.
  ///
  /// In en, this message translates to:
  /// **'Spending summary'**
  String get notifyDigest;

  /// No description provided for @notifyDigestSub.
  ///
  /// In en, this message translates to:
  /// **'Every week or month'**
  String get notifyDigestSub;

  /// No description provided for @notifyBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget running out'**
  String get notifyBudget;

  /// No description provided for @notifyBudgetSub.
  ///
  /// In en, this message translates to:
  /// **'At the levels you picked'**
  String get notifyBudgetSub;

  /// No description provided for @notifyBudgetAt.
  ///
  /// In en, this message translates to:
  /// **'Alert at {levels}'**
  String notifyBudgetAt(String levels);

  /// No description provided for @notifyBudgetLevels.
  ///
  /// In en, this message translates to:
  /// **'the levels you picked'**
  String get notifyBudgetLevels;

  /// No description provided for @notifyCard.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get notifyCard;

  /// No description provided for @notifyCardSub.
  ///
  /// In en, this message translates to:
  /// **'Due soon, near the limit'**
  String get notifyCardSub;

  /// No description provided for @notifySession.
  ///
  /// In en, this message translates to:
  /// **'New device signed in'**
  String get notifySession;

  /// No description provided for @notifyRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring and bills'**
  String get notifyRecurring;

  /// No description provided for @notifyRecurringSub.
  ///
  /// In en, this message translates to:
  /// **'Before the due date and when overdue'**
  String get notifyRecurringSub;

  /// No description provided for @notifyGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal contributions'**
  String get notifyGoal;

  /// No description provided for @notifyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'When a contribution is due'**
  String get notifyGoalSub;

  /// No description provided for @notifyDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt due'**
  String get notifyDebt;

  /// No description provided for @notifyDebtSub.
  ///
  /// In en, this message translates to:
  /// **'3 days before the due date'**
  String get notifyDebtSub;

  /// No description provided for @notifyMonthReview.
  ///
  /// In en, this message translates to:
  /// **'Month review'**
  String get notifyMonthReview;

  /// No description provided for @notifyMonthReviewSub.
  ///
  /// In en, this message translates to:
  /// **'At the start of each month'**
  String get notifyMonthReviewSub;

  /// No description provided for @notifyInsight.
  ///
  /// In en, this message translates to:
  /// **'New insight'**
  String get notifyInsight;

  /// No description provided for @notifyInsightSub.
  ///
  /// In en, this message translates to:
  /// **'When a new tip is ready'**
  String get notifyInsightSub;

  /// No description provided for @notifyQuietTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifyQuietTitle;

  /// No description provided for @notifyQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Enable quiet hours'**
  String get notifyQuietHours;

  /// No description provided for @notifyQuietEdit.
  ///
  /// In en, this message translates to:
  /// **'Quiet window'**
  String get notifyQuietEdit;

  /// No description provided for @notifyQuietStart.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours start'**
  String get notifyQuietStart;

  /// No description provided for @notifyQuietEnd.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours end'**
  String get notifyQuietEnd;

  /// No description provided for @notifyQuietWindow.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String notifyQuietWindow(String start, String end);

  /// No description provided for @notifyMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notifyMarkAllRead;

  /// No description provided for @notifyInboxBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} budget reached {threshold}%'**
  String notifyInboxBudgetTitle(String month, String threshold);

  /// No description provided for @notifyInboxBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'You have used {threshold}% of that month’s budget.'**
  String notifyInboxBudgetBody(String threshold);

  /// No description provided for @notifyInboxRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring due soon'**
  String get notifyInboxRecurringTitle;

  /// No description provided for @notifyInboxRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'A recurring transaction runs on {date}.'**
  String notifyInboxRecurringBody(String date);

  /// No description provided for @notifyInboxCardDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Card payment due soon'**
  String get notifyInboxCardDueTitle;

  /// No description provided for @notifyInboxCardDueBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{A card payment is due today.} =1{A card payment is due in 1 day.} other{A card payment is due in {count} days.}}'**
  String notifyInboxCardDueBody(int count);

  /// No description provided for @notifyInboxCardHighDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'High card balance'**
  String get notifyInboxCardHighDebtTitle;

  /// No description provided for @notifyInboxCardHighDebtBody.
  ///
  /// In en, this message translates to:
  /// **'You have used {threshold}% of this card’s limit.'**
  String notifyInboxCardHighDebtBody(String threshold);

  /// No description provided for @notifyInboxCardNearLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Card near limit'**
  String get notifyInboxCardNearLimitTitle;

  /// No description provided for @notifyInboxCardNearLimitBody.
  ///
  /// In en, this message translates to:
  /// **'You have used {threshold}% of this card’s limit.'**
  String notifyInboxCardNearLimitBody(String threshold);

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authLaterLink.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get authLaterLink;

  /// No description provided for @authDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get authDone;

  /// No description provided for @authVerifySent.
  ///
  /// In en, this message translates to:
  /// **'Freeva sent a confirmation link to {email}.'**
  String authVerifySent(String email);

  /// No description provided for @authVerifyWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'A confirmed email helps you'**
  String get authVerifyWhyTitle;

  /// No description provided for @authVerifyWhyReset.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authVerifyWhyReset;

  /// No description provided for @authVerifyWhyAlert.
  ///
  /// In en, this message translates to:
  /// **'Get alerts about unusual sign-ins'**
  String get authVerifyWhyAlert;

  /// No description provided for @authVerifyWhyNotice.
  ///
  /// In en, this message translates to:
  /// **'Never miss important account notices'**
  String get authVerifyWhyNotice;

  /// No description provided for @authResendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get it?'**
  String get authResendPrompt;

  /// No description provided for @authResendLink.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get authResendLink;

  /// No description provided for @authVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Confirmation link sent again.'**
  String get authVerificationSent;

  /// No description provided for @authVerifyLater.
  ///
  /// In en, this message translates to:
  /// **'You can confirm later in Me.'**
  String get authVerifyLater;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authResetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authResetSentTitle;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, Freeva sent a reset link.'**
  String authResetSent(String email);

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToLogin;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get authConfirmNewPassword;

  /// No description provided for @authSaveAndLogin.
  ///
  /// In en, this message translates to:
  /// **'Save and sign in'**
  String get authSaveAndLogin;

  /// No description provided for @authSocialSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get authSocialSoon;

  /// No description provided for @authSocialEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has a Freeva account. Sign in with your email and password.'**
  String get authSocialEmailInUse;

  /// No description provided for @authSocialNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No Freeva account for this sign-in yet. Tap the same button again to create one.'**
  String get authSocialNoAccount;

  /// No description provided for @passwordWeak.
  ///
  /// In en, this message translates to:
  /// **'Not enough yet'**
  String get passwordWeak;

  /// No description provided for @passwordGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordGood;

  /// No description provided for @passwordStrong.
  ///
  /// In en, this message translates to:
  /// **'Very strong'**
  String get passwordStrong;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String passwordRuleLength(int count);

  /// No description provided for @passwordRuleLetterDigit.
  ///
  /// In en, this message translates to:
  /// **'Letters and numbers'**
  String get passwordRuleLetterDigit;

  /// No description provided for @passwordRuleSymbol.
  ///
  /// In en, this message translates to:
  /// **'Add a symbol like ! @ # to be stronger'**
  String get passwordRuleSymbol;

  /// No description provided for @passwordRuleMatch.
  ///
  /// In en, this message translates to:
  /// **'Both passwords match'**
  String get passwordRuleMatch;

  /// No description provided for @passwordRuleMet.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get passwordRuleMet;

  /// No description provided for @passwordRuleNotMet.
  ///
  /// In en, this message translates to:
  /// **'not yet'**
  String get passwordRuleNotMet;

  /// No description provided for @consentLabel.
  ///
  /// In en, this message translates to:
  /// **'Agree to the terms'**
  String get consentLabel;

  /// No description provided for @consentPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to Freeva’s '**
  String get consentPrefix;

  /// No description provided for @consentTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get consentTerms;

  /// No description provided for @consentAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get consentAnd;

  /// No description provided for @consentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get consentPrivacy;

  /// No description provided for @consentSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get consentSuffix;

  /// No description provided for @authPinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get authPinSetupTitle;

  /// No description provided for @authPinSetupSub.
  ///
  /// In en, this message translates to:
  /// **'6 digits to unlock Freeva on this device.'**
  String get authPinSetupSub;

  /// No description provided for @authPinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat your PIN'**
  String get authPinConfirmTitle;

  /// No description provided for @authPinConfirmSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits again to be sure.'**
  String get authPinConfirmSub;

  /// No description provided for @authPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs didn’t match. Let’s start again.'**
  String get authPinMismatch;

  /// No description provided for @authConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get authConfirm;

  /// No description provided for @authBiometricTitleFace.
  ///
  /// In en, this message translates to:
  /// **'Set up Face ID'**
  String get authBiometricTitleFace;

  /// No description provided for @authBiometricSubFace.
  ///
  /// In en, this message translates to:
  /// **'Unlock Freeva faster with Face ID'**
  String get authBiometricSubFace;

  /// No description provided for @authBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock faster'**
  String get authBiometricTitle;

  /// No description provided for @authBiometricSub.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face instead of typing the PIN.'**
  String get authBiometricSub;

  /// No description provided for @authBiometricSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get authBiometricSetup;

  /// No description provided for @authLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get authLockTitle;

  /// No description provided for @authLockWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLockWelcome;

  /// No description provided for @authForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get authForgotPin;

  /// No description provided for @authForgotPinMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ll sign in again with your email and password.'**
  String get authForgotPinMessage;

  /// No description provided for @authForgotPinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get authForgotPinConfirm;

  /// No description provided for @pinOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in faster?'**
  String get pinOfferTitle;

  /// No description provided for @pinOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Use a PIN, your face or fingerprint instead of typing your password next time.'**
  String get pinOfferBody;

  /// No description provided for @authCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get authCancel;

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String pinDigitsEntered(int count, int total);

  /// No description provided for @meSecPinSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get meSecPinSetTitle;

  /// No description provided for @meSecPinNone.
  ///
  /// In en, this message translates to:
  /// **'No PIN'**
  String get meSecPinNone;

  /// No description provided for @authUseFaceId.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID'**
  String get authUseFaceId;

  /// No description provided for @meSecPinSetDone.
  ///
  /// In en, this message translates to:
  /// **'PIN set'**
  String get meSecPinSetDone;

  /// No description provided for @welcomeTitleLine1.
  ///
  /// In en, this message translates to:
  /// **'Money, made clear.'**
  String get welcomeTitleLine1;

  /// No description provided for @welcomeTitleLine2.
  ///
  /// In en, this message translates to:
  /// **'Life, made light.'**
  String get welcomeTitleLine2;

  /// No description provided for @welcomeSub.
  ///
  /// In en, this message translates to:
  /// **'Log spending in seconds, every day.'**
  String get welcomeSub;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// No description provided for @welcomeSampleBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get welcomeSampleBalance;

  /// No description provided for @welcomeSampleFood.
  ///
  /// In en, this message translates to:
  /// **'Pho lunch'**
  String get welcomeSampleFood;

  /// No description provided for @welcomeSampleSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get welcomeSampleSalary;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Freeva account'**
  String get signUpTitle;

  /// No description provided for @signUpSub.
  ///
  /// In en, this message translates to:
  /// **'Start managing your money wisely with Freeva.'**
  String get signUpSub;

  /// No description provided for @authContinueEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get authContinueEmail;

  /// No description provided for @signUpTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the '**
  String get signUpTermsPrefix;

  /// No description provided for @signUpTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get signUpTermsLink;

  /// No description provided for @signUpTermsSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get signUpTermsSuffix;

  /// No description provided for @onbProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String onbProgress(int current, int total);

  /// No description provided for @onbGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like Freeva to help with?'**
  String get onbGoalsTitle;

  /// No description provided for @onbGoalsIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more.'**
  String get onbGoalsIntro;

  /// No description provided for @onbGoalTrack.
  ///
  /// In en, this message translates to:
  /// **'Spending and budget'**
  String get onbGoalTrack;

  /// No description provided for @onbGoalSave.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get onbGoalSave;

  /// No description provided for @onbGoalDebt.
  ///
  /// In en, this message translates to:
  /// **'Paying off debt'**
  String get onbGoalDebt;

  /// No description provided for @onbGoalAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets and investing'**
  String get onbGoalAssets;

  /// No description provided for @onbSetupLater.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onbSetupLater;

  /// No description provided for @onbBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your currency and monthly budget'**
  String get onbBudgetTitle;

  /// No description provided for @onbBudgetMillion.
  ///
  /// In en, this message translates to:
  /// **'{amount}M'**
  String onbBudgetMillion(String amount);

  /// No description provided for @incomeBandUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {amount} million'**
  String incomeBandUnder(String amount);

  /// No description provided for @incomeBandBetween.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} million'**
  String incomeBandBetween(String from, String to);

  /// No description provided for @incomeBandOver.
  ///
  /// In en, this message translates to:
  /// **'Over {amount} million'**
  String incomeBandOver(String amount);

  /// No description provided for @incomeBandUnderAmount.
  ///
  /// In en, this message translates to:
  /// **'Under {amount}'**
  String incomeBandUnderAmount(String amount);

  /// No description provided for @incomeBandOverAmount.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String incomeBandOverAmount(String amount);

  /// No description provided for @incomeBandRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} {symbol}'**
  String incomeBandRange(String from, String to, String symbol);

  /// No description provided for @incomeBandNone.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get incomeBandNone;

  /// No description provided for @onbDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money journey starts here!'**
  String get onbDoneTitle;

  /// No description provided for @onbDoneSub.
  ///
  /// In en, this message translates to:
  /// **'Freeva is ready to walk with you as you manage money wisely and reach your money goals.'**
  String get onbDoneSub;

  /// No description provided for @onbDoneStart.
  ///
  /// In en, this message translates to:
  /// **'Explore Freeva'**
  String get onbDoneStart;

  /// No description provided for @dailyLogAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind you to log spending each evening'**
  String get dailyLogAskTitle;

  /// No description provided for @dailyLogAskTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get dailyLogAskTime;

  /// No description provided for @dailyLogAskOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get dailyLogAskOn;

  /// No description provided for @meIncome.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get meIncome;

  /// No description provided for @meIncomeNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get meIncomeNone;

  /// No description provided for @meIncomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again later.'**
  String get meIncomeFailed;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s get started'**
  String get checklistTitle;

  /// No description provided for @checklistWallet.
  ///
  /// In en, this message translates to:
  /// **'Add your wallets'**
  String get checklistWallet;

  /// No description provided for @checklistAddWallet.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get checklistAddWallet;

  /// No description provided for @checklistExpense.
  ///
  /// In en, this message translates to:
  /// **'Record your first expense'**
  String get checklistExpense;

  /// No description provided for @checklistRecordNow.
  ///
  /// In en, this message translates to:
  /// **'Record now'**
  String get checklistRecordNow;

  /// No description provided for @checklistPin.
  ///
  /// In en, this message translates to:
  /// **'Lock the app with a PIN'**
  String get checklistPin;

  /// No description provided for @checklistLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get checklistLater;

  /// No description provided for @checklistDebt.
  ///
  /// In en, this message translates to:
  /// **'Record debts you have'**
  String get checklistDebt;

  /// No description provided for @checklistAssets.
  ///
  /// In en, this message translates to:
  /// **'Add assets you own'**
  String get checklistAssets;

  /// No description provided for @checklistBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly budget'**
  String get checklistBudget;

  /// No description provided for @checklistGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a saving goal'**
  String get checklistGoal;

  /// No description provided for @checklistNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get checklistNone;

  /// No description provided for @checklistHide.
  ///
  /// In en, this message translates to:
  /// **'Hide this card'**
  String get checklistHide;

  /// No description provided for @nextStepProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String nextStepProgress(int done, int total);

  /// No description provided for @nextStepWallet.
  ///
  /// In en, this message translates to:
  /// **'Add a wallet to see your balance'**
  String get nextStepWallet;

  /// No description provided for @nextStepExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'This morning’s coffee, for example.'**
  String get nextStepExpenseHint;

  /// No description provided for @nextStepPinHint.
  ///
  /// In en, this message translates to:
  /// **'Only you can open Freeva.'**
  String get nextStepPinHint;

  /// No description provided for @nextStepBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get nextStepBudgetSet;

  /// No description provided for @nextStepGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get nextStepGoalSet;

  /// No description provided for @nextStepAssetsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get nextStepAssetsAdd;

  /// No description provided for @nextStepPinSet.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get nextStepPinSet;

  /// No description provided for @nextStepAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get nextStepAll;

  /// No description provided for @authLockGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String authLockGreeting(String name);

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncBannerBoth.
  ///
  /// In en, this message translates to:
  /// **'{attention} changes need you · {waiting} more waiting to send'**
  String syncBannerBoth(int attention, int waiting);

  /// No description provided for @syncBannerAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} changes need you'**
  String syncBannerAttention(int count);

  /// No description provided for @syncBannerWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} changes waiting to send'**
  String syncBannerWaiting(int count);

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get syncOffline;

  /// No description provided for @syncUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send yet'**
  String get syncUnavailable;

  /// No description provided for @syncUnavailableSub.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get syncUnavailableSub;

  /// No description provided for @syncWaitingCard.
  ///
  /// In en, this message translates to:
  /// **'Changes are waiting to send'**
  String get syncWaitingCard;

  /// No description provided for @syncLastTime.
  ///
  /// In en, this message translates to:
  /// **'Last {when}'**
  String syncLastTime(String when);

  /// No description provided for @syncLastNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncLastNever;

  /// No description provided for @syncToday.
  ///
  /// In en, this message translates to:
  /// **'today {time}'**
  String syncToday(String time);

  /// No description provided for @syncOnDay.
  ///
  /// In en, this message translates to:
  /// **'{date} {time}'**
  String syncOnDay(String date, String time);

  /// No description provided for @syncRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncRetry;

  /// No description provided for @syncEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get syncEditAction;

  /// No description provided for @syncSending.
  ///
  /// In en, this message translates to:
  /// **'Sending {count} changes'**
  String syncSending(int count);

  /// No description provided for @syncSendingSub.
  ///
  /// In en, this message translates to:
  /// **'You can keep using the app'**
  String get syncSendingSub;

  /// No description provided for @syncAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced'**
  String get syncAllDone;

  /// No description provided for @syncSectionAttention.
  ///
  /// In en, this message translates to:
  /// **'NEEDS YOU · {count}'**
  String syncSectionAttention(int count);

  /// No description provided for @syncSectionWaiting.
  ///
  /// In en, this message translates to:
  /// **'WAITING TO SEND · {count}'**
  String syncSectionWaiting(int count);

  /// No description provided for @syncSectionHolding.
  ///
  /// In en, this message translates to:
  /// **'KEPT ON THIS DEVICE · {count}'**
  String syncSectionHolding(int count);

  /// No description provided for @syncActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get syncActionAdd;

  /// No description provided for @syncActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get syncActionEdit;

  /// No description provided for @syncActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get syncActionDelete;

  /// No description provided for @syncActionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get syncActionRestore;

  /// No description provided for @syncItemLine.
  ///
  /// In en, this message translates to:
  /// **'{action} · {detail}'**
  String syncItemLine(String action, String detail);

  /// No description provided for @syncReasonChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed on another device'**
  String get syncReasonChanged;

  /// No description provided for @syncReasonWallet.
  ///
  /// In en, this message translates to:
  /// **'The wallet was removed'**
  String get syncReasonWallet;

  /// No description provided for @syncReasonMissing.
  ///
  /// In en, this message translates to:
  /// **'The transaction was removed elsewhere'**
  String get syncReasonMissing;

  /// No description provided for @syncReasonInvalid.
  ///
  /// In en, this message translates to:
  /// **'The details are no longer valid'**
  String get syncReasonInvalid;

  /// No description provided for @syncReasonCategoryKind.
  ///
  /// In en, this message translates to:
  /// **'The category does not fit the transaction type'**
  String get syncReasonCategoryKind;

  /// No description provided for @transactionCategoryKind.
  ///
  /// In en, this message translates to:
  /// **'This category is not used for the chosen transaction type. Pick another category.'**
  String get transactionCategoryKind;

  /// No description provided for @syncReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send · Try again later'**
  String get syncReasonOther;

  /// No description provided for @syncFooter.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device until it is sent.'**
  String get syncFooter;

  /// No description provided for @syncUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Freeva needs an update'**
  String get syncUpdateTitle;

  /// No description provided for @syncUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'To keep syncing. Your changes are kept.'**
  String get syncUpdateBody;

  /// No description provided for @syncUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get syncUpdateAction;

  /// No description provided for @syncUpdateOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app store. Open it yourself and update Freeva.'**
  String get syncUpdateOpenError;

  /// No description provided for @syncDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this change?'**
  String get syncDiscardTitle;

  /// No description provided for @syncDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} {amount} won’t be saved.'**
  String syncDiscardMessage(String name, String amount);

  /// No description provided for @syncDiscardMessageShort.
  ///
  /// In en, this message translates to:
  /// **'{name} won’t be saved.'**
  String syncDiscardMessageShort(String name);

  /// No description provided for @syncDiscardKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get syncDiscardKeep;

  /// No description provided for @syncDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscardConfirm;

  /// No description provided for @syncDiscardSemantics.
  ///
  /// In en, this message translates to:
  /// **'Discard change {name}'**
  String syncDiscardSemantics(String name);

  /// No description provided for @syncChipReview.
  ///
  /// In en, this message translates to:
  /// **'Needs a look'**
  String get syncChipReview;

  /// No description provided for @syncChipWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncChipWaiting;

  /// No description provided for @syncViewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get syncViewAction;

  /// No description provided for @syncCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which to keep'**
  String get syncCompareTitle;

  /// No description provided for @syncCompareIntroA.
  ///
  /// In en, this message translates to:
  /// **'{name} was just changed on another device. The differences are '**
  String syncCompareIntroA(String name);

  /// No description provided for @syncCompareIntroB.
  ///
  /// In en, this message translates to:
  /// **'highlighted'**
  String get syncCompareIntroB;

  /// No description provided for @syncCompareIntroC.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get syncCompareIntroC;

  /// No description provided for @syncCompareMine.
  ///
  /// In en, this message translates to:
  /// **'This device’s version'**
  String get syncCompareMine;

  /// No description provided for @syncCompareMineWhen.
  ///
  /// In en, this message translates to:
  /// **'You changed it {when}'**
  String syncCompareMineWhen(String when);

  /// No description provided for @syncCompareSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved version'**
  String get syncCompareSaved;

  /// No description provided for @syncCompareSavedWhen.
  ///
  /// In en, this message translates to:
  /// **'Changed elsewhere {when}'**
  String syncCompareSavedWhen(String when);

  /// No description provided for @syncCompareSavedNoTime.
  ///
  /// In en, this message translates to:
  /// **'Saved on the server'**
  String get syncCompareSavedNoTime;

  /// No description provided for @syncCompareDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get syncCompareDeleted;

  /// No description provided for @syncFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get syncFieldAmount;

  /// No description provided for @syncFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get syncFieldCategory;

  /// No description provided for @syncFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get syncFieldNotes;

  /// No description provided for @syncFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get syncFieldDate;

  /// No description provided for @syncFieldMerchant.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get syncFieldMerchant;

  /// No description provided for @syncKeepSaved.
  ///
  /// In en, this message translates to:
  /// **'Keep the saved version'**
  String get syncKeepSaved;

  /// No description provided for @syncKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep this device’s version'**
  String get syncKeepMine;

  /// No description provided for @syncDupTitle.
  ///
  /// In en, this message translates to:
  /// **'You may have recorded this already'**
  String get syncDupTitle;

  /// No description provided for @syncDupSub.
  ///
  /// In en, this message translates to:
  /// **'These two look the same.'**
  String get syncDupSub;

  /// No description provided for @syncDupJust.
  ///
  /// In en, this message translates to:
  /// **'JUST RECORDED'**
  String get syncDupJust;

  /// No description provided for @syncDupExisting.
  ///
  /// In en, this message translates to:
  /// **'ALREADY THERE'**
  String get syncDupExisting;

  /// No description provided for @syncDupKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get syncDupKeepBoth;

  /// No description provided for @syncDupDeleteNew.
  ///
  /// In en, this message translates to:
  /// **'Delete the new one'**
  String get syncDupDeleteNew;

  /// No description provided for @syncBannerOthersWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} other changes waiting to send'**
  String syncBannerOthersWaiting(Object count);

  /// No description provided for @syncLastToday.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time} today'**
  String syncLastToday(Object time);

  /// No description provided for @syncSectionSending.
  ///
  /// In en, this message translates to:
  /// **'SENDING'**
  String get syncSectionSending;

  /// No description provided for @reportBarGeneralSuffix.
  ///
  /// In en, this message translates to:
  /// **'(general)'**
  String get reportBarGeneralSuffix;

  /// No description provided for @reportEmptyTitleMonth.
  ///
  /// In en, this message translates to:
  /// **'No data for month {month} yet'**
  String reportEmptyTitleMonth(Object month);

  /// No description provided for @meLegal.
  ///
  /// In en, this message translates to:
  /// **'Terms and policies'**
  String get meLegal;

  /// No description provided for @meNotifyOnCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String meNotifyOnCount(Object count);

  /// No description provided for @meProfileVerifiedWord.
  ///
  /// In en, this message translates to:
  /// **'verified'**
  String get meProfileVerifiedWord;

  /// No description provided for @meProfileEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email · not verified'**
  String get meProfileEmailUnverified;

  /// No description provided for @meEmailSendLink.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get meEmailSendLink;

  /// No description provided for @meEmailChipUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get meEmailChipUnverified;

  /// No description provided for @meEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Link sent. Check your email, then come back here.'**
  String get meEmailSent;

  /// No description provided for @meEmailSendError.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Check your connection and try again.'**
  String get meEmailSendError;

  /// No description provided for @meDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get meDeleteAccount;

  /// No description provided for @meExportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get meExportData;

  /// No description provided for @meExportError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export. Try again.'**
  String get meExportError;

  /// No description provided for @meDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get meDeleteTitle;

  /// No description provided for @meDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All your data is deleted right away and cannot be restored.'**
  String get meDeleteBody;

  /// No description provided for @meDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get meDeleteConfirm;

  /// No description provided for @meDeleteExportFirst.
  ///
  /// In en, this message translates to:
  /// **'Export your data first'**
  String get meDeleteExportFirst;

  /// No description provided for @meDeletePasswordAsk.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to delete the account'**
  String get meDeletePasswordAsk;

  /// No description provided for @authAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get authAccountDeleted;

  /// No description provided for @meDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Your data is untouched.'**
  String get meDeleteError;

  /// No description provided for @meConfirmPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue'**
  String get meConfirmPasswordTitle;

  /// No description provided for @meChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get meChangeAvatar;

  /// No description provided for @meAvatarCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get meAvatarCamera;

  /// No description provided for @meAvatarPick.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get meAvatarPick;

  /// No description provided for @meAvatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get meAvatarRemove;

  /// No description provided for @meAvatarSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get meAvatarSaved;

  /// No description provided for @meAvatarRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get meAvatarRemoved;

  /// No description provided for @meAvatarUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That picture can\'t be read. Try another one.'**
  String get meAvatarUnreadable;

  /// No description provided for @meAvatarError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your photo. Try again later.'**
  String get meAvatarError;

  /// No description provided for @meSecurityValueFaceId.
  ///
  /// In en, this message translates to:
  /// **'PIN · Face ID'**
  String get meSecurityValueFaceId;

  /// No description provided for @meSecFaceId.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID'**
  String get meSecFaceId;

  /// No description provided for @notifySessionSubAlways.
  ///
  /// In en, this message translates to:
  /// **'Always on so you can check'**
  String get notifySessionSubAlways;

  /// No description provided for @faqRecordQ.
  ///
  /// In en, this message translates to:
  /// **'How do I record an expense?'**
  String get faqRecordQ;

  /// No description provided for @faqRecordA.
  ///
  /// In en, this message translates to:
  /// **'Tap + in the middle of the bottom bar, enter the amount, pick a category and save. Wallet and date reuse your last choice.'**
  String get faqRecordA;

  /// No description provided for @faqTransferQ.
  ///
  /// In en, this message translates to:
  /// **'Moving money between two wallets?'**
  String get faqTransferQ;

  /// No description provided for @faqTransferA.
  ///
  /// In en, this message translates to:
  /// **'Tap +, choose Transfer, pick the from and to wallets and enter the amount. Both balances update together.'**
  String get faqTransferA;

  /// No description provided for @faqDeletedQ.
  ///
  /// In en, this message translates to:
  /// **'Deleted a transaction by mistake?'**
  String get faqDeletedQ;

  /// No description provided for @faqDeletedA.
  ///
  /// In en, this message translates to:
  /// **'Tap Undo right after deleting. Later you can still restore it from Deleted in Transactions.'**
  String get faqDeletedA;

  /// No description provided for @faqMonthQ.
  ///
  /// In en, this message translates to:
  /// **'What is a financial month?'**
  String get faqMonthQ;

  /// No description provided for @faqMonthA.
  ///
  /// In en, this message translates to:
  /// **'It\'s the period your monthly totals cover. If you\'re paid on the 5th, set Month starts on day 5 in Me so the numbers match.'**
  String get faqMonthA;

  /// No description provided for @faqLockAppQ.
  ///
  /// In en, this message translates to:
  /// **'Locking the app with PIN or Face ID'**
  String get faqLockAppQ;

  /// No description provided for @faqLockAppA.
  ///
  /// In en, this message translates to:
  /// **'Go to Me, Security to set a PIN. With a PIN you can turn on Face ID. Without a PIN the app doesn\'t lock.'**
  String get faqLockAppA;

  /// No description provided for @faqSafeQ.
  ///
  /// In en, this message translates to:
  /// **'Is my data safe?'**
  String get faqSafeQ;

  /// No description provided for @faqSafeA.
  ///
  /// In en, this message translates to:
  /// **'Your data lives in your Freeva account, so changing phones doesn\'t lose it. Lock the app with a PIN so others can\'t see it.'**
  String get faqSafeA;

  /// No description provided for @homeOfflineHeading.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get homeOfflineHeading;

  /// No description provided for @homeOfflineDetail.
  ///
  /// In en, this message translates to:
  /// **'Figures as of {time}. You can still record spending.'**
  String homeOfflineDetail(Object time);

  /// No description provided for @offlineNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get offlineNoticeTitle;

  /// No description provided for @offlineNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'You can still record transactions. Freeva will send them when you\'re back online.'**
  String get offlineNoticeBody;

  /// No description provided for @offlinePendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to send} other{{count} changes waiting to send}}'**
  String offlinePendingCount(int count);

  /// No description provided for @homeCreditUsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get homeCreditUsedLabel;

  /// No description provided for @homeCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {limit}'**
  String homeCreditLimit(Object limit);

  /// No description provided for @homeOtherCurrencyMeta.
  ///
  /// In en, this message translates to:
  /// **'{currency} · {count} wallets'**
  String homeOtherCurrencyMeta(Object currency, Object count);

  /// No description provided for @homeTotalBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get homeTotalBalanceLabel;

  /// No description provided for @authResetVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified {email}'**
  String authResetVerified(Object email);

  /// No description provided for @currencyNameVnd.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese dong'**
  String get currencyNameVnd;

  /// No description provided for @currencyNameUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get currencyNameUsd;

  /// No description provided for @currencyNameEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyNameEur;

  /// No description provided for @currencyNameJpy.
  ///
  /// In en, this message translates to:
  /// **'Japanese yen'**
  String get currencyNameJpy;

  /// No description provided for @currencyNameKrw.
  ///
  /// In en, this message translates to:
  /// **'South Korean won'**
  String get currencyNameKrw;

  /// No description provided for @currencyNameCny.
  ///
  /// In en, this message translates to:
  /// **'Chinese yuan'**
  String get currencyNameCny;

  /// No description provided for @currencyNameSgd.
  ///
  /// In en, this message translates to:
  /// **'Singapore dollar'**
  String get currencyNameSgd;

  /// No description provided for @currencyNameThb.
  ///
  /// In en, this message translates to:
  /// **'Thai baht'**
  String get currencyNameThb;

  /// No description provided for @currencyNameAud.
  ///
  /// In en, this message translates to:
  /// **'Australian dollar'**
  String get currencyNameAud;

  /// No description provided for @currencyNameGbp.
  ///
  /// In en, this message translates to:
  /// **'British pound'**
  String get currencyNameGbp;

  /// No description provided for @currencyNameChf.
  ///
  /// In en, this message translates to:
  /// **'Swiss franc'**
  String get currencyNameChf;

  /// No description provided for @currencyNameCad.
  ///
  /// In en, this message translates to:
  /// **'Canadian dollar'**
  String get currencyNameCad;

  /// No description provided for @currencyNameHkd.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong dollar'**
  String get currencyNameHkd;

  /// No description provided for @currencyNameInr.
  ///
  /// In en, this message translates to:
  /// **'Indian rupee'**
  String get currencyNameInr;

  /// No description provided for @currencyNameSek.
  ///
  /// In en, this message translates to:
  /// **'Swedish krona'**
  String get currencyNameSek;

  /// No description provided for @currencyNameMxn.
  ///
  /// In en, this message translates to:
  /// **'Mexican peso'**
  String get currencyNameMxn;

  /// No description provided for @currencyNameNzd.
  ///
  /// In en, this message translates to:
  /// **'New Zealand dollar'**
  String get currencyNameNzd;

  /// No description provided for @currencyNameNok.
  ///
  /// In en, this message translates to:
  /// **'Norwegian krone'**
  String get currencyNameNok;

  /// No description provided for @currencyNameTwd.
  ///
  /// In en, this message translates to:
  /// **'Taiwan dollar'**
  String get currencyNameTwd;

  /// No description provided for @currencyNameBrl.
  ///
  /// In en, this message translates to:
  /// **'Brazilian real'**
  String get currencyNameBrl;

  /// No description provided for @currencyNameZar.
  ///
  /// In en, this message translates to:
  /// **'South African rand'**
  String get currencyNameZar;

  /// No description provided for @currencyNamePln.
  ///
  /// In en, this message translates to:
  /// **'Polish złoty'**
  String get currencyNamePln;

  /// No description provided for @currencyCodeName.
  ///
  /// In en, this message translates to:
  /// **'{code} · {name}'**
  String currencyCodeName(Object code, Object name);

  /// No description provided for @tagsViewTransactions.
  ///
  /// In en, this message translates to:
  /// **'View transactions'**
  String get tagsViewTransactions;

  /// No description provided for @homeDisplayCurrencyAction.
  ///
  /// In en, this message translates to:
  /// **'Show totals in {currency}'**
  String homeDisplayCurrencyAction(String currency);

  /// No description provided for @homeDisplayCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Show totals in'**
  String get homeDisplayCurrencyTitle;

  /// No description provided for @homeUnconvertedMissing.
  ///
  /// In en, this message translates to:
  /// **'{currency}: no rate yet, tap to add'**
  String homeUnconvertedMissing(String currency);

  /// No description provided for @homeUnconvertedFractional.
  ///
  /// In en, this message translates to:
  /// **'{currency}: rate doesn\'t convert evenly, tap to edit'**
  String homeUnconvertedFractional(String currency);

  /// No description provided for @homeRateInputLabel.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = ? {to}'**
  String homeRateInputLabel(String from, String to);

  /// No description provided for @homeRateSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check the rate and try again.'**
  String get homeRateSaveFailed;

  /// No description provided for @convertedRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get convertedRowTitle;

  /// No description provided for @convertedAmount.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}'**
  String convertedAmount(String amount);

  /// No description provided for @convertedRateLine.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = {rate} {to} · rate you entered at {time}'**
  String convertedRateLine(String from, String rate, String to, String time);

  /// No description provided for @goalsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalsAdd;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a goal and Freeva works out how much to save each month.'**
  String get goalsEmptyBody;

  /// No description provided for @goalsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalsCreate;

  /// No description provided for @goalsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get goalsSaved;

  /// No description provided for @goalsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsCountLabel;

  /// No description provided for @goalsNeededMonth.
  ///
  /// In en, this message translates to:
  /// **'Needed this month'**
  String get goalsNeededMonth;

  /// No description provided for @goalsOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get goalsOverdue;

  /// No description provided for @goalsReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get goalsReached;

  /// No description provided for @goalsArchivedLink.
  ///
  /// In en, this message translates to:
  /// **'Archived goals'**
  String get goalsArchivedLink;

  /// No description provided for @goalsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load goals'**
  String get goalsLoadError;

  /// No description provided for @goalsNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsNew;

  /// No description provided for @goalsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalsEdit;

  /// No description provided for @goalsFor.
  ///
  /// In en, this message translates to:
  /// **'Saving for'**
  String get goalsFor;

  /// No description provided for @goalKindEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get goalKindEmergency;

  /// No description provided for @goalKindHome.
  ///
  /// In en, this message translates to:
  /// **'Buy a home'**
  String get goalKindHome;

  /// No description provided for @goalKindCar.
  ///
  /// In en, this message translates to:
  /// **'Buy a car'**
  String get goalKindCar;

  /// No description provided for @goalKindTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get goalKindTravel;

  /// No description provided for @goalKindEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get goalKindEducation;

  /// No description provided for @goalKindWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get goalKindWedding;

  /// No description provided for @goalKindRetirement.
  ///
  /// In en, this message translates to:
  /// **'Retirement'**
  String get goalKindRetirement;

  /// No description provided for @goalKindChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get goalKindChildren;

  /// No description provided for @goalKindBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get goalKindBusiness;

  /// No description provided for @goalKindHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get goalKindHealth;

  /// No description provided for @goalKindCustom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get goalKindCustom;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalName;

  /// No description provided for @goalNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the goal a name.'**
  String get goalNameMissing;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get goalTarget;

  /// No description provided for @goalTargetMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the target amount.'**
  String get goalTargetMissing;

  /// No description provided for @goalCurrent.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get goalCurrent;

  /// No description provided for @goalDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get goalDate;

  /// No description provided for @goalDateNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get goalDateNone;

  /// No description provided for @goalDateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get goalDateClear;

  /// No description provided for @goalWallet.
  ///
  /// In en, this message translates to:
  /// **'Kept in'**
  String get goalWallet;

  /// No description provided for @goalWalletMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick the wallet that holds the money.'**
  String get goalWalletMissing;

  /// No description provided for @goalWalletValue.
  ///
  /// In en, this message translates to:
  /// **'{name} · {amount} left'**
  String goalWalletValue(String name, String amount);

  /// No description provided for @goalNeedLine.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} a month.'**
  String goalNeedLine(String amount);

  /// No description provided for @goalNeedLineShare.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} a month, about {percent}% of your income.'**
  String goalNeedLineShare(String amount, String percent);

  /// No description provided for @goalHave.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get goalHave;

  /// No description provided for @goalOf.
  ///
  /// In en, this message translates to:
  /// **'/ {amount}'**
  String goalOf(String amount);

  /// No description provided for @goalProgressLine.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {amount} to go'**
  String goalProgressLine(String percent, String amount);

  /// No description provided for @goalProgressDone.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · reached'**
  String goalProgressDone(String percent);

  /// No description provided for @goalNeedPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Needed a month'**
  String get goalNeedPerMonth;

  /// No description provided for @goalLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get goalLeft;

  /// No description provided for @goalMonths.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String goalMonths(int count);

  /// No description provided for @goalLineActive.
  ///
  /// In en, this message translates to:
  /// **'{months} months left · save {amount} a month'**
  String goalLineActive(int months, String amount);

  /// No description provided for @goalLineNoDate.
  ///
  /// In en, this message translates to:
  /// **'No target date'**
  String get goalLineNoDate;

  /// No description provided for @goalLineOverdue.
  ///
  /// In en, this message translates to:
  /// **'Due {date} has passed · {amount} to go'**
  String goalLineOverdue(String date, String amount);

  /// No description provided for @goalLineReached.
  ///
  /// In en, this message translates to:
  /// **'Reached on {date}'**
  String goalLineReached(String date);

  /// No description provided for @goalContribute.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get goalContribute;

  /// No description provided for @goalWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get goalWithdraw;

  /// No description provided for @goalHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get goalHistory;

  /// No description provided for @goalHistoryContribute.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get goalHistoryContribute;

  /// No description provided for @goalHistoryContributeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Added from another wallet'**
  String get goalHistoryContributeTransfer;

  /// No description provided for @goalHistoryWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get goalHistoryWithdraw;

  /// No description provided for @goalHistoryWithdrawTransfer.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn to another wallet'**
  String get goalHistoryWithdrawTransfer;

  /// No description provided for @goalHistoryAdjust.
  ///
  /// In en, this message translates to:
  /// **'Saved amount corrected'**
  String get goalHistoryAdjust;

  /// No description provided for @goalHistoryStays.
  ///
  /// In en, this message translates to:
  /// **'{date} · money was already in the wallet'**
  String goalHistoryStays(String date);

  /// No description provided for @goalHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet'**
  String get goalHistoryEmpty;

  /// No description provided for @goalMoveIn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get goalMoveIn;

  /// No description provided for @goalMoveOut.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get goalMoveOut;

  /// No description provided for @goalMoveTitleIn.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}'**
  String goalMoveTitleIn(String name);

  /// No description provided for @goalMoveTitleOut.
  ///
  /// In en, this message translates to:
  /// **'Withdraw from {name}'**
  String goalMoveTitleOut(String name);

  /// No description provided for @goalMoveAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get goalMoveAmount;

  /// No description provided for @goalMoveFrom.
  ///
  /// In en, this message translates to:
  /// **'Take from'**
  String get goalMoveFrom;

  /// No description provided for @goalMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get goalMoveTo;

  /// No description provided for @goalMoveStaysIn.
  ///
  /// In en, this message translates to:
  /// **'Already in {wallet}'**
  String goalMoveStaysIn(String wallet);

  /// No description provided for @goalMoveStaysOut.
  ///
  /// In en, this message translates to:
  /// **'Leave in {wallet}'**
  String goalMoveStaysOut(String wallet);

  /// No description provided for @goalMoveOnlyRecord.
  ///
  /// In en, this message translates to:
  /// **'Just record it, no money moves'**
  String get goalMoveOnlyRecord;

  /// No description provided for @goalMoveWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String goalMoveWalletLeft(String amount);

  /// No description provided for @goalMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Recorded as a wallet transfer, not as spending.'**
  String get goalMoveHint;

  /// No description provided for @goalMoveConfirmIn.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String goalMoveConfirmIn(String amount);

  /// No description provided for @goalMoveConfirmOut.
  ///
  /// In en, this message translates to:
  /// **'Withdraw {amount}'**
  String goalMoveConfirmOut(String amount);

  /// No description provided for @goalMoveTooMuch.
  ///
  /// In en, this message translates to:
  /// **'More than the goal holds.'**
  String get goalMoveTooMuch;

  /// No description provided for @goalArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive goal'**
  String get goalArchive;

  /// No description provided for @goalArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'The goal is put away; the money stays in your wallet.'**
  String get goalArchiveBody;

  /// No description provided for @goalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Try again.'**
  String get goalSaveFailed;

  /// No description provided for @goalConflict.
  ///
  /// In en, this message translates to:
  /// **'This goal changed elsewhere. Reopen it to see the latest.'**
  String get goalConflict;

  /// No description provided for @goalsHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsHomeTitle;

  /// No description provided for @goalsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get goalsSeeAll;

  /// No description provided for @goalPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String goalPercent(String percent);

  /// No description provided for @goalSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get goalSaveAction;

  /// No description provided for @recDueTotal.
  ///
  /// In en, this message translates to:
  /// **'To pay {amount}'**
  String recDueTotal(String amount);

  /// No description provided for @recDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 bill} other{{count} bills}} by {date} · see calendar'**
  String recDueCount(int count, String date);

  /// No description provided for @recGroupDue.
  ///
  /// In en, this message translates to:
  /// **'TO PAY'**
  String get recGroupDue;

  /// No description provided for @recGroupAuto.
  ///
  /// In en, this message translates to:
  /// **'AUTOMATIC'**
  String get recGroupAuto;

  /// No description provided for @recTagOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get recTagOverdue;

  /// No description provided for @recTagToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get recTagToday;

  /// No description provided for @recTagDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 day left} other{{days} days left}}'**
  String recTagDays(int days);

  /// No description provided for @recTagPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recTagPaused;

  /// No description provided for @recDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String recDueOn(String date);

  /// No description provided for @recOneOff.
  ///
  /// In en, this message translates to:
  /// **'one-off'**
  String get recOneOff;

  /// No description provided for @recAbout.
  ///
  /// In en, this message translates to:
  /// **'about {amount}'**
  String recAbout(String amount);

  /// No description provided for @recPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get recPaid;

  /// No description provided for @recPaidA11y.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as paid'**
  String recPaidA11y(String name);

  /// No description provided for @recDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day {day} every month'**
  String recDayOfMonth(String day);

  /// No description provided for @recEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get recEveryDay;

  /// No description provided for @recEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get recEveryWeek;

  /// No description provided for @recEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get recEveryMonth;

  /// No description provided for @recEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get recEveryYear;

  /// No description provided for @recEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String recEveryNDays(String count);

  /// No description provided for @recEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String recEveryNWeeks(String count);

  /// No description provided for @recEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String recEveryNMonths(String count);

  /// No description provided for @recEveryNYears.
  ///
  /// In en, this message translates to:
  /// **'Every {count} years'**
  String recEveryNYears(String count);

  /// No description provided for @recOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get recOnce;

  /// No description provided for @recModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Post automatically'**
  String get recModeAuto;

  /// No description provided for @recModeAutoSub.
  ///
  /// In en, this message translates to:
  /// **'Good for salary, rent'**
  String get recModeAutoSub;

  /// No description provided for @recModeRemind.
  ///
  /// In en, this message translates to:
  /// **'Ask before posting'**
  String get recModeRemind;

  /// No description provided for @recModeRemindSub.
  ///
  /// In en, this message translates to:
  /// **'Good for electricity, water'**
  String get recModeRemindSub;

  /// No description provided for @recName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recName;

  /// No description provided for @recVaries.
  ///
  /// In en, this message translates to:
  /// **'Amount can differ each time'**
  String get recVaries;

  /// No description provided for @recVariesSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the real amount when you confirm'**
  String get recVariesSub;

  /// No description provided for @recRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get recRepeat;

  /// No description provided for @recFirstDue.
  ///
  /// In en, this message translates to:
  /// **'First due date'**
  String get recFirstDue;

  /// No description provided for @recNextRun.
  ///
  /// In en, this message translates to:
  /// **'Next date'**
  String get recNextRun;

  /// No description provided for @recRemindBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get recRemindBefore;

  /// No description provided for @recRemindSameDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get recRemindSameDay;

  /// No description provided for @recRemindDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day before} other{{count} days before}}'**
  String recRemindDays(int count);

  /// No description provided for @recPayFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get recPayFrom;

  /// No description provided for @recPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recPause;

  /// No description provided for @recPauseSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing is posted or reminded until you turn it back on'**
  String get recPauseSub;

  /// No description provided for @recCountsBudget.
  ///
  /// In en, this message translates to:
  /// **'Count toward budget'**
  String get recCountsBudget;

  /// No description provided for @recCountsBudgetRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeating items usually count'**
  String get recCountsBudgetRepeat;

  /// No description provided for @recCountsBudgetOnce.
  ///
  /// In en, this message translates to:
  /// **'One-off items usually don\'t count'**
  String get recCountsBudgetOnce;

  /// No description provided for @recRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring'**
  String get recRemove;

  /// No description provided for @recPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid {name}?'**
  String recPaidTitle(String name);

  /// No description provided for @recRealAmount.
  ///
  /// In en, this message translates to:
  /// **'Actual amount'**
  String get recRealAmount;

  /// No description provided for @recPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get recPaidOn;

  /// No description provided for @recConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm paid'**
  String get recConfirm;

  /// No description provided for @recLinkExisting.
  ///
  /// In en, this message translates to:
  /// **'Already logged this expense? Pick it'**
  String get recLinkExisting;

  /// No description provided for @recPickExpense.
  ///
  /// In en, this message translates to:
  /// **'Pick an expense'**
  String get recPickExpense;

  /// No description provided for @recNoExpense.
  ///
  /// In en, this message translates to:
  /// **'No expense to link yet'**
  String get recNoExpense;

  /// No description provided for @recConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid'**
  String get recConfirmed;

  /// No description provided for @recNeedWallet.
  ///
  /// In en, this message translates to:
  /// **'Pick a wallet to pay from'**
  String get recNeedWallet;

  /// No description provided for @recRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Entries already posted stay as they are.'**
  String get recRemoveBody;

  /// No description provided for @recRemindDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String recRemindDaysShort(int count);

  /// No description provided for @recNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get recNeedCategory;

  /// No description provided for @transactionAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get transactionAdjustment;

  /// No description provided for @txKindAdjustment.
  ///
  /// In en, this message translates to:
  /// **'adjustment'**
  String get txKindAdjustment;

  /// No description provided for @txAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get txAdjustTitle;

  /// No description provided for @walletReconcileLink.
  ///
  /// In en, this message translates to:
  /// **'Match balance'**
  String get walletReconcileLink;

  /// No description provided for @walletReconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Match {name} balance'**
  String walletReconcileTitle(String name);

  /// No description provided for @walletReconcileCurrent.
  ///
  /// In en, this message translates to:
  /// **'Balance in app'**
  String get walletReconcileCurrent;

  /// No description provided for @walletReconcileCurrentDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt in app'**
  String get walletReconcileCurrentDebt;

  /// No description provided for @walletReconcileField.
  ///
  /// In en, this message translates to:
  /// **'Real balance in your bank app'**
  String get walletReconcileField;

  /// No description provided for @walletReconcileFieldDebt.
  ///
  /// In en, this message translates to:
  /// **'Real debt in your bank app'**
  String get walletReconcileFieldDebt;

  /// No description provided for @walletReconcileDiff.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get walletReconcileDiff;

  /// No description provided for @walletReconcileHint.
  ///
  /// In en, this message translates to:
  /// **'The difference is saved as an adjustment, not counted in income or spending.'**
  String get walletReconcileHint;

  /// No description provided for @walletReconcileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Match balance'**
  String get walletReconcileConfirm;

  /// No description provided for @walletReconcileDone.
  ///
  /// In en, this message translates to:
  /// **'Balance matched'**
  String get walletReconcileDone;

  /// No description provided for @txAdjustEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit adjustment'**
  String get txAdjustEditTitle;

  /// No description provided for @txAdjustAmount.
  ///
  /// In en, this message translates to:
  /// **'Adjustment amount'**
  String get txAdjustAmount;

  /// No description provided for @txAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Positive raises the wallet, negative lowers it.'**
  String get txAdjustHint;

  /// No description provided for @walletReconcileFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t match the balance. Try again.'**
  String get walletReconcileFailed;

  /// No description provided for @meDebts.
  ///
  /// In en, this message translates to:
  /// **'Loans and debts'**
  String get meDebts;

  /// No description provided for @transactionDebt.
  ///
  /// In en, this message translates to:
  /// **'Lending'**
  String get transactionDebt;

  /// No description provided for @txKindDebt.
  ///
  /// In en, this message translates to:
  /// **'lending'**
  String get txKindDebt;

  /// No description provided for @txDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans and debts'**
  String get txDebtTitle;

  /// No description provided for @txDebtReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This belongs to Loans and debts and can’t be edited.'**
  String get txDebtReadOnly;

  /// No description provided for @debtsTabPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get debtsTabPeople;

  /// No description provided for @debtsTabLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get debtsTabLoans;

  /// No description provided for @debtsAdd.
  ///
  /// In en, this message translates to:
  /// **'Record a debt'**
  String get debtsAdd;

  /// No description provided for @debtsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get debtsEmptyTitle;

  /// No description provided for @debtsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Lent to a friend or borrowed from family? Note it so you don’t forget.'**
  String get debtsEmptyBody;

  /// No description provided for @debtsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load debts'**
  String get debtsLoadError;

  /// No description provided for @debtsOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Others owe you'**
  String get debtsOwedToYou;

  /// No description provided for @debtsYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get debtsYouOwe;

  /// No description provided for @debtsGroupOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Who owes you'**
  String get debtsGroupOwedToYou;

  /// No description provided for @debtsGroupYouOwe.
  ///
  /// In en, this message translates to:
  /// **'Whom you owe'**
  String get debtsGroupYouOwe;

  /// No description provided for @debtsGroupSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get debtsGroupSettled;

  /// No description provided for @debtsSettledLink.
  ///
  /// In en, this message translates to:
  /// **'Settled ({count})'**
  String debtsSettledLink(int count);

  /// No description provided for @debtLentOn.
  ///
  /// In en, this message translates to:
  /// **'Lent {date}'**
  String debtLentOn(String date);

  /// No description provided for @debtBorrowedOn.
  ///
  /// In en, this message translates to:
  /// **'Borrowed {date}'**
  String debtBorrowedOn(String date);

  /// No description provided for @debtDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String debtDueOn(String date);

  /// No description provided for @debtNoDue.
  ///
  /// In en, this message translates to:
  /// **'no due date'**
  String get debtNoDue;

  /// No description provided for @debtNoDueValue.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get debtNoDueValue;

  /// No description provided for @debtLend.
  ///
  /// In en, this message translates to:
  /// **'Lend'**
  String get debtLend;

  /// No description provided for @debtBorrow.
  ///
  /// In en, this message translates to:
  /// **'Borrow'**
  String get debtBorrow;

  /// No description provided for @debtHistoryBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get debtHistoryBorrowed;

  /// No description provided for @debtAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get debtAmount;

  /// No description provided for @debtBorrower.
  ///
  /// In en, this message translates to:
  /// **'Borrower'**
  String get debtBorrower;

  /// No description provided for @debtLender.
  ///
  /// In en, this message translates to:
  /// **'Lender'**
  String get debtLender;

  /// No description provided for @debtFromWallet.
  ///
  /// In en, this message translates to:
  /// **'From wallet'**
  String get debtFromWallet;

  /// No description provided for @debtFromWalletShort.
  ///
  /// In en, this message translates to:
  /// **'From wallet'**
  String get debtFromWalletShort;

  /// No description provided for @debtToWallet.
  ///
  /// In en, this message translates to:
  /// **'To wallet'**
  String get debtToWallet;

  /// No description provided for @debtWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{wallet} · {amount} left'**
  String debtWalletLeft(String wallet, String amount);

  /// No description provided for @debtDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get debtDate;

  /// No description provided for @debtDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get debtDueDate;

  /// No description provided for @debtPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get debtPickDate;

  /// No description provided for @debtDueBeforeDate.
  ///
  /// In en, this message translates to:
  /// **'The due date must be after the date.'**
  String get debtDueBeforeDate;

  /// No description provided for @debtNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get debtNote;

  /// No description provided for @debtNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get debtNoteHint;

  /// No description provided for @debtNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted as income or spending.'**
  String get debtNotCounted;

  /// No description provided for @debtSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get debtSave;

  /// No description provided for @debtEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit debt'**
  String get debtEditTitle;

  /// No description provided for @debtTheyOwe.
  ///
  /// In en, this message translates to:
  /// **'{name} still owes you'**
  String debtTheyOwe(String name);

  /// No description provided for @debtYouOweName.
  ///
  /// In en, this message translates to:
  /// **'You still owe {name}'**
  String debtYouOweName(String name);

  /// No description provided for @debtOfPrincipal.
  ///
  /// In en, this message translates to:
  /// **'/ {amount}'**
  String debtOfPrincipal(String amount);

  /// No description provided for @debtReceived.
  ///
  /// In en, this message translates to:
  /// **'Received {amount}'**
  String debtReceived(String amount);

  /// No description provided for @debtPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String debtPaid(String amount);

  /// No description provided for @debtLentDate.
  ///
  /// In en, this message translates to:
  /// **'Lent on'**
  String get debtLentDate;

  /// No description provided for @debtBorrowedDate.
  ///
  /// In en, this message translates to:
  /// **'Borrowed on'**
  String get debtBorrowedDate;

  /// No description provided for @debtHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get debtHistory;

  /// No description provided for @debtTheyPaid.
  ///
  /// In en, this message translates to:
  /// **'{name} paid'**
  String debtTheyPaid(String name);

  /// No description provided for @debtYouPaid.
  ///
  /// In en, this message translates to:
  /// **'You paid'**
  String get debtYouPaid;

  /// No description provided for @debtInto.
  ///
  /// In en, this message translates to:
  /// **'{date} · into {wallet}'**
  String debtInto(String date, String wallet);

  /// No description provided for @debtOutOf.
  ///
  /// In en, this message translates to:
  /// **'{date} · from {wallet}'**
  String debtOutOf(String date, String wallet);

  /// No description provided for @debtExistingHint.
  ///
  /// In en, this message translates to:
  /// **'No wallet changes, not counted in income or spending.'**
  String get debtExistingHint;

  /// No description provided for @debtRecordOnly.
  ///
  /// In en, this message translates to:
  /// **'Record only'**
  String get debtRecordOnly;

  /// No description provided for @debtRecordOnlyLentHint.
  ///
  /// In en, this message translates to:
  /// **'Not added to a wallet'**
  String get debtRecordOnlyLentHint;

  /// No description provided for @debtRecordOnlyBorrowedHint.
  ///
  /// In en, this message translates to:
  /// **'Not taken from a wallet'**
  String get debtRecordOnlyBorrowedHint;

  /// No description provided for @debtRecordOnlyLentNote.
  ///
  /// In en, this message translates to:
  /// **'{name} paid earlier, not added to a wallet.'**
  String debtRecordOnlyLentNote(String name);

  /// No description provided for @debtRecordOnlyBorrowedNote.
  ///
  /// In en, this message translates to:
  /// **'You paid {name} earlier, not taken from a wallet.'**
  String debtRecordOnlyBorrowedNote(String name);

  /// No description provided for @debtHistoryExisting.
  ///
  /// In en, this message translates to:
  /// **'{date} · from before'**
  String debtHistoryExisting(String date);

  /// No description provided for @debtHistoryRecordOnly.
  ///
  /// In en, this message translates to:
  /// **'{date} · recorded only'**
  String debtHistoryRecordOnly(String date);

  /// No description provided for @debtCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get debtCurrency;

  /// No description provided for @debtRecordReceived.
  ///
  /// In en, this message translates to:
  /// **'Record money back'**
  String get debtRecordReceived;

  /// No description provided for @debtRecordPaid.
  ///
  /// In en, this message translates to:
  /// **'Record a payment'**
  String get debtRecordPaid;

  /// No description provided for @debtPayTheyTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} pays you'**
  String debtPayTheyTitle(String name);

  /// No description provided for @debtPayYouTitle.
  ///
  /// In en, this message translates to:
  /// **'You pay {name}'**
  String debtPayYouTitle(String name);

  /// No description provided for @debtHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get debtHalf;

  /// No description provided for @debtAll.
  ///
  /// In en, this message translates to:
  /// **'All {amount}'**
  String debtAll(String amount);

  /// No description provided for @debtSettleHintLent.
  ///
  /// In en, this message translates to:
  /// **'Once it’s all back, this moves to Settled.'**
  String get debtSettleHintLent;

  /// No description provided for @debtSettleHintBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Once it’s all paid, this moves to Settled.'**
  String get debtSettleHintBorrowed;

  /// No description provided for @debtTooMuch.
  ///
  /// In en, this message translates to:
  /// **'That’s more than what’s owed.'**
  String get debtTooMuch;

  /// No description provided for @loansAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a loan'**
  String get loansAdd;

  /// No description provided for @loansLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load loans'**
  String get loansLoadError;

  /// No description provided for @loansEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get loansEmptyTitle;

  /// No description provided for @loansEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Home, car or personal loan? Add it to follow the repayments.'**
  String get loansEmptyBody;

  /// No description provided for @loansOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get loansOwed;

  /// No description provided for @loansPaidPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal paid'**
  String get loansPaidPrincipal;

  /// No description provided for @loansDueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Due this month'**
  String get loansDueThisMonth;

  /// No description provided for @loanPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get loanPaidOff;

  /// No description provided for @loanRateYear.
  ///
  /// In en, this message translates to:
  /// **'{rate}%/yr'**
  String loanRateYear(String rate);

  /// No description provided for @loanNextOn.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String loanNextOn(String date);

  /// No description provided for @loanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get loanEdit;

  /// No description provided for @loanEditShort.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get loanEditShort;

  /// No description provided for @loanPaidPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of principal paid'**
  String loanPaidPercent(String percent);

  /// No description provided for @loanDoneBy.
  ///
  /// In en, this message translates to:
  /// **'done by {month}'**
  String loanDoneBy(String month);

  /// No description provided for @loanNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get loanNextPeriod;

  /// No description provided for @loanNextOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Next · {date}'**
  String loanNextOnTitle(String date);

  /// No description provided for @loanSplit.
  ///
  /// In en, this message translates to:
  /// **'Principal {principal} · interest {interest}'**
  String loanSplit(String principal, String interest);

  /// No description provided for @loanInterestOnly.
  ///
  /// In en, this message translates to:
  /// **'Interest this period {amount}'**
  String loanInterestOnly(String amount);

  /// No description provided for @loanRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record a payment'**
  String get loanRecordPayment;

  /// No description provided for @loanHow.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get loanHow;

  /// No description provided for @loanHowText.
  ///
  /// In en, this message translates to:
  /// **'{rate}% a year on what is still owed, paid {frequency}. Interest comes first, the rest lowers the principal.'**
  String loanHowText(String rate, String frequency);

  /// No description provided for @loanSchedule.
  ///
  /// In en, this message translates to:
  /// **'Repayments'**
  String get loanSchedule;

  /// No description provided for @loanFullSchedule.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get loanFullSchedule;

  /// No description provided for @loanNextTag.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get loanNextTag;

  /// No description provided for @loanPeriod.
  ///
  /// In en, this message translates to:
  /// **'Payment {index}'**
  String loanPeriod(int index);

  /// No description provided for @loanKindMortgage.
  ///
  /// In en, this message translates to:
  /// **'Home loan'**
  String get loanKindMortgage;

  /// No description provided for @loanKindPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal loan'**
  String get loanKindPersonal;

  /// No description provided for @loanKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get loanKindOther;

  /// No description provided for @loanFreqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get loanFreqWeekly;

  /// No description provided for @loanFreqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get loanFreqMonthly;

  /// No description provided for @loanFreqQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get loanFreqQuarterly;

  /// No description provided for @loanFreqYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get loanFreqYearly;

  /// No description provided for @loanName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get loanName;

  /// No description provided for @loanAmountGroup.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get loanAmountGroup;

  /// No description provided for @loanPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Amount borrowed'**
  String get loanPrincipal;

  /// No description provided for @loanRate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get loanRate;

  /// No description provided for @loanRateUnit.
  ///
  /// In en, this message translates to:
  /// **'%/yr'**
  String get loanRateUnit;

  /// No description provided for @loanInstallment.
  ///
  /// In en, this message translates to:
  /// **'Each payment'**
  String get loanInstallment;

  /// No description provided for @loanFrequency.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get loanFrequency;

  /// No description provided for @loanNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get loanNextDue;

  /// No description provided for @loanStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get loanStart;

  /// No description provided for @loanEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get loanEnd;

  /// No description provided for @loanPayFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get loanPayFrom;

  /// No description provided for @loanInstallmentHint.
  ///
  /// In en, this message translates to:
  /// **'Leave \"Each payment\" empty and Freeva works it out from the end date.'**
  String get loanInstallmentHint;

  /// No description provided for @loanSave.
  ///
  /// In en, this message translates to:
  /// **'Save loan'**
  String get loanSave;

  /// No description provided for @loanOwedTooMuch.
  ///
  /// In en, this message translates to:
  /// **'What’s owed can’t be more than the amount borrowed.'**
  String get loanOwedTooMuch;

  /// No description provided for @loanPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment due {date}'**
  String loanPayTitle(String date);

  /// No description provided for @loanPrincipalPart.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get loanPrincipalPart;

  /// No description provided for @loanInterestPart.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get loanInterestPart;

  /// No description provided for @loanWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String loanWalletLeft(String amount);

  /// No description provided for @loanPrincipalHint.
  ///
  /// In en, this message translates to:
  /// **'Only the principal lowers what is owed.'**
  String get loanPrincipalHint;

  /// No description provided for @loanBelowInterest.
  ///
  /// In en, this message translates to:
  /// **'This does not cover the interest each period ({amount}), so the debt will not go down.'**
  String loanBelowInterest(String amount);

  /// No description provided for @loanNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'The payment is too low to work out a schedule.'**
  String get loanNoSchedule;

  /// No description provided for @loanTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The principal is more than what is owed.'**
  String get loanTooMuch;

  /// No description provided for @notifyInboxBillDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill due soon'**
  String get notifyInboxBillDueTitle;

  /// No description provided for @notifyInboxBillOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill overdue'**
  String get notifyInboxBillOverdueTitle;

  /// No description provided for @notifyInboxDebtDueTitle.
  ///
  /// In en, this message translates to:
  /// **'A debt is due soon'**
  String get notifyInboxDebtDueTitle;

  /// No description provided for @notifyInboxDebtDueLentTitle.
  ///
  /// In en, this message translates to:
  /// **'Money owed to you is due'**
  String get notifyInboxDebtDueLentTitle;

  /// No description provided for @notifyInboxDebtOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'A debt is overdue'**
  String get notifyInboxDebtOverdueTitle;

  /// No description provided for @notifyInboxDebtOverdueLentTitle.
  ///
  /// In en, this message translates to:
  /// **'Money owed to you is overdue'**
  String get notifyInboxDebtOverdueLentTitle;

  /// No description provided for @notifyInboxDebtDueBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today.} =1{Due in 1 day.} other{Due in {days} days.}}'**
  String notifyInboxDebtDueBody(int days);

  /// No description provided for @notifyInboxDebtOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue.} other{{days} days overdue.}}'**
  String notifyInboxDebtOverdueBody(int days);

  /// No description provided for @transactionRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get transactionRefund;

  /// No description provided for @txKindRefund.
  ///
  /// In en, this message translates to:
  /// **'refund'**
  String get txKindRefund;

  /// No description provided for @txRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txRefundTitle;

  /// No description provided for @txRefundedNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded'**
  String txRefundedNote(String amount);

  /// No description provided for @txDetailRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get txDetailRefunded;

  /// No description provided for @txDetailRefundOf.
  ///
  /// In en, this message translates to:
  /// **'Refund for'**
  String get txDetailRefundOf;

  /// No description provided for @refundAction.
  ///
  /// In en, this message translates to:
  /// **'Record a refund'**
  String get refundAction;

  /// No description provided for @refundActionSub.
  ///
  /// In en, this message translates to:
  /// **'Return or partial refund'**
  String get refundActionSub;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund {name}'**
  String refundTitle(String name);

  /// No description provided for @refundSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount} · {date}'**
  String refundSpent(String amount, String date);

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund amount'**
  String get refundAmount;

  /// No description provided for @refundAll.
  ///
  /// In en, this message translates to:
  /// **'Refund all {amount}'**
  String refundAll(String amount);

  /// No description provided for @refundToWallet.
  ///
  /// In en, this message translates to:
  /// **'To wallet'**
  String get refundToWallet;

  /// No description provided for @refundDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get refundDate;

  /// No description provided for @refundHint.
  ///
  /// In en, this message translates to:
  /// **'Comes off {category} spending for month {month}, not counted as income.'**
  String refundHint(String category, int month);

  /// No description provided for @refundTooMuch.
  ///
  /// In en, this message translates to:
  /// **'More than what is left of this expense.'**
  String get refundTooMuch;

  /// No description provided for @refundSave.
  ///
  /// In en, this message translates to:
  /// **'Record refund'**
  String get refundSave;

  /// No description provided for @refundSaved.
  ///
  /// In en, this message translates to:
  /// **'Refund recorded'**
  String get refundSaved;

  /// No description provided for @refundDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get refundDeleteTitle;

  /// No description provided for @refundDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It has {amount} refunded.'**
  String refundDeleteBody(String amount);

  /// No description provided for @refundDeleteCascade.
  ///
  /// In en, this message translates to:
  /// **'Delete the refunds too'**
  String get refundDeleteCascade;

  /// No description provided for @refundDeleteCascadeSub.
  ///
  /// In en, this message translates to:
  /// **'Wallets go down by {amount}'**
  String refundDeleteCascadeSub(String amount);

  /// No description provided for @refundDeleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep the refunds'**
  String get refundDeleteKeep;

  /// No description provided for @refundDeleteKeepSub.
  ///
  /// In en, this message translates to:
  /// **'They become income'**
  String get refundDeleteKeepSub;

  /// No description provided for @installmentAction.
  ///
  /// In en, this message translates to:
  /// **'Turn into installments'**
  String get installmentAction;

  /// No description provided for @installmentActionSub.
  ///
  /// In en, this message translates to:
  /// **'Split over card periods'**
  String get installmentActionSub;

  /// No description provided for @installmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get installmentTitle;

  /// No description provided for @installmentCount.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get installmentCount;

  /// No description provided for @installmentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get installmentOther;

  /// No description provided for @installmentOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of periods'**
  String get installmentOtherTitle;

  /// No description provided for @installmentOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String installmentOtherLabel(int min, int max);

  /// No description provided for @installmentEach.
  ///
  /// In en, this message translates to:
  /// **'Each period'**
  String get installmentEach;

  /// No description provided for @installmentEditEach.
  ///
  /// In en, this message translates to:
  /// **'Amount each period'**
  String get installmentEditEach;

  /// No description provided for @installmentFirst.
  ///
  /// In en, this message translates to:
  /// **'First period'**
  String get installmentFirst;

  /// No description provided for @installmentMore.
  ///
  /// In en, this message translates to:
  /// **'… {count} more, done {date}'**
  String installmentMore(int count, String date);

  /// No description provided for @installmentHint.
  ///
  /// In en, this message translates to:
  /// **'The purchase still counts once, in month {month}. Each period adds to the card\'s amount due.'**
  String installmentHint(int month);

  /// No description provided for @installmentCreate.
  ///
  /// In en, this message translates to:
  /// **'Create schedule'**
  String get installmentCreate;

  /// No description provided for @installmentCreated.
  ///
  /// In en, this message translates to:
  /// **'Schedule created'**
  String get installmentCreated;

  /// No description provided for @installmentEachInvalid.
  ///
  /// In en, this message translates to:
  /// **'This amount can\'t make {count} periods add up to the price.'**
  String installmentEachInvalid(int count);

  /// No description provided for @installmentFirstTooEarly.
  ///
  /// In en, this message translates to:
  /// **'The first period can\'t be before the purchase.'**
  String get installmentFirstTooEarly;

  /// No description provided for @installmentPreviewError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t show the schedule. Check your connection.'**
  String get installmentPreviewError;

  /// No description provided for @installmentConflict.
  ///
  /// In en, this message translates to:
  /// **'This purchase can\'t be split anymore.'**
  String get installmentConflict;

  /// No description provided for @installmentLeft.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get installmentLeft;

  /// No description provided for @installmentPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{past}/{count} periods paid · {wallet}'**
  String installmentPaidOf(int past, int count, String wallet);

  /// No description provided for @installmentEachAdds.
  ///
  /// In en, this message translates to:
  /// **'Each period adds to the card\'s amount due.'**
  String get installmentEachAdds;

  /// No description provided for @installmentClose.
  ///
  /// In en, this message translates to:
  /// **'End installments'**
  String get installmentClose;

  /// No description provided for @installmentCloseSub.
  ///
  /// In en, this message translates to:
  /// **'Use when paid off early'**
  String get installmentCloseSub;

  /// No description provided for @installmentCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'End installments?'**
  String get installmentCloseTitle;

  /// No description provided for @installmentCloseBody.
  ///
  /// In en, this message translates to:
  /// **'Remaining periods stop adding to the card\'s amount due. The purchase stays as it is.'**
  String get installmentCloseBody;

  /// No description provided for @installmentCloseConfirm.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get installmentCloseConfirm;

  /// No description provided for @installmentClosed.
  ///
  /// In en, this message translates to:
  /// **'Installments ended'**
  String get installmentClosed;

  /// No description provided for @installmentClosedTag.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get installmentClosedTag;

  /// No description provided for @installmentLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the schedule'**
  String get installmentLoadError;

  /// No description provided for @installmentRowSub.
  ///
  /// In en, this message translates to:
  /// **'Period {index}/{count} · {date} · {amount}'**
  String installmentRowSub(int index, int count, String date, String amount);

  /// No description provided for @creditDueThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Due this period · {date}'**
  String creditDueThisPeriod(String date);

  /// No description provided for @creditDaysLeftTag.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today} =1{1 day left} other{{count} days left}}'**
  String creditDaysLeftTag(int count);

  /// No description provided for @creditIncludes.
  ///
  /// In en, this message translates to:
  /// **'Includes {installment} installments · minimum {minimum}'**
  String creditIncludes(String installment, String minimum);

  /// No description provided for @creditMinimumOnly.
  ///
  /// In en, this message translates to:
  /// **'Minimum {minimum}'**
  String creditMinimumOnly(String minimum);

  /// No description provided for @creditNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Not billed yet, due next period'**
  String get creditNextPeriod;

  /// No description provided for @creditIncludesNoMin.
  ///
  /// In en, this message translates to:
  /// **'Includes {installment} installments'**
  String creditIncludesNoMin(String installment);

  /// No description provided for @installmentView.
  ///
  /// In en, this message translates to:
  /// **'View installment schedule'**
  String get installmentView;

  /// No description provided for @installmentViewSub.
  ///
  /// In en, this message translates to:
  /// **'Periods and what is left to pay'**
  String get installmentViewSub;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get dataExportTitle;

  /// No description provided for @dataExportTable.
  ///
  /// In en, this message translates to:
  /// **'Transactions table'**
  String get dataExportTable;

  /// No description provided for @dataExportTableHint.
  ///
  /// In en, this message translates to:
  /// **'CSV, opens in Excel'**
  String get dataExportTableHint;

  /// No description provided for @dataExportFull.
  ///
  /// In en, this message translates to:
  /// **'Full copy'**
  String get dataExportFull;

  /// No description provided for @dataExportFullHint.
  ///
  /// In en, this message translates to:
  /// **'JSON, for safekeeping'**
  String get dataExportFullHint;

  /// No description provided for @dataExportFullNote.
  ///
  /// In en, this message translates to:
  /// **'Everything in your account, not filtered. Meant for safekeeping, not for reading.'**
  String get dataExportFullNote;

  /// No description provided for @dataExportPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dataExportPeriodThisMonth;

  /// No description provided for @dataExportPeriod3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get dataExportPeriod3Months;

  /// No description provided for @dataExportPeriodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get dataExportPeriodThisYear;

  /// No description provided for @dataExportPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dataExportPeriodAll;

  /// No description provided for @dataExportPeriodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get dataExportPeriodCustom;

  /// No description provided for @dataExportWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get dataExportWallets;

  /// No description provided for @dataExportAllWallets.
  ///
  /// In en, this message translates to:
  /// **'All wallets'**
  String get dataExportAllWallets;

  /// No description provided for @dataExportSummaryRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} · {count, plural, =0{No transactions} =1{1 transaction} other{{count} transactions}}'**
  String dataExportSummaryRange(String from, String to, int count);

  /// No description provided for @dataExportSummaryAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count, plural, =0{No transactions} =1{1 transaction} other{{count} transactions}}'**
  String dataExportSummaryAll(int count);

  /// No description provided for @dataExportTooMany.
  ///
  /// In en, this message translates to:
  /// **'More than {count} transactions. Pick a shorter range or fewer wallets.'**
  String dataExportTooMany(String count);

  /// No description provided for @dataExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export file'**
  String get dataExportButton;

  /// No description provided for @meImportData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get meImportData;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import transactions'**
  String get importTitle;

  /// No description provided for @importSourceHeading.
  ///
  /// In en, this message translates to:
  /// **'Data source'**
  String get importSourceHeading;

  /// No description provided for @importSourceMoneyLover.
  ///
  /// In en, this message translates to:
  /// **'Money Lover'**
  String get importSourceMoneyLover;

  /// No description provided for @importSourceMoneyLoverHint.
  ///
  /// In en, this message translates to:
  /// **'Export a CSV file in the Money Lover app'**
  String get importSourceMoneyLoverHint;

  /// No description provided for @importSourceMisa.
  ///
  /// In en, this message translates to:
  /// **'MISA Sổ thu chi'**
  String get importSourceMisa;

  /// No description provided for @importSourceMisaHint.
  ///
  /// In en, this message translates to:
  /// **'Export a CSV file in the MISA app'**
  String get importSourceMisaHint;

  /// No description provided for @importSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other data source'**
  String get importSourceOther;

  /// No description provided for @importSourceOtherHint.
  ///
  /// In en, this message translates to:
  /// **'You pick the date and amount columns'**
  String get importSourceOtherHint;

  /// No description provided for @importSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} rows at a time. Transactions you already have are skipped.'**
  String importSourceNote(String count);

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose CSV file'**
  String get importPickFile;

  /// No description provided for @importProblemUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read this file. Choose a CSV file.'**
  String get importProblemUnreadable;

  /// No description provided for @importProblemEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file has no rows yet.'**
  String get importProblemEmpty;

  /// No description provided for @importProblemTooMany.
  ///
  /// In en, this message translates to:
  /// **'This file has more than {count} rows. Split it and import in parts.'**
  String importProblemTooMany(String count);

  /// No description provided for @importProblemTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Split it and import in parts.'**
  String get importProblemTooLarge;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import'**
  String get importError;

  /// No description provided for @importColumnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose columns'**
  String get importColumnsTitle;

  /// No description provided for @importFileRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String importFileRows(int count);

  /// No description provided for @importColumnsHeader.
  ///
  /// In en, this message translates to:
  /// **'COLUMNS IN THE FILE'**
  String get importColumnsHeader;

  /// No description provided for @importFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importFieldDate;

  /// No description provided for @importFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get importFieldAmount;

  /// No description provided for @importFieldType.
  ///
  /// In en, this message translates to:
  /// **'Income or expense'**
  String get importFieldType;

  /// No description provided for @importFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get importFieldCategory;

  /// No description provided for @importFieldWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get importFieldWallet;

  /// No description provided for @importFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get importFieldNotes;

  /// No description provided for @importColumnNone.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use'**
  String get importColumnNone;

  /// No description provided for @importDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date style'**
  String get importDateFormat;

  /// No description provided for @importNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number style'**
  String get importNumberFormat;

  /// No description provided for @importFirstRow.
  ///
  /// In en, this message translates to:
  /// **'First readable row'**
  String get importFirstRow;

  /// No description provided for @importNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get importNext;

  /// No description provided for @importMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Match wallets and categories'**
  String get importMapTitle;

  /// No description provided for @importMapRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} item left to match.} other{{count} items left to match.}}'**
  String importMapRemaining(int count);

  /// No description provided for @importMapWallets.
  ///
  /// In en, this message translates to:
  /// **'WALLETS IN THE FILE'**
  String get importMapWallets;

  /// No description provided for @importMapCategories.
  ///
  /// In en, this message translates to:
  /// **'CATEGORIES IN THE FILE'**
  String get importMapCategories;

  /// No description provided for @importMapAllRows.
  ///
  /// In en, this message translates to:
  /// **'Every row in the file'**
  String get importMapAllRows;

  /// No description provided for @importMapChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get importMapChoose;

  /// No description provided for @importMapPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importMapPreview;

  /// No description provided for @importPickWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get importPickWallet;

  /// No description provided for @importPickCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get importPickCategory;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreviewTitle;

  /// No description provided for @importReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get importReady;

  /// No description provided for @importDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get importDuplicate;

  /// No description provided for @importInvalid.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get importInvalid;

  /// No description provided for @importFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get importFilterAll;

  /// No description provided for @importNoRows.
  ///
  /// In en, this message translates to:
  /// **'No rows'**
  String get importNoRows;

  /// No description provided for @importDuplicatesToggle.
  ///
  /// In en, this message translates to:
  /// **'Import duplicates anyway'**
  String get importDuplicatesToggle;

  /// No description provided for @importDuplicatesHint.
  ///
  /// In en, this message translates to:
  /// **'You usually don\'t need this'**
  String get importDuplicatesHint;

  /// No description provided for @importCommit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Import {count} transaction} other{Import {count} transactions}}'**
  String importCommit(int count);

  /// No description provided for @importTagDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get importTagDuplicate;

  /// No description provided for @importTagDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get importTagDate;

  /// No description provided for @importTagAmount.
  ///
  /// In en, this message translates to:
  /// **'Bad amount'**
  String get importTagAmount;

  /// No description provided for @importTagType.
  ///
  /// In en, this message translates to:
  /// **'Type not supported'**
  String get importTagType;

  /// No description provided for @importTagWallet.
  ///
  /// In en, this message translates to:
  /// **'No wallet'**
  String get importTagWallet;

  /// No description provided for @importTagCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get importTagCategory;

  /// No description provided for @importTagCategoryKind.
  ///
  /// In en, this message translates to:
  /// **'Wrong category type'**
  String get importTagCategoryKind;

  /// No description provided for @importTagCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency differs'**
  String get importTagCurrency;

  /// No description provided for @importTagTransfer.
  ///
  /// In en, this message translates to:
  /// **'Missing other side'**
  String get importTagTransfer;

  /// No description provided for @importTagSameWallet.
  ///
  /// In en, this message translates to:
  /// **'Same wallet'**
  String get importTagSameWallet;

  /// No description provided for @importTagOther.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read'**
  String get importTagOther;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Imported {count} transaction} other{Imported {count} transactions}}'**
  String importDoneTitle(int count);

  /// No description provided for @importDoneSkipBoth.
  ///
  /// In en, this message translates to:
  /// **'Skipped {duplicates} duplicates and {invalid} bad rows.'**
  String importDoneSkipBoth(int duplicates, int invalid);

  /// No description provided for @importDoneSkipDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count} duplicates.'**
  String importDoneSkipDuplicates(int count);

  /// No description provided for @importDoneSkipInvalid.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count} bad rows.'**
  String importDoneSkipInvalid(int count);

  /// No description provided for @importDoneView.
  ///
  /// In en, this message translates to:
  /// **'View transactions'**
  String get importDoneView;

  /// No description provided for @importUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo this import'**
  String get importUndo;

  /// No description provided for @importDoneKept.
  ///
  /// In en, this message translates to:
  /// **'Transactions you edited after importing are kept.'**
  String get importDoneKept;

  /// No description provided for @importUndone.
  ///
  /// In en, this message translates to:
  /// **'Undid {count} transactions'**
  String importUndone(int count);

  /// No description provided for @importUndoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo'**
  String get importUndoError;

  /// No description provided for @moneyKeyThousand.
  ///
  /// In en, this message translates to:
  /// **'Add three zeros'**
  String get moneyKeyThousand;

  /// No description provided for @meGroupFinance.
  ///
  /// In en, this message translates to:
  /// **'Manage finances'**
  String get meGroupFinance;

  /// No description provided for @meGroupDataHelp.
  ///
  /// In en, this message translates to:
  /// **'Data and help'**
  String get meGroupDataHelp;

  /// No description provided for @meBudgetShort.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get meBudgetShort;

  /// No description provided for @meCalendarShort.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get meCalendarShort;

  /// No description provided for @meMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Money setup'**
  String get meMoneyTitle;

  /// No description provided for @mePurpose.
  ///
  /// In en, this message translates to:
  /// **'What you use Freeva for'**
  String get mePurpose;

  /// No description provided for @mePurposeHint.
  ///
  /// In en, this message translates to:
  /// **'Overview follows what you pick.'**
  String get mePurposeHint;

  /// No description provided for @mePurposeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} picked'**
  String mePurposeCount(int count);

  /// No description provided for @meMoneyHint.
  ///
  /// In en, this message translates to:
  /// **'Paid mid-month? Set your payday so budgets and reports use the right period.'**
  String get meMoneyHint;

  /// No description provided for @meNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get meNetWorth;

  /// No description provided for @netWorthTitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorthTitle;

  /// No description provided for @netWorthToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String netWorthToday(String date);

  /// No description provided for @netWorthDate.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String netWorthDate(String date);

  /// No description provided for @netWorthChange.
  ///
  /// In en, this message translates to:
  /// **'{amount} {window, select, week{in 7 days} month{in 30 days} quarter{in 3 months} half{in 6 months} year{in 1 year} other{overall}}'**
  String netWorthChange(String amount, String window);

  /// No description provided for @netWorthRange.
  ///
  /// In en, this message translates to:
  /// **'{window, select, week{7 days} month{30 days} quarter{3 months} half{6 months} year{1 year} other{All}}'**
  String netWorthRange(String window);

  /// No description provided for @netWorthRangeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Chart range'**
  String get netWorthRangeSemantics;

  /// No description provided for @netWorthAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get netWorthAssets;

  /// No description provided for @netWorthDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get netWorthDebts;

  /// No description provided for @netWorthInAssets.
  ///
  /// In en, this message translates to:
  /// **'In assets'**
  String get netWorthInAssets;

  /// No description provided for @netWorthWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get netWorthWallets;

  /// No description provided for @netWorthInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get netWorthInvestments;

  /// No description provided for @netWorthChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Net worth, {range}, from {from} to {to}'**
  String netWorthChartSemantics(String range, String from, String to);

  /// No description provided for @transactionInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get transactionInvestment;

  /// No description provided for @txKindInvestment.
  ///
  /// In en, this message translates to:
  /// **'investment'**
  String get txKindInvestment;

  /// No description provided for @txInvestmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get txInvestmentTitle;

  /// No description provided for @txInvestmentReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This belongs to Investments and can’t be edited.'**
  String get txInvestmentReadOnly;

  /// No description provided for @meInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get meInvestments;

  /// No description provided for @investmentOversell.
  ///
  /// In en, this message translates to:
  /// **'You can’t sell more than you still hold.'**
  String get investmentOversell;

  /// No description provided for @investmentUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This investment doesn’t allow that.'**
  String get investmentUnsupported;

  /// No description provided for @investmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get investmentsTitle;

  /// No description provided for @investmentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No investments yet'**
  String get investmentsEmptyTitle;

  /// No description provided for @investmentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record gold, stocks, deposits… to see your assets in one place.'**
  String get investmentsEmptyBody;

  /// No description provided for @investmentsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total investment value'**
  String get investmentsTotal;

  /// No description provided for @investmentsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get investmentsCost;

  /// No description provided for @investmentsGain.
  ///
  /// In en, this message translates to:
  /// **'Expected gain/loss'**
  String get investmentsGain;

  /// No description provided for @investmentsValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get investmentsValue;

  /// No description provided for @investmentsAllocation.
  ///
  /// In en, this message translates to:
  /// **'Share by category'**
  String get investmentsAllocation;

  /// No description provided for @investmentsKinds.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get investmentsKinds;

  /// No description provided for @investmentsUnpriced.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get investmentsUnpriced;

  /// No description provided for @investmentKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, gold{Gold} stock{Stocks} fund{Funds} savings_deposit{Deposits} real_estate{Real estate} crypto{Crypto} other{Other}}'**
  String investmentKind(String kind);

  /// No description provided for @investmentsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{kind}, value {value}, cost {cost}, expected gain or loss {gain}'**
  String investmentsSemantics(
    String kind,
    String value,
    String cost,
    String gain,
  );

  /// No description provided for @investmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add investment'**
  String get investmentAdd;

  /// No description provided for @investmentNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New investment'**
  String get investmentNewTitle;

  /// No description provided for @investmentName.
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get investmentName;

  /// No description provided for @depositPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank or place (optional)'**
  String get depositPlaceLabel;

  /// No description provided for @depositAutoName.
  ///
  /// In en, this message translates to:
  /// **'{months}-month deposit · {rate}/yr'**
  String depositAutoName(int months, String rate);

  /// No description provided for @depositKindCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} deposit} other{{count} deposits}}'**
  String depositKindCount(int count);

  /// No description provided for @depositKindNext.
  ///
  /// In en, this message translates to:
  /// **'Next matures {date}'**
  String depositKindNext(String date);

  /// No description provided for @investmentNameOf.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, gold{Gold type} stock{Ticker} fund{Fund name} savings_deposit{Deposit name} real_estate{Property name} crypto{Coin name} other{Asset name}}'**
  String investmentNameOf(String kind);

  /// No description provided for @investmentGoldByChi.
  ///
  /// In en, this message translates to:
  /// **'Count by chỉ'**
  String get investmentGoldByChi;

  /// No description provided for @investmentGoldByLuong.
  ///
  /// In en, this message translates to:
  /// **'Count by lượng'**
  String get investmentGoldByLuong;

  /// No description provided for @investmentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get investmentQuantity;

  /// No description provided for @investmentUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, chi{chỉ} luong{lượng} share{shares} unit{units} coin{coins} other{}}'**
  String investmentUnit(String unit);

  /// No description provided for @investmentUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, chi{Price per chỉ} luong{Price per lượng} share{Price per share} unit{Price per unit} coin{Price per coin} other{Price}}'**
  String investmentUnitPrice(String unit);

  /// No description provided for @investmentBuyDate.
  ///
  /// In en, this message translates to:
  /// **'Buy date'**
  String get investmentBuyDate;

  /// No description provided for @investmentTotalMoney.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get investmentTotalMoney;

  /// No description provided for @investmentFromWallet.
  ///
  /// In en, this message translates to:
  /// **'Take from wallet'**
  String get investmentFromWallet;

  /// No description provided for @investmentWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String investmentWalletLeft(String amount);

  /// No description provided for @walletCreditDebt.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String walletCreditDebt(String amount);

  /// No description provided for @walletCreditAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available {amount}'**
  String walletCreditAvailable(String amount);

  /// No description provided for @investmentExisting.
  ///
  /// In en, this message translates to:
  /// **'Already held'**
  String get investmentExisting;

  /// No description provided for @investmentExistingHint.
  ///
  /// In en, this message translates to:
  /// **'Doesn’t take from a wallet'**
  String get investmentExistingHint;

  /// No description provided for @investmentNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get investmentNote;

  /// No description provided for @investmentSave.
  ///
  /// In en, this message translates to:
  /// **'Save investment'**
  String get investmentSave;

  /// No description provided for @investmentPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get investmentPurchasePrice;

  /// No description provided for @investmentAveragePrice.
  ///
  /// In en, this message translates to:
  /// **'Average price per {unit, select, chi{chi} luong{luong} share{share} unit{unit} coin{coin} other{unit}}'**
  String investmentAveragePrice(String unit);

  /// No description provided for @investmentDepositAmount.
  ///
  /// In en, this message translates to:
  /// **'Deposit amount'**
  String get investmentDepositAmount;

  /// No description provided for @investmentRate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate/year'**
  String get investmentRate;

  /// No description provided for @investmentDepositDate.
  ///
  /// In en, this message translates to:
  /// **'Deposit date'**
  String get investmentDepositDate;

  /// No description provided for @investmentMaturity.
  ///
  /// In en, this message translates to:
  /// **'Maturity date'**
  String get investmentMaturity;

  /// No description provided for @depositTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get depositTerm;

  /// No description provided for @depositTermMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} mo'**
  String depositTermMonths(int months);

  /// No description provided for @investmentPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get investmentPickDate;

  /// No description provided for @investmentHolding.
  ///
  /// In en, this message translates to:
  /// **'{kind} held'**
  String investmentHolding(String kind);

  /// No description provided for @investmentTradesHeader.
  ///
  /// In en, this message translates to:
  /// **'Buys'**
  String get investmentTradesHeader;

  /// No description provided for @investmentTradesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 buy} other{{count} buys}}'**
  String investmentTradesCount(int count);

  /// No description provided for @investmentTradesMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String investmentTradesMore(int count);

  /// No description provided for @investmentTradesLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get investmentTradesLess;

  /// No description provided for @investmentExistingTag.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get investmentExistingTag;

  /// No description provided for @investmentBuyMore.
  ///
  /// In en, this message translates to:
  /// **'Buy more'**
  String get investmentBuyMore;

  /// No description provided for @investmentSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get investmentSell;

  /// No description provided for @investmentUpdatePrice.
  ///
  /// In en, this message translates to:
  /// **'Update price'**
  String get investmentUpdatePrice;

  /// No description provided for @investmentPerUnit.
  ///
  /// In en, this message translates to:
  /// **'{price}/{unit}'**
  String investmentPerUnit(String price, String unit);

  /// No description provided for @investmentTradePrice.
  ///
  /// In en, this message translates to:
  /// **'Price {price}/{unit}'**
  String investmentTradePrice(String price, String unit);

  /// No description provided for @investmentTradeCost.
  ///
  /// In en, this message translates to:
  /// **'Cost {price}/{unit}'**
  String investmentTradeCost(String price, String unit);

  /// No description provided for @investmentExistingBox.
  ///
  /// In en, this message translates to:
  /// **'held'**
  String get investmentExistingBox;

  /// No description provided for @investmentSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get investmentSold;

  /// No description provided for @investmentSoldLine.
  ///
  /// In en, this message translates to:
  /// **'{quantity} · realized {gain}'**
  String investmentSoldLine(String quantity, String gain);

  /// No description provided for @investmentSoldGain.
  ///
  /// In en, this message translates to:
  /// **'Realized {gain}'**
  String investmentSoldGain(String gain);

  /// No description provided for @investmentSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell {name}'**
  String investmentSellTitle(String name);

  /// No description provided for @investmentHeld.
  ///
  /// In en, this message translates to:
  /// **'Holding {quantity}'**
  String investmentHeld(String quantity);

  /// No description provided for @investmentReceive.
  ///
  /// In en, this message translates to:
  /// **'You receive'**
  String get investmentReceive;

  /// No description provided for @investmentSellQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity to sell'**
  String get investmentSellQty;

  /// No description provided for @investmentSellPrice.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, chi{Sell price per chỉ} luong{Sell price per lượng} share{Sell price per share} unit{Sell price per unit} coin{Sell price per coin} other{Sell price}}'**
  String investmentSellPrice(String unit);

  /// No description provided for @investmentSellAll.
  ///
  /// In en, this message translates to:
  /// **'Sell all {quantity}'**
  String investmentSellAll(String quantity);

  /// No description provided for @investmentSellDate.
  ///
  /// In en, this message translates to:
  /// **'Sell date'**
  String get investmentSellDate;

  /// No description provided for @investmentToWallet.
  ///
  /// In en, this message translates to:
  /// **'Into wallet'**
  String get investmentToWallet;

  /// No description provided for @investmentRealized.
  ///
  /// In en, this message translates to:
  /// **'Realized {gain}'**
  String investmentRealized(String gain);

  /// No description provided for @investmentSellButton.
  ///
  /// In en, this message translates to:
  /// **'Sell {quantity} · {amount}'**
  String investmentSellButton(String quantity, String amount);

  /// No description provided for @investmentPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Price of {name}'**
  String investmentPriceTitle(String name);

  /// No description provided for @investmentPriceOne.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, chi{Price per chỉ} luong{Price per lượng} share{Price per share} unit{Price per unit} coin{Price per coin} other{Price}}'**
  String investmentPriceOne(String unit);

  /// No description provided for @investmentPricePrev.
  ///
  /// In en, this message translates to:
  /// **'Previous {price} · {date}'**
  String investmentPricePrev(String price, String date);

  /// No description provided for @investmentQuoteDate.
  ///
  /// In en, this message translates to:
  /// **'Quote date'**
  String get investmentQuoteDate;

  /// No description provided for @investmentSavePrice.
  ///
  /// In en, this message translates to:
  /// **'Save price'**
  String get investmentSavePrice;

  /// No description provided for @depositValueToday.
  ///
  /// In en, this message translates to:
  /// **'Amount deposited'**
  String get depositValueToday;

  /// No description provided for @depositPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get depositPrincipal;

  /// No description provided for @depositInterest.
  ///
  /// In en, this message translates to:
  /// **'Expected interest'**
  String get depositInterest;

  /// No description provided for @depositDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String depositDaysLeft(int count);

  /// No description provided for @depositMaturesOn.
  ///
  /// In en, this message translates to:
  /// **'Matures {date}'**
  String depositMaturesOn(String date);

  /// No description provided for @depositMaturedTag.
  ///
  /// In en, this message translates to:
  /// **'Matured'**
  String get depositMaturedTag;

  /// No description provided for @depositRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get depositRateLabel;

  /// No description provided for @depositRatePerYear.
  ///
  /// In en, this message translates to:
  /// **'{rate}/year'**
  String depositRatePerYear(String rate);

  /// No description provided for @depositMaturityLeft.
  ///
  /// In en, this message translates to:
  /// **'{date} · {days, plural, =1{1 day left} other{{days} days left}}'**
  String depositMaturityLeft(String date, int days);

  /// No description provided for @depositMatured.
  ///
  /// In en, this message translates to:
  /// **'{date} · matured'**
  String depositMatured(String date);

  /// No description provided for @depositWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw deposit'**
  String get depositWithdraw;

  /// No description provided for @depositEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get depositEdit;

  /// No description provided for @depositDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get depositDelete;

  /// No description provided for @depositReceive.
  ///
  /// In en, this message translates to:
  /// **'You receive'**
  String get depositReceive;

  /// No description provided for @depositWithdrawDate.
  ///
  /// In en, this message translates to:
  /// **'Withdraw date'**
  String get depositWithdrawDate;

  /// No description provided for @depositToWallet.
  ///
  /// In en, this message translates to:
  /// **'Into wallet'**
  String get depositToWallet;

  /// No description provided for @depositWithdrawButton.
  ///
  /// In en, this message translates to:
  /// **'Withdraw {amount}'**
  String depositWithdrawButton(String amount);

  /// No description provided for @depositDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this deposit?'**
  String get depositDeleteTitle;

  /// No description provided for @depositDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The deposit is removed and the principal goes back to the wallet it came from.'**
  String get depositDeleteBody;

  /// No description provided for @depositEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit deposit'**
  String get depositEditTitle;

  /// No description provided for @depositEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get depositEditSave;

  /// No description provided for @depositMaturityRow.
  ///
  /// In en, this message translates to:
  /// **'Matures'**
  String get depositMaturityRow;

  /// No description provided for @depositNoteRow.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get depositNoteRow;

  /// No description provided for @depositNoteNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get depositNoteNone;

  /// No description provided for @depositPayout.
  ///
  /// In en, this message translates to:
  /// **'Paid at maturity'**
  String get depositPayout;

  /// No description provided for @depositMaturedPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit matured'**
  String get depositMaturedPaidTitle;

  /// No description provided for @depositMaturedPaidBody.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount} was added to {wallet}.'**
  String depositMaturedPaidBody(String name, String amount, String wallet);

  /// No description provided for @depositMaturedChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit matured'**
  String get depositMaturedChoiceTitle;

  /// No description provided for @depositMaturedChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'{name} has matured and pays {amount} (principal and interest). Move it to a wallet or deposit it again?'**
  String depositMaturedChoiceBody(String name, String amount);

  /// No description provided for @depositMaturedToWallet.
  ///
  /// In en, this message translates to:
  /// **'Move to wallet'**
  String get depositMaturedToWallet;

  /// No description provided for @depositMaturedRenew.
  ///
  /// In en, this message translates to:
  /// **'Deposit again'**
  String get depositMaturedRenew;

  /// No description provided for @depositMaturedLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get depositMaturedLater;

  /// No description provided for @tradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {date}'**
  String tradeTitle(String date);

  /// No description provided for @tradeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · current value'**
  String tradeCardTitle(String name);

  /// No description provided for @tradeQuantityTimes.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String tradeQuantityTimes(String quantity, String price);

  /// No description provided for @tradeCurrentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price'**
  String get tradeCurrentPrice;

  /// No description provided for @tradeNoteRow.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get tradeNoteRow;

  /// No description provided for @tradeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tradeEdit;

  /// No description provided for @tradeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tradeDelete;

  /// No description provided for @tradeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit buy'**
  String get tradeEditTitle;

  /// No description provided for @tradeDeleteLink.
  ///
  /// In en, this message translates to:
  /// **'Delete this buy'**
  String get tradeDeleteLink;

  /// No description provided for @tradeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete buy {date}?'**
  String tradeDeleteTitle(String date);

  /// No description provided for @tradeDeleteLine.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {name}'**
  String tradeDeleteLine(String quantity, String name);

  /// No description provided for @tradeRefund.
  ///
  /// In en, this message translates to:
  /// **'Back to {wallet}'**
  String tradeRefund(String wallet);

  /// No description provided for @tradeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete buy'**
  String get tradeDeleteConfirm;

  /// No description provided for @tradeKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get tradeKeep;

  /// No description provided for @tradeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get tradeSave;

  /// No description provided for @tradePriceRow.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get tradePriceRow;

  /// No description provided for @serverConfigErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings did not load'**
  String get serverConfigErrorTitle;

  /// No description provided for @serverConfigErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get serverConfigErrorMessage;

  /// No description provided for @commonAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get commonAnd;

  /// No description provided for @autoSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto suggestions'**
  String get autoSuggestTitle;

  /// No description provided for @autoSuggestOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get autoSuggestOn;

  /// No description provided for @autoSuggestOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get autoSuggestOff;

  /// No description provided for @autoSuggestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Categories, insights, forecasts'**
  String get autoSuggestSubtitle;

  /// No description provided for @autoSuggestPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Worked out from your records only, never sent elsewhere.'**
  String get autoSuggestPrivacy;

  /// No description provided for @autoSuggestMerchants.
  ///
  /// In en, this message translates to:
  /// **'Remembered shops · {count}'**
  String autoSuggestMerchants(int count);

  /// No description provided for @autoSuggestForget.
  ///
  /// In en, this message translates to:
  /// **'Forget {merchant}'**
  String autoSuggestForget(String merchant);

  /// No description provided for @autoSuggestClear.
  ///
  /// In en, this message translates to:
  /// **'Delete learned data'**
  String get autoSuggestClear;

  /// No description provided for @autoSuggestClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete learned data?'**
  String get autoSuggestClearTitle;

  /// No description provided for @autoSuggestClearBody.
  ///
  /// In en, this message translates to:
  /// **'{count} remembered shops will be deleted. Your transactions stay as they are.'**
  String autoSuggestClearBody(int count);

  /// No description provided for @autoSuggestDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get autoSuggestDelete;

  /// No description provided for @autoSuggestError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get autoSuggestError;

  /// No description provided for @autoSuggestSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String autoSuggestSeeAll(int count);

  /// No description provided for @txSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'File under {category}?'**
  String txSuggestTitle(String category);

  /// No description provided for @txSuggestHistory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Same as last time here} other{Same as {count} times before here}}'**
  String txSuggestHistory(int count);

  /// No description provided for @txSuggestUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get txSuggestUse;

  /// No description provided for @importFilterSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested {count}'**
  String importFilterSuggested(int count);

  /// No description provided for @importSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'Categories guessed from the shop. Tap to change.'**
  String get importSuggestHint;

  /// No description provided for @importPickSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Change category'**
  String get importPickSheetLabel;

  /// No description provided for @importPickSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get importPickSuggested;

  /// No description provided for @importPickOther.
  ///
  /// In en, this message translates to:
  /// **'Or pick another category'**
  String get importPickOther;

  /// No description provided for @importApplySame.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply to 1 item here} other{Apply to {count} items here}}'**
  String importApplySame(int count);

  /// No description provided for @importApplySameHint.
  ///
  /// In en, this message translates to:
  /// **'{merchant} items in this file'**
  String importApplySameHint(String merchant);

  /// No description provided for @importPickDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importPickDone;

  /// No description provided for @insightsSettings.
  ///
  /// In en, this message translates to:
  /// **'Suggestion settings'**
  String get insightsSettings;

  /// No description provided for @insightsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get insightsEyebrow;

  /// No description provided for @insightsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See insights} other{See all {count}}}'**
  String insightsSeeAll(int count);

  /// No description provided for @insightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing stands out yet'**
  String get insightsEmpty;

  /// No description provided for @insightsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record a few more days to compare with last month.'**
  String get insightsEmptyBody;

  /// No description provided for @insightBudgetCategory.
  ///
  /// In en, this message translates to:
  /// **'{category} has used {percent}% of its budget'**
  String insightBudgetCategory(String category, int percent);

  /// No description provided for @insightBudgetMonth.
  ///
  /// In en, this message translates to:
  /// **'This month\'s spending has used {percent}% of the budget'**
  String insightBudgetMonth(int percent);

  /// No description provided for @insightDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String insightDaysLeft(int count);

  /// No description provided for @insightOutlier.
  ///
  /// In en, this message translates to:
  /// **'{amount} at {place} is {times} times your usual'**
  String insightOutlier(String amount, String place, int times);

  /// No description provided for @insightCategoryUp.
  ///
  /// In en, this message translates to:
  /// **'{category} is up {percent}% on the same days last month'**
  String insightCategoryUp(String category, int percent);

  /// No description provided for @insightCategoryDown.
  ///
  /// In en, this message translates to:
  /// **'{category} is down {percent}% on the same days last month'**
  String insightCategoryDown(String category, int percent);

  /// No description provided for @insightCategoryMore.
  ///
  /// In en, this message translates to:
  /// **'{category} is higher this month than last month'**
  String insightCategoryMore(String category);

  /// No description provided for @insightCategoryLess.
  ///
  /// In en, this message translates to:
  /// **'{category} is lower this month than last month'**
  String insightCategoryLess(String category);

  /// No description provided for @insightTrendUp.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Spending on day 1 is {percent}% higher than last month} other{Spending in the first {days} days is {percent}% higher than last month}}'**
  String insightTrendUp(int days, int percent);

  /// No description provided for @insightTrendDown.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Spending on day 1 is {percent}% lower than last month} other{Spending in the first {days} days is {percent}% lower than last month}}'**
  String insightTrendDown(int days, int percent);

  /// No description provided for @insightTrendMore.
  ///
  /// In en, this message translates to:
  /// **'Spending this month is higher than last month'**
  String get insightTrendMore;

  /// No description provided for @insightTrendLess.
  ///
  /// In en, this message translates to:
  /// **'Spending this month is lower than last month'**
  String get insightTrendLess;

  /// No description provided for @insightThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get insightThisMonth;

  /// No description provided for @insightLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get insightLastMonth;

  /// No description provided for @insightThisOne.
  ///
  /// In en, this message translates to:
  /// **'This one'**
  String get insightThisOne;

  /// No description provided for @insightUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get insightUsual;

  /// No description provided for @spendForecastSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String spendForecastSpent(String amount);

  /// No description provided for @spendForecastBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String spendForecastBudget(String amount);

  /// No description provided for @spendForecastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get spendForecastToday;

  /// No description provided for @spendForecastLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get spendForecastLastMonth;

  /// No description provided for @spendForecastChart.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Spent {spent} after 1 day, about {forecast} by month end} other{Spent {spent} after {days} days, about {forecast} by month end}}'**
  String spendForecastChart(int days, String spent, String forecast);

  /// No description provided for @spendForecastChartBudget.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Spent {spent} after 1 day, about {forecast} by month end, budget {budget}} other{Spent {spent} after {days} days, about {forecast} by month end, budget {budget}}}'**
  String spendForecastChartBudget(
    int days,
    String spent,
    String forecast,
    String budget,
  );

  /// No description provided for @spendForecastExcludedChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get spendForecastExcludedChange;

  /// No description provided for @spendDueLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {date}'**
  String spendDueLine(String name, String date);

  /// No description provided for @spendPerDayFormula.
  ///
  /// In en, this message translates to:
  /// **'{amount} × {days} days'**
  String spendPerDayFormula(String amount, int days);

  /// No description provided for @goalForecastPace.
  ///
  /// In en, this message translates to:
  /// **'At your recent pace'**
  String get goalForecastPace;

  /// No description provided for @goalForecastExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected by {month}'**
  String goalForecastExpected(String month);

  /// No description provided for @goalForecastLate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month late} other{{count} months late}}'**
  String goalForecastLate(int count);

  /// No description provided for @goalForecastEarly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month early} other{{count} months early}}'**
  String goalForecastEarly(int count);

  /// No description provided for @goalForecastOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get goalForecastOnTime;

  /// No description provided for @goalForecastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get goalForecastToday;

  /// No description provided for @goalForecastDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get goalForecastDue;

  /// No description provided for @goalForecastWhen.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get goalForecastWhen;

  /// No description provided for @goalForecastAverage.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{You put in {amount} last month.} other{You put in {amount} a month on average over the last {months} months.}}'**
  String goalForecastAverage(int months, String amount);

  /// No description provided for @goalForecastCatchUp.
  ///
  /// In en, this message translates to:
  /// **'Put in {amount} a month to make it on time.'**
  String goalForecastCatchUp(String amount);

  /// No description provided for @goalForecastNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to estimate yet'**
  String get goalForecastNotYet;

  /// No description provided for @goalForecastNotYetBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first contribution to see when you\'ll get there.'**
  String get goalForecastNotYetBody;

  /// No description provided for @goalForecastPastMonthsBody.
  ///
  /// In en, this message translates to:
  /// **'The date uses past months\' contributions, not this month\'s yet.'**
  String get goalForecastPastMonthsBody;

  /// No description provided for @goalDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get goalDue;

  /// No description provided for @homeNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get homeNetWorth;

  /// No description provided for @homeNetWorthChange.
  ///
  /// In en, this message translates to:
  /// **'{change} this month'**
  String homeNetWorthChange(String change);

  /// No description provided for @homeAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get homeAssets;

  /// No description provided for @homeDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get homeDebts;

  /// No description provided for @homeAssetsInvestShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% invested'**
  String homeAssetsInvestShare(int percent);

  /// No description provided for @homeAssetsWallets.
  ///
  /// In en, this message translates to:
  /// **'In {count} wallets'**
  String homeAssetsWallets(int count);

  /// No description provided for @homeDebtsShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of assets'**
  String homeDebtsShare(int percent);

  /// No description provided for @homeDebtsShareOver.
  ///
  /// In en, this message translates to:
  /// **'Over 10× assets'**
  String get homeDebtsShareOver;

  /// No description provided for @homeDebtsNone.
  ///
  /// In en, this message translates to:
  /// **'No debts'**
  String get homeDebtsNone;

  /// No description provided for @homeAssetsBreakdownHint.
  ///
  /// In en, this message translates to:
  /// **'See breakdown'**
  String get homeAssetsBreakdownHint;

  /// No description provided for @homeAssetsPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assets include'**
  String get homeAssetsPartsTitle;

  /// No description provided for @homeDebtsPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts include'**
  String get homeDebtsPartsTitle;

  /// No description provided for @homePartLent.
  ///
  /// In en, this message translates to:
  /// **'Money lent'**
  String get homePartLent;

  /// No description provided for @homePartCards.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get homePartCards;

  /// No description provided for @homePartLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get homePartLoans;

  /// No description provided for @homePartBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Money borrowed'**
  String get homePartBorrowed;

  /// No description provided for @homePartsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get homePartsTotal;

  /// No description provided for @homeMonthSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String homeMonthSpent(String month);

  /// No description provided for @homeMonthLeftLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String homeMonthLeftLine(String amount);

  /// No description provided for @homeMonthOverLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String homeMonthOverLine(String amount);

  /// No description provided for @homeMonthPerDay.
  ///
  /// In en, this message translates to:
  /// **'About {amount}/day'**
  String homeMonthPerDay(String amount);

  /// No description provided for @paceShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough money'**
  String get paceShort;

  /// No description provided for @paceOver.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get paceOver;

  /// No description provided for @paceLikelyOver.
  ///
  /// In en, this message translates to:
  /// **'Likely over'**
  String get paceLikelyOver;

  /// No description provided for @paceFast.
  ///
  /// In en, this message translates to:
  /// **'A bit fast'**
  String get paceFast;

  /// No description provided for @paceOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get paceOnTrack;

  /// No description provided for @paceForecastShare.
  ///
  /// In en, this message translates to:
  /// **'Month forecast {percent}%'**
  String paceForecastShare(String percent);

  /// No description provided for @paceForecastOver.
  ///
  /// In en, this message translates to:
  /// **'Forecast {percent}% over'**
  String paceForecastOver(String percent);

  /// No description provided for @paceForecastOverTop.
  ///
  /// In en, this message translates to:
  /// **'Forecast {percent}% over, mostly {category}'**
  String paceForecastOverTop(String percent, String category);

  /// No description provided for @homeMonthUsed.
  ///
  /// In en, this message translates to:
  /// **'used'**
  String get homeMonthUsed;

  /// No description provided for @homeMonthSetBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get homeMonthSetBudget;

  /// No description provided for @homeMonthSeeCategories.
  ///
  /// In en, this message translates to:
  /// **'See by category'**
  String get homeMonthSeeCategories;

  /// No description provided for @spendingScreen.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get spendingScreen;

  /// No description provided for @spendingTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} spending'**
  String spendingTitle(String month);

  /// No description provided for @spendingSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spendingSpent;

  /// No description provided for @spendingOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over by'**
  String get spendingOverBy;

  /// No description provided for @spendingPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get spendingPerDay;

  /// No description provided for @spendingDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get spendingDaysLeft;

  /// No description provided for @spendingOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of spending'**
  String spendingOfTotal(String percent);

  /// No description provided for @spendingBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'Budget left'**
  String get spendingBudgetLeft;

  /// No description provided for @spendingOfBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the {amount} budget'**
  String spendingOfBudgetAmount(String percent, String amount);

  /// No description provided for @spendingFromWallet.
  ///
  /// In en, this message translates to:
  /// **'from your wallet money'**
  String get spendingFromWallet;

  /// No description provided for @spendingForecastMonth.
  ///
  /// In en, this message translates to:
  /// **'Month forecast'**
  String get spendingForecastMonth;

  /// No description provided for @spendingExcluded.
  ///
  /// In en, this message translates to:
  /// **'Not counted: {name} {amount}'**
  String spendingExcluded(String name, String amount);

  /// No description provided for @spendingOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the {amount} limit'**
  String spendingOfLimit(String percent, String amount);

  /// No description provided for @spendingAllCategories.
  ///
  /// In en, this message translates to:
  /// **'See all {count} categories'**
  String spendingAllCategories(int count);

  /// No description provided for @spendingEditBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get spendingEditBudget;

  /// No description provided for @spendingShortMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} forecast'**
  String spendingShortMonth(String month);

  /// No description provided for @spendingShortAmount.
  ///
  /// In en, this message translates to:
  /// **'About {amount} short'**
  String spendingShortAmount(String amount);

  /// No description provided for @spendingShortBefore.
  ///
  /// In en, this message translates to:
  /// **'At your current pace your wallets run out on {date}, before the {due} due date.'**
  String spendingShortBefore(String date, String due);

  /// No description provided for @spendingShortOn.
  ///
  /// In en, this message translates to:
  /// **'At your current pace your wallets will not cover the {due} due date.'**
  String spendingShortOn(String due);

  /// No description provided for @spendingShortFrom.
  ///
  /// In en, this message translates to:
  /// **'At your current pace your wallets run out on {date}.'**
  String spendingShortFrom(String date);

  /// No description provided for @spendingShortWallet.
  ///
  /// In en, this message translates to:
  /// **'In wallets'**
  String get spendingShortWallet;

  /// No description provided for @spendingShortIncome.
  ///
  /// In en, this message translates to:
  /// **'Coming in'**
  String get spendingShortIncome;

  /// No description provided for @spendingShortDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String spendingShortDue(String date);

  /// No description provided for @spendingShortDues.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get spendingShortDues;

  /// No description provided for @spendingShortMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more} other{{count} more}}'**
  String spendingShortMore(int count);

  /// No description provided for @spendingShortDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily spending'**
  String get spendingShortDaily;

  /// No description provided for @spendingShortDailyLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} × {days} days left'**
  String spendingShortDailyLeft(String amount, int days);

  /// No description provided for @spendingShortTotal.
  ///
  /// In en, this message translates to:
  /// **'Short by about'**
  String get spendingShortTotal;

  /// No description provided for @spendingShortCalendar.
  ///
  /// In en, this message translates to:
  /// **'See due dates'**
  String get spendingShortCalendar;

  /// No description provided for @spendingShortAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get spendingShortAddIncome;

  /// No description provided for @spendForecastEnd.
  ///
  /// In en, this message translates to:
  /// **'Forecast {amount}'**
  String spendForecastEnd(String amount);

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get spendingByCategory;

  /// No description provided for @spendingNoBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'No budget this month'**
  String get spendingNoBudgetTitle;

  /// No description provided for @spendingNoBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'Set a budget to keep your spending in check.'**
  String get spendingNoBudgetBody;

  /// No description provided for @spendingMakeBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get spendingMakeBudget;

  /// No description provided for @spendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent this month yet'**
  String get spendingEmpty;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'To pay soon'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} until {date}'**
  String homeUpcomingCount(int count, String date);

  /// No description provided for @homeUpcomingDays.
  ///
  /// In en, this message translates to:
  /// **'{name} in {days} days'**
  String homeUpcomingDays(String name, int days);

  /// No description provided for @homeUpcomingToday.
  ///
  /// In en, this message translates to:
  /// **'{name} today'**
  String homeUpcomingToday(String name);

  /// No description provided for @homeUpcomingOverdue.
  ///
  /// In en, this message translates to:
  /// **'{name} overdue'**
  String homeUpcomingOverdue(String name);

  /// No description provided for @homeUpcomingRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get homeUpcomingRecurring;

  /// No description provided for @homeCardUsed.
  ///
  /// In en, this message translates to:
  /// **'used'**
  String get homeCardUsed;

  /// No description provided for @homeCardDue.
  ///
  /// In en, this message translates to:
  /// **'{name} · due {date}'**
  String homeCardDue(String name, String date);

  /// No description provided for @homeGoalsTile.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get homeGoalsTile;

  /// No description provided for @homeInvestTile.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get homeInvestTile;

  /// No description provided for @homeInvestGain.
  ///
  /// In en, this message translates to:
  /// **'Gain {amount}'**
  String homeInvestGain(String amount);

  /// No description provided for @homeInvestVsCost.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String homeInvestVsCost(String amount);

  /// No description provided for @homeInvestLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss {amount}'**
  String homeInvestLoss(String amount);

  /// No description provided for @authLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link is not valid. Open the link in your email again.'**
  String get authLinkInvalid;

  /// No description provided for @authLinkSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password?'**
  String get authLinkSignOutTitle;

  /// No description provided for @authLinkSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out of this device to set a new password. Your data stays in your account.'**
  String get authLinkSignOutBody;

  /// No description provided for @authLinkSignOutUnsynced.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out of this device to set a new password. Changes not yet synced on this device will be lost.'**
  String get authLinkSignOutUnsynced;

  /// No description provided for @authLinkSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get authLinkSignOutConfirm;

  /// No description provided for @authLinkSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Try opening the link in your email again.'**
  String get authLinkSignOutFailed;

  /// No description provided for @authRequestNewLink.
  ///
  /// In en, this message translates to:
  /// **'Request a new link'**
  String get authRequestNewLink;

  /// No description provided for @authLinkExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Link expired'**
  String get authLinkExpiredTitle;

  /// No description provided for @authLinkExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'A password reset link works once and for 30 minutes. Request a new one.'**
  String get authLinkExpiredBody;

  /// No description provided for @setupWalletsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wallets'**
  String get setupWalletsTitle;

  /// No description provided for @setupWalletsHeading.
  ///
  /// In en, this message translates to:
  /// **'Set up wallets and accounts'**
  String get setupWalletsHeading;

  /// No description provided for @setupWalletsPickType.
  ///
  /// In en, this message translates to:
  /// **'Pick a wallet type'**
  String get setupWalletsPickType;

  /// No description provided for @setupWalletsAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add another wallet'**
  String get setupWalletsAddMore;

  /// No description provided for @setupWalletsNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Add at least one wallet to continue.'**
  String get setupWalletsNeedOne;

  /// No description provided for @setupWalletsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setupWalletsDone;

  /// No description provided for @setupWalletsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wallet} other{{count} wallets}} in total'**
  String setupWalletsTotal(int count);

  /// No description provided for @importOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring in records from your old app or notes'**
  String get importOfferTitle;

  /// No description provided for @importOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your spending history; wallet balances stay as you just entered them.'**
  String get importOfferBody;

  /// No description provided for @importOfferOther.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets, other notes'**
  String get importOfferOther;

  /// No description provided for @importOfferOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Save as a CSV file'**
  String get importOfferOtherHint;

  /// No description provided for @importOfferFileHeading.
  ///
  /// In en, this message translates to:
  /// **'The file needs'**
  String get importOfferFileHeading;

  /// No description provided for @importOfferRuleCsv.
  ///
  /// In en, this message translates to:
  /// **'A CSV file, up to {rows} rows at a time'**
  String importOfferRuleCsv(String rows);

  /// No description provided for @importOfferRuleColumns.
  ///
  /// In en, this message translates to:
  /// **'A date and an amount on each row'**
  String get importOfferRuleColumns;

  /// No description provided for @importOfferRuleOptional.
  ///
  /// In en, this message translates to:
  /// **'Type, category, wallet: optional'**
  String get importOfferRuleOptional;

  /// No description provided for @importOfferRuleDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Items already here are skipped'**
  String get importOfferRuleDuplicates;

  /// No description provided for @importOfferStart.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importOfferStart;

  /// No description provided for @importOfferSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get importOfferSkip;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal data'**
  String get consentTitle;

  /// No description provided for @consentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The data we use'**
  String get consentSubtitle;

  /// No description provided for @consentFinancialTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial data'**
  String get consentFinancialTitle;

  /// No description provided for @consentNecessary.
  ///
  /// In en, this message translates to:
  /// **'Necessary'**
  String get consentNecessary;

  /// No description provided for @consentFinancialBody.
  ///
  /// In en, this message translates to:
  /// **'To record your spending, work out balances, budgets and reports for you. Never sold, no ads.'**
  String get consentFinancialBody;

  /// No description provided for @consentOptionalHeader.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get consentOptionalHeader;

  /// No description provided for @consentSmartTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart suggestions'**
  String get consentSmartTitle;

  /// No description provided for @consentSmartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remembers shops, forecasts spending'**
  String get consentSmartSubtitle;

  /// No description provided for @consentImproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Improve the app'**
  String get consentImproveTitle;

  /// No description provided for @consentImproveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send anonymous crash reports'**
  String get consentImproveSubtitle;

  /// No description provided for @consentReadPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get consentReadPolicy;

  /// No description provided for @consentLegalBasis.
  ///
  /// In en, this message translates to:
  /// **'Under the 2025 Personal Data Protection Law and Decree 356/2025/ND-CP'**
  String get consentLegalBasis;

  /// No description provided for @consentWithdrawHint.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw this in Me → Privacy'**
  String get consentWithdrawHint;

  /// No description provided for @consentAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get consentAgree;

  /// No description provided for @consentDecline.
  ///
  /// In en, this message translates to:
  /// **'I don\'t agree'**
  String get consentDecline;

  /// No description provided for @consentDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Not agreeing?'**
  String get consentDeclineTitle;

  /// No description provided for @consentDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'Freeva needs your financial data to work.'**
  String get consentDeclineBody;

  /// No description provided for @consentReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get consentReview;

  /// No description provided for @consentSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get consentSignOut;

  /// No description provided for @consentDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get consentDeleteAccount;

  /// No description provided for @consentSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get consentSaveError;

  /// No description provided for @consentLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get consentLoadErrorTitle;

  /// No description provided for @consentLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get consentLoadErrorBody;

  /// No description provided for @privacyGroupAllow.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get privacyGroupAllow;

  /// No description provided for @privacyAgreedOn.
  ///
  /// In en, this message translates to:
  /// **'Agreed {date}'**
  String privacyAgreedOn(String date);

  /// No description provided for @privacySwitchedOnSince.
  ///
  /// In en, this message translates to:
  /// **'On since {date}'**
  String privacySwitchedOnSince(String date);

  /// No description provided for @privacySwitchedOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get privacySwitchedOff;

  /// No description provided for @privacyGroupData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privacyGroupData;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop allowing data processing'**
  String get privacyStop;

  /// No description provided for @privacySwitchedOffToast.
  ///
  /// In en, this message translates to:
  /// **'{name} turned off'**
  String privacySwitchedOffToast(String name);

  /// No description provided for @privacyForgetLearned.
  ///
  /// In en, this message translates to:
  /// **'Delete learned data'**
  String get privacyForgetLearned;

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop allowing data processing?'**
  String get withdrawTitle;

  /// No description provided for @withdrawBody.
  ///
  /// In en, this message translates to:
  /// **'Freeva will stop using your data. Your account and data are kept, and you can allow it again later.'**
  String get withdrawBody;

  /// No description provided for @withdrawExportFirst.
  ///
  /// In en, this message translates to:
  /// **'Export data first'**
  String get withdrawExportFirst;

  /// No description provided for @withdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop allowing'**
  String get withdrawConfirm;

  /// No description provided for @pausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Freeva is paused'**
  String get pausedTitle;

  /// No description provided for @pausedBody.
  ///
  /// In en, this message translates to:
  /// **'You stopped allowing data processing. Your data is kept as it is.'**
  String get pausedBody;

  /// No description provided for @pausedAllowAgain.
  ///
  /// In en, this message translates to:
  /// **'Allow again'**
  String get pausedAllowAgain;

  /// No description provided for @pausedExport.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get pausedExport;

  /// No description provided for @quickActionExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get quickActionExpense;

  /// No description provided for @quickActionIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get quickActionIncome;

  /// Line under the logo on the full-screen loading screen shown while the app opens.
  ///
  /// In en, this message translates to:
  /// **'Your journey to financial freedom.'**
  String get loadingTagline;

  /// Small status next to the loader on the full-screen loading screen.
  ///
  /// In en, this message translates to:
  /// **'Loading your data'**
  String get loadingData;

  /// No description provided for @passwordLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue'**
  String get passwordLockSubtitle;

  /// No description provided for @socialLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue'**
  String get socialLockSubtitle;

  /// No description provided for @lockOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get lockOtherAccount;

  /// No description provided for @lockSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out to create a new account?'**
  String get lockSignOutTitle;

  /// No description provided for @lockSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in to this account later.'**
  String get lockSignOutBody;

  /// No description provided for @lockSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get lockSignOutConfirm;

  /// No description provided for @authOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the account already used on this phone.'**
  String get authOtherAccount;

  /// No description provided for @categorySubTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get categorySubTitle;

  /// No description provided for @categorySubAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subcategory'**
  String get categorySubAdd;

  /// No description provided for @categorySubEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit subcategory'**
  String get categorySubEdit;

  /// No description provided for @categorySubSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get categorySubSave;

  /// No description provided for @categoryEmojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Your emoji'**
  String get categoryEmojiLabel;

  /// No description provided for @categoryEmojiHint.
  ///
  /// In en, this message translates to:
  /// **'Or type your own emoji'**
  String get categoryEmojiHint;

  /// No description provided for @creditPaidPeriod.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get creditPaidPeriod;

  /// No description provided for @creditNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get creditNextDue;

  /// No description provided for @creditNextDueOn.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String creditNextDueOn(String date);

  /// No description provided for @creditOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get creditOverdue;

  /// No description provided for @walletPaidPeriod.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get walletPaidPeriod;

  /// No description provided for @walletOverdue.
  ///
  /// In en, this message translates to:
  /// **'overdue {date}'**
  String walletOverdue(String date);

  /// No description provided for @homeCardPaid.
  ///
  /// In en, this message translates to:
  /// **'{name} · paid'**
  String homeCardPaid(String name);

  /// No description provided for @homeCardOverdue.
  ///
  /// In en, this message translates to:
  /// **'{name} · overdue {date}'**
  String homeCardOverdue(String name, String date);

  /// No description provided for @offlineUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'No connection. Use your phone lock to open Freeva'**
  String get offlineUnlockReason;

  /// No description provided for @passwordLockWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get passwordLockWrong;

  /// No description provided for @categoryEmojiValue.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get categoryEmojiValue;

  /// No description provided for @notifyInboxEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notifyInboxEarlier;

  /// No description provided for @notifyInboxSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notifyInboxSettings;

  /// No description provided for @notifyInboxChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what to be notified about'**
  String get notifyInboxChoose;

  /// No description provided for @notifyInboxUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifyInboxUnread;

  /// No description provided for @notifyInboxCardDueNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is due soon'**
  String notifyInboxCardDueNamed(String name);

  /// No description provided for @notifyInboxCardPayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} by {date}.'**
  String notifyInboxCardPayBy(String amount, String date);

  /// No description provided for @notifyInboxCardDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}.'**
  String notifyInboxCardDueOn(String date);

  /// No description provided for @notifyInboxCardOwed.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}, due {date}.'**
  String notifyInboxCardOwed(String amount, String date);

  /// No description provided for @notifyInboxCardPaid.
  ///
  /// In en, this message translates to:
  /// **'The statement due {date} is paid.'**
  String notifyInboxCardPaid(String date);

  /// No description provided for @notifyInboxCardNearLimitNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is near its limit'**
  String notifyInboxCardNearLimitNamed(String name);

  /// No description provided for @notifyInboxCardHighDebtNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} has a high balance'**
  String notifyInboxCardHighDebtNamed(String name);

  /// No description provided for @notifyInboxCardUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the limit used.'**
  String notifyInboxCardUsed(String percent);

  /// No description provided for @notifyInboxBillDueNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} due {date}'**
  String notifyInboxBillDueNamed(String name, String date);

  /// No description provided for @notifyInboxBillOverdueNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is overdue'**
  String notifyInboxBillOverdueNamed(String name);

  /// No description provided for @notifyInboxAbout.
  ///
  /// In en, this message translates to:
  /// **'About {amount}'**
  String notifyInboxAbout(String amount);

  /// No description provided for @notifyInboxBillDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {days, plural, =0{due today} =1{1 day left} other{{days} days left}}'**
  String notifyInboxBillDaysLeft(String amount, int days);

  /// No description provided for @notifyInboxBillDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String notifyInboxBillDaysLate(String amount, int days);

  /// No description provided for @notifyInboxAmountDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} · due {date}'**
  String notifyInboxAmountDue(String amount, String date);

  /// No description provided for @notifyInboxRecurringNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} runs soon'**
  String notifyInboxRecurringNamed(String name);

  /// No description provided for @notifyInboxRecurringAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} · runs on {date}'**
  String notifyInboxRecurringAmount(String amount, String date);

  /// No description provided for @notifyInboxDebtLentDue.
  ///
  /// In en, this message translates to:
  /// **'{name} is due to pay you'**
  String notifyInboxDebtLentDue(String name);

  /// No description provided for @notifyInboxDebtLentOverdue.
  ///
  /// In en, this message translates to:
  /// **'{name} is late paying you'**
  String notifyInboxDebtLentOverdue(String name);

  /// No description provided for @notifyInboxDebtBorrowedDue.
  ///
  /// In en, this message translates to:
  /// **'Payment to {name} is due soon'**
  String notifyInboxDebtBorrowedDue(String name);

  /// No description provided for @notifyInboxDebtBorrowedOverdue.
  ///
  /// In en, this message translates to:
  /// **'Payment to {name} is overdue'**
  String notifyInboxDebtBorrowedOverdue(String name);

  /// No description provided for @notifyInboxDebtLentBody.
  ///
  /// In en, this message translates to:
  /// **'Owes you {amount} · due {date}'**
  String notifyInboxDebtLentBody(String amount, String date);

  /// No description provided for @notifyInboxDebtBorrowedBody.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount} · due {date}'**
  String notifyInboxDebtBorrowedBody(String amount, String date);

  /// No description provided for @notifyInboxBudgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}.'**
  String notifyInboxBudgetSpent(String spent, String limit);
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'vi':
      return SVi();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
