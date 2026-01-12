import 'dart:convert';
import '../services/api_client.dart';
import '../models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserRepository {
  final ApiClient _api;
  UserRepository(this._api);

  Future<User> me() async {
    try {
      final res = await _api.get('/api/profile');
      dynamic data = res;
      if (data is Map) {
        if (data.containsKey('data')) data = data['data'];
        if (data is Map && data.containsKey('user')) data = data['user'];
      }
      final user = (data is Map)
          ? User.fromJson(Map<String, dynamic>.from(data))
          : User.fromJson({});
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_user', jsonEncode(user.toJson()));
      return user;
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('last_user');
      if (cached != null && cached.isNotEmpty) {
        return User.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
      return User.fromJson({});
    }
  }

  Future<User> update(
      {required String username,
      required String email,
      String? phone,
      String? avatarUrl, required String jenisKelamin, required String alamat}) async {
    final res = await _api.put('/api/profile', body: {
      'username': username,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
    });

    dynamic data = res;
    if (data is Map) {
      if (data.containsKey('data')) data = data['data'];
      if (data is Map && data.containsKey('user')) data = data['user'];
    }

    final user = (data is Map)
        ? User.fromJson(Map<String, dynamic>.from(data))
        : User.fromJson({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_user', jsonEncode(user.toJson()));
    return user;
  }
}
