import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConfig {
  static const _definedUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static String get apiBaseUrl {
    if (kIsWeb) {
      if (_definedUrl.isNotEmpty) return _definedUrl;
      return 'http://localhost:8080';
    }
    if (_definedUrl.isNotEmpty) return _definedUrl;
    return Platform.isAndroid
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
  }
}
