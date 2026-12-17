/// A shortcut that opens the record screen: the home-screen widget buttons and
/// the app-icon shortcuts both turn into one of these.
///
/// The link carries no data and no secret, so unlike [AuthLink] it may be logged
/// and replayed; it only chooses which side of the ledger the form starts on.
enum QuickRecordLink {
  expense,
  income;

  /// Where the router opens it. Expense is the form's default type.
  String get location => switch (this) {
    expense => '/record',
    income => '/record?type=income',
  };

  /// The URL a widget button or shortcut uses.
  Uri get uri => switch (this) {
    expense => Uri(scheme: QuickRecordLinkParser.scheme, host: 'record'),
    income => Uri(
      scheme: QuickRecordLinkParser.scheme,
      host: 'record',
      queryParameters: {'type': 'income'},
    ),
  };
}

/// Turns a URI the OS handed to the app into a [QuickRecordLink].
///
/// Accepts only `freeva://record` and `freeva://record?type=income|expense`.
/// Anything else (another host, a path, an unknown type) is not ours.
abstract final class QuickRecordLinkParser {
  static const scheme = 'freeva';
  static const host = 'record';

  /// The link for [uri], or null when it is not a quick-record link.
  static QuickRecordLink? parse(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) return null;
    if (uri.host.toLowerCase() != host) return null;
    if (uri.pathSegments.any((s) => s.isNotEmpty)) return null;
    return switch (uri.queryParameters['type']?.toLowerCase()) {
      null || 'expense' => QuickRecordLink.expense,
      'income' => QuickRecordLink.income,
      _ => null,
    };
  }
}
