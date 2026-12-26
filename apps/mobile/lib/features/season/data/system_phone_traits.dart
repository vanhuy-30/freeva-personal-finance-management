import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../domain/decor_tier_rules.dart';
import '../domain/phone_traits.dart';

@LazySingleton(as: PhoneTraits)
class SystemPhoneTraits implements PhoneTraits {
  /// Answered by `MainActivity` and `AppDelegate`.
  static const _power = MethodChannel('freeva/power');

  @override
  Future<PhoneSpecs?> specs() async {
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isIOS) {
        final ios = await info.iosInfo;
        return PhoneSpecs(
          memoryMb: ios.physicalRamSize,
          cores: Platform.numberOfProcessors,
          apple: true,
        );
      }
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        return PhoneSpecs(
          memoryMb: android.physicalRamSize,
          cores: Platform.numberOfProcessors,
          lowMemory: android.isLowRamDevice,
        );
      }
    } catch (_) {
      // Decoration only: an unknown phone gets the middle scene.
    }
    return null;
  }

  @override
  String? region() => PlatformDispatcher.instance.locale.countryCode;

  @override
  Future<bool> saving() async {
    try {
      return await _power.invokeMethod<bool>('isSaving') ?? false;
    } catch (_) {
      return false;
    }
  }
}
