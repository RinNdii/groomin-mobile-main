import 'dart:convert';
import '../services/api_client.dart';
import '../models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiClient _api;
  AuthRepository(this._api);

  Future<User> login(String email, String password) async {
    final res = await _api.postForm('/api/auth/login',
        body: {'email': email, 'password': password}, skipAuth: true);
    final token = res['token']?.toString() ?? '';
    if (token.isNotEmpty) await _api.saveToken(token);
    final userMap = Map<String, dynamic>.from(res['user'] ?? {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_user', jsonEncode(userMap));
    return User.fromJson(userMap);
  }

  Future<User> register(
      {required String name,
      required String email,
      required String phone,
      required String password, 
      required String alamat, 
      required String? jenisKelamin,
      }) async {
    final res =
        await _api.postForm('/api/auth/register', skipAuth: true, body: {
      'name': name,
                'email': email,
                'phone': phone,
                'password': password,
                'alamat': alamat,
                'jenis_kelamin': jenisKelamin?? '', 
        });
    final token = res['token']?.toString() ?? '';
    if (token.isNotEmpty) await _api.saveToken(token);
    final userMap = Map<String, dynamic>.from(res['user'] ?? {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_user', jsonEncode(userMap));
    return User.fromJson(userMap);
  }

  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout');
    } catch (_) {}
    await _api.clearToken();
  }
}
