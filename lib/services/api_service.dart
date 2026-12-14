import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String defaultBaseUrl = 'https://kubshub-backend.onrender.com/api';
  static String baseUrl = defaultBaseUrl;

  static const String _tokenKey = 'auth_token';
  static String? _token;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  static Future<void> setToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Future<dynamic> get(String path, {bool auth = true}) async {
    final res = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
    );
    return _handle(res);
  }

  static Future<dynamic> post(String path, Map<String, dynamic>? body, {bool auth = true}) async {
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body, {bool auth = true}) async {
    final res = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  static Future<dynamic> delete(String path, {bool auth = true}) async {
    final res = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
    );
    return _handle(res);
  }

  static dynamic _handle(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    String message = 'Request failed (${res.statusCode})';
    try {
      final data = jsonDecode(res.body);
      message = data['error'] ?? data['message'] ?? message;
    } catch (_) {}
    throw Exception(message);
  }

  static Future<dynamic> bootstrap() => post('/auth/bootstrap', null);
  static Future<dynamic> resolveUsername(String username) =>
      post('/auth/resolve-username', {'username': username}, auth: false);

  static Future<dynamic> getFeed({int limit = 20, String? userId}) {
    String path = '/feed?limit=$limit';
    if (userId != null) path += '&userId=$userId';
    return get(path, auth: false);
  }

  static Future<dynamic> getMe() => get('/users/me');
  static Future<dynamic> updateMe(Map<String, dynamic> data) => patch('/users/me', data);

  static Future<dynamic> likePost(String id, String type) =>
      post('/feed/like-toggle', {'id': id, 'type': type});

  static Future<dynamic> savePost(String id, String type) =>
      post('/feed/save-toggle', {'id': id, 'type': type});

  static Future<dynamic> get2faStatus() => get('/2fa/status');
  static Future<dynamic> start2faSetup() => post('/2fa/setup', null);
  static Future<dynamic> enable2fa(String code) => post('/2fa/enable', {'code': code});
  static Future<dynamic> verify2fa(String code) => post('/2fa/verify', {'code': code});
  static Future<dynamic> disable2fa(String code) => post('/2fa/disable', {'code': code});
}
