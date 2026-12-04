import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../auth/data/auth_api.dart';
import '../domain/faq.dart';
import 'faq_vault.dart';

/// Public `GET /v1/faq?placement=app` (no session needed), last copy kept per
/// language so the screen opens offline.
@LazySingleton(as: FaqRepository)
class FaqRepositoryImpl implements FaqRepository {
  FaqRepositoryImpl(this._api, this._vault);

  final AuthApi _api;
  final FaqVault _vault;

  @override
  Future<List<FaqEntry>?> readCached(String locale) async {
    try {
      final raw = await _vault.read(locale);
      return raw == null ? null : FaqEntry.listFromJson(jsonDecode(raw));
    } on Object {
      // A broken copy is the same as no copy: the next fetch replaces it.
      return null;
    }
  }

  @override
  Future<List<FaqEntry>?> fetch(String locale) async {
    final List<FaqEntry> items;
    try {
      final json = await _api.request(
        'GET',
        'faq?placement=app&locale=${locale == 'en' ? 'en' : 'vi'}',
      );
      items = FaqEntry.listFromJson(json);
    } on Object {
      return null;
    }
    try {
      await _vault.write(
        locale,
        jsonEncode({
          'items': [for (final item in items) item.toJson()],
        }),
      );
    } on Object {
      // Not saved: the list still shows now and is fetched again next time.
    }
    return items;
  }
}
