import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> _headers(
      {Map<String, String>? extra, bool json = true, bool addAuth = true}) {
    final headers = {
      'Content-Type':
          json ? 'application/json' : 'application/x-www-form-urlencoded',
      'Accept': 'application/json',
    };
    if (addAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    return Uri.parse('$base$path')
        .replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (_token == null) {
      await loadToken();
    }
    final uri = _uri(path, query);
    print('GET Request: $uri'); // DEBUG LOG
    try {
      final res = await _client.get(uri, headers: _headers());
      print('GET Response [${res.statusCode}]: ${res.body}'); // DEBUG LOG
      return _decode(res);
    } catch (e) {
      print('GET Error: $e'); // DEBUG LOG
      rethrow;
    }
  }

  Future<Map<String, dynamic>> post(String path, {Object? body}) async {
    if (_token == null) {
      await loadToken();
    }
    final res = await _client.post(_uri(path),
        headers: _headers(json: true, addAuth: true),
        body: jsonEncode(body ?? {}));
    return _decode(res);
  }

  Future<Map<String, dynamic>> postForm(String path,
      {Map<String, String>? body, bool skipAuth = false}) async {
    if (_token == null) {
      await loadToken();
    }
    final res = await _client.post(_uri(path),
        headers: _headers(json: false, addAuth: !skipAuth),
        body: body ?? const {});
    return _decode(res);
  }

  Future<Map<String, dynamic>> put(String path, {Object? body}) async {
    if (_token == null) {
      await loadToken();
    }
    final res = await _client.put(_uri(path),
        headers: _headers(json: true, addAuth: true),
        body: jsonEncode(body ?? {}));
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    try {
      if (res.body.isEmpty) return <String, dynamic>{};
      final dynamic decoded = jsonDecode(res.body);

      // Jika decoded adalah List, langsung kembalikan
      if (decoded is List) {
        if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
        throw ApiException(res.statusCode, 'Request failed with list response');
      }

      // Jika decoded adalah Map
      final map = decoded as Map<String, dynamic>;
      if (res.statusCode >= 200 && res.statusCode < 300) return map;

      // Handle specific CodeIgniter 4 / REST Server error formats
      String errorMsg = 'Request failed';
      if (map['messages'] != null) {
        if (map['messages'] is Map) {
          final messages = map['messages'] as Map;
          if (messages.containsKey('error')) {
            errorMsg = messages['error'].toString();
          } else {
            // Join all values if it's a map of field errors
            errorMsg = messages.values.join('\n');
          }
        } else {
          errorMsg = map['messages'].toString();
        }
      } else if (map['message'] != null) {
        errorMsg = map['message'].toString();
      } else if (map['error'] != null) {
        errorMsg = map['error'].toString();
      }

      throw ApiException(res.statusCode, errorMsg);
    } catch (e) {
      if (e is ApiException) rethrow;
      // Jika error parsing JSON, anggap body string biasa jika status OK
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return <String, dynamic>{}; // Atau throw jika strict
      }
      final msg = (res.body.isNotEmpty ? res.body : 'Request failed');
      throw ApiException(res.statusCode, msg);
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}
