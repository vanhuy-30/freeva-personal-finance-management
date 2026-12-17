/// Consent text version this build shows. Must match the server's
/// `CONSENT_VERSION` (docs/architecture/consent.md); a different one from the
/// server makes `status` come back as `required`.
const consentVersion = '2027-01';

/// `required`: ask on the consent screen. `active`: agreed to this version.
/// `paused`: the person stopped allowing processing; data is kept, not used.
enum ConsentStatus { required, active, paused }

/// The two switches. Core consent has none: it is agreed once, withdrawn whole.
enum ConsentPurpose {
  autoSuggest('auto_suggest'),
  diagnostics('diagnostics');

  const ConsentPurpose(this.wire);
  final String wire;
}

class ConsentChoice {
  const ConsentChoice({required this.granted, this.at});
  final bool granted;

  /// When the latest answer was recorded; null if never asked.
  final DateTime? at;
}

class ConsentState {
  const ConsentState({
    required this.version,
    required this.status,
    required this.core,
    required this.autoSuggest,
    required this.diagnostics,
  });
  final String version;
  final ConsentStatus status;
  final ConsentChoice core;
  final ConsentChoice autoSuggest;
  final ConsentChoice diagnostics;

  ConsentChoice choice(ConsentPurpose purpose) => switch (purpose) {
    ConsentPurpose.autoSuggest => autoSuggest,
    ConsentPurpose.diagnostics => diagnostics,
  };
}
