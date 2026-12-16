import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

/// Firebase email/password over REST. The key comes from the backend /config.
class AuthService {
  static String? _key;

  static Future<String> _apiKey() async {
    if (_key != null) return _key!;
    final c = await ApiService.getConfig();
    final k = c['firebase']?['apiKey'] ?? c['firebaseConfig']?['apiKey'] ?? c['apiKey'];
    if (k == null) throw Exception('Server config has no Firebase key');
    return _key = k as String;
  }

  static Future<void> signIn(String email, String password, {bool signUp = false}) async {
    final action = signUp ? 'signUp' : 'signInWithPassword';
    final res = await http.post(
      Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:$action?key=${await _apiKey()}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'returnSecureToken': true}),
    );
    final d = jsonDecode(res.body);
    if (res.statusCode != 200) throw Exception(_message('${d['error']?['message']}'));
    await ApiService.saveSession(d['idToken'], d['refreshToken'], int.parse(d['expiresIn']));
  }

  static Future<void> resetPassword() async {
    final d = await ApiService.getMe();
    final res = await http.post(
      Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=${await _apiKey()}'),
      body: {'requestType': 'PASSWORD_RESET', 'email': '${(d['user'] ?? d)['email']}'},
    );
    if (res.statusCode != 200) throw Exception('Could not send the reset email');
  }

  static Future<void> refresh(String refreshToken) async {
    final res = await http.post(
      Uri.parse('https://securetoken.googleapis.com/v1/token?key=${await _apiKey()}'),
      body: {'grant_type': 'refresh_token', 'refresh_token': refreshToken},
    );
    if (res.statusCode != 200) {
      await ApiService.clearSession();
      throw Exception('Session expired. Log in again');
    }
    final d = jsonDecode(res.body);
    await ApiService.saveSession(d['id_token'], d['refresh_token'], int.parse(d['expires_in']));
  }

  static String _message(String code) {
    if (code.startsWith('WEAK_PASSWORD')) return 'Password needs at least 6 characters';
    if (code.startsWith('TOO_MANY_ATTEMPTS')) return 'Too many attempts. Try later';
    if (code == 'EMAIL_EXISTS') return 'That email already has an account';
    if (code == 'INVALID_EMAIL') return 'Enter a valid email';
    if (['INVALID_LOGIN_CREDENTIALS', 'INVALID_PASSWORD', 'EMAIL_NOT_FOUND'].contains(code)) {
      return 'Wrong email or password';
    }
    return 'Sign in failed ($code)';
  }
}
