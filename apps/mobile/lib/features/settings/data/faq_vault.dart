import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/secure_storage_factory.dart';

abstract class FaqVault {
  Future<String?> read(String locale);
  Future<void> write(String locale, String value);
}

@LazySingleton(as: FaqVault)
class SecureFaqVault implements FaqVault {
  SecureFaqVault() : _storage = createFreevaSecureStorage();

  static const String storageKey = 'freeva.faq.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String locale) =>
      _storage.read(key: '$storageKey.$locale');

  @override
  Future<void> write(String locale, String value) =>
      _storage.write(key: '$storageKey.$locale', value: value);
}
