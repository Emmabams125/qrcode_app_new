import 'dart:io';
import 'package:flutter/foundation.dart';

abstract class NetworkConstants {
  const NetworkConstants();

  // URLs for different environments
  static const _emulatorBaseUrl = 'http://10.0.2.2:3000/api/v1';
  static const _deviceBaseUrl = 'http://192.168.0.200:3000/api/v1';

  // Detect if running on an Android emulator
  static bool get _isEmulator {
    if (!Platform.isAndroid) return false;

    const androidEmulators = [
      'generic',
      'generic_x86',
      'generic_x86_64',
      'google_sdk',
      'sdk_gphone',
      'sdk',
      'emulator',
      'android sdk built for x86',
    ];

    final model = (Platform.environment['ANDROID_MODEL'] ?? '').toLowerCase();
    final manufacturer =
        (Platform.environment['ANDROID_MANUFACTURER'] ?? '').toLowerCase();

    return androidEmulators.any(
      (e) => model.contains(e) || manufacturer.contains(e),
    );
  }

  // Base URL depending on emulator or physical device
  static String get baseUrl {
    if (Platform.isAndroid && _isEmulator) {
      return _emulatorBaseUrl;
    } else {
      return _deviceBaseUrl;
    }
  }

  // Authority for HTTP requests (same logic)
  static String get authority {
    if (Platform.isAndroid && _isEmulator) {
      return '10.0.2.2:3000';
    } else {
      return '192.168.0.200:3000';
    }
  }

  static const headers = {'Content-Type': 'application/json; charset=UTF-8'};
  static const pageSize = 10;
}
