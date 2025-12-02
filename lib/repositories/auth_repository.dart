import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v1/constants/app_constants.dart';
import '../models/auth_user.dart';

class AuthRepository {
  static const _authKey = 'auth_user';
  final String baseUrl;

  AuthRepository({this.baseUrl = AppConstants.baseApiUrl});
  Future storeLogin(Map userData)async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authKey, json.encode(userData));
  }
  Future<AuthUser> login({
    required String phone,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: json.encode({
        'phone': phone,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('فشل تسجيل الدخول (${response.statusCode})');
    }

    final data = json.decode(response.body);
    final user = AuthUser.fromJson(data);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authKey, json.encode(user.toJson()));

    return user;
  }

  Future<AuthUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_authKey);
    if (str == null) return null;
    try {
      final map = json.decode(str);
      return AuthUser.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authKey);
  }
}

