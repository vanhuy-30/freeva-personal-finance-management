import 'decor_tier_rules.dart';

abstract class PhoneTraits {
  /// Null when the platform cannot tell.
  Future<PhoneSpecs?> specs();

  /// The phone's region ("VN"); null when unset.
  String? region();

  /// Battery saver is on or the phone is hot.
  Future<bool> saving();
}
