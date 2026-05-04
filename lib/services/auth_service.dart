import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/token_response.dart';

const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';
const _expiresAtKey = 'expires_at';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // ── Login ─────────────────────────────────────────────────────────────────

  Future<void> login(String email, String password) async {
    final uri = Uri.parse('$kBaseUrl/api/accounting/auth/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final token = TokenResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      await _storeTokens(token);
    } else {
      final body = response.body.isNotEmpty
          ? (jsonDecode(response.body) as Map<String, dynamic>)
          : <String, dynamic>{};
      final message = body['message'] as String? ??
          body['title'] as String? ??
          'Login failed (${response.statusCode})';
      throw Exception(message);
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_expiresAtKey);
  }

  // ── Token access ──────────────────────────────────────────────────────────

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_accessTokenKey);
    final expiresAt = prefs.getInt(_expiresAtKey) ?? 0;
    return token != null && DateTime.now().millisecondsSinceEpoch < expiresAt;
  }

  // ── Private ───────────────────────────────────────────────────────────────

  Future<void> _storeTokens(TokenResponse tokens) async {
    final prefs = await SharedPreferences.getInstance();
    final expiresAt =
        DateTime.now().millisecondsSinceEpoch + tokens.expiresIn * 1000;
    await prefs.setString(_accessTokenKey, tokens.accessToken);
    await prefs.setString(_refreshTokenKey, tokens.refreshToken);
    await prefs.setInt(_expiresAtKey, expiresAt);
  }
}
