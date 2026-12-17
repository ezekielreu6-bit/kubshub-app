import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class ApiService {
  static const String defaultBaseUrl = 'https://kubshub-backend.onrender.com/api';
  static String baseUrl = defaultBaseUrl;

  static const String _tokenKey = 'auth_token';
  static String? _token;

  static String? _refresh;
  static int _expires = 0;

  /// Set by the app: shows the login screen, returns true once signed in.
  static Future<bool> Function()? onAuthRequired;
  static bool get isSignedIn => _token != null;

  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _token = p.getString(_tokenKey);
    _refresh = p.getString('auth_refresh');
    _expires = p.getInt('auth_expires') ?? 0;
  }

  static Future<void> saveSession(String token, String refresh, int seconds) async {
    _token = token;
    _refresh = refresh;
    _expires = DateTime.now().millisecondsSinceEpoch + (seconds - 60) * 1000;
    final p = await SharedPreferences.getInstance();
    await p.setString(_tokenKey, token);
    await p.setString('auth_refresh', refresh);
    await p.setInt('auth_expires', _expires);
  }

  static Future<void> clearSession() async {
    _token = null;
    _refresh = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_tokenKey);
    await p.remove('auth_refresh');
    await p.remove('auth_expires');
  }

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth && _refresh != null && DateTime.now().millisecondsSinceEpoch > _expires) {
      await AuthService.refresh(_refresh!);
    }
    if (auth && _token != null) headers['Authorization'] = 'Bearer $_token';
    return headers;
  }

  static Future<void> _gate(bool auth) async {
    if (!auth || isSignedIn) return;
    if (await onAuthRequired?.call() != true) throw Exception('Log in to continue');
  }

  static Future<dynamic> get(String path, {bool auth = true}) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: await _headers(auth: auth));
    return _handle(res);
  }

  static Future<dynamic> post(String path, Map<String, dynamic>? body, {bool auth = true}) async {
    await _gate(auth);
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body, {bool auth = true}) async {
    await _gate(auth);
    final res = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  static Future<dynamic> delete(String path, {bool auth = true}) async {
    await _gate(auth);
    final res = await http.delete(Uri.parse('$baseUrl$path'), headers: await _headers(auth: auth));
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

  // Auth
  static Future<dynamic> bootstrap() => post('/auth/bootstrap', null);
  static Future<dynamic> resolveUsername(String username) =>
      post('/auth/resolve-username', {'username': username}, auth: false);

  // Config
  static Future<dynamic> getConfig() => get('/config', auth: false);

  // Users
  static Future<dynamic> getMe() => get('/users/me');
  static Future<dynamic> updateMe(Map<String, dynamic> data) => patch('/users/me', data);
  static Future<dynamic> deleteMe() => delete('/users/me');
  static Future<dynamic> getUser(String id) => get('/users/$id');
  static Future<dynamic> getUserByUsername(String username) => get('/users/by-username/$username');
  static Future<dynamic> getUsers({int limit = 100}) => get('/users?limit=$limit', auth: false);
  static Future<dynamic> getMySaved() => get('/users/me/saved');
  static Future<dynamic> getMyLiked() => get('/users/me/liked');
  static Future<dynamic> blockUser(String targetId) => post('/users/block/$targetId', null);
  static Future<dynamic> unblockUser(String targetId) => delete('/users/block/$targetId');

  // Follow
  static Future<dynamic> follow(String targetId) => post('/follow/$targetId', null);
  static Future<dynamic> unfollow(String targetId) => delete('/follow/$targetId');
  static Future<dynamic> followStatus(String targetId) => get('/follow/status/$targetId');
  static Future<dynamic> getFollowers(String uid) => get('/follow/followers/$uid');
  static Future<dynamic> getFollowing(String uid) => get('/follow/following/$uid');

  // Feed
  static Future<dynamic> getFeed({int limit = 20, String? userId}) {
    String path = '/feed?limit=$limit';
    if (userId != null) path += '&userId=$userId';
    return get(path, auth: false);
  }
  static Future<dynamic> getFeedPost(String id) => get('/feed/$id', auth: false);
  static Future<dynamic> createFeedPost(Map<String, dynamic> data) => post('/feed', data);
  static Future<dynamic> likePost(String id, String type) => post('/feed/like-toggle', {'id': id, 'type': type});
  static Future<dynamic> savePost(String id, String type) => post('/feed/save-toggle', {'id': id, 'type': type});
  static Future<dynamic> getComments(String id, {String type = 'feed'}) =>
      get('/$type/$id/comments', auth: false);
  static Future<dynamic> addComment(String id, Map<String, dynamic> data, {String type = 'feed'}) =>
      post('/$type/$id/comments', data);
  static Future<dynamic> deleteComment(String postId, String commentId) => delete('/feed/$postId/comments/$commentId');
  static Future<dynamic> updateFeedPost(String id, String caption) => patch('/feed/$id', {'caption': caption});
  static Future<dynamic> deleteFeedPost(String id) => delete('/feed/$id');

  // Videos
  static Future<dynamic> getVideos({int limit = 20}) => get('/videos?limit=$limit', auth: false);
  static Future<dynamic> getVideo(String id) => get('/videos/$id', auth: false);
  static Future<dynamic> createVideo(Map<String, dynamic> data) => post('/videos', data);
  static Future<dynamic> likeVideo(String id) => post('/videos/$id/like', null);
  static Future<dynamic> saveVideo(String id) => post('/videos/$id/save', null);

  // Wallpapers
  static Future<dynamic> getWallpapers({int limit = 20}) => get('/wallpapers?limit=$limit', auth: false);
  static Future<dynamic> getWallpaper(String id) => get('/wallpapers/$id', auth: false);
  static Future<dynamic> createWallpaper(Map<String, dynamic> data) => post('/wallpapers', data);
  static Future<dynamic> likeWallpaper(String id) => post('/wallpapers/$id/like', null);

  // Stories
  static Future<dynamic> getStories() => get('/stories', auth: false);
  static Future<dynamic> createStory(Map<String, dynamic> data) => post('/stories', data);
  static Future<dynamic> viewStory(String id) => post('/stories/$id/view', null);

  // Search
  static Future<dynamic> search({required String q, String type = 'videos', String sort = 'recent'}) =>
      get('/search?q=${Uri.encodeComponent(q)}&type=$type&sort=$sort', auth: false);

  // Chats
  static Future<dynamic> getChats() => get('/chats');
  static Future<dynamic> createPrivateChat({required String otherUid, String? otherName, String? otherPhoto}) =>
      post('/chats/private', {'otherUid': otherUid, 'otherName': otherName, 'otherPhoto': otherPhoto});
  static Future<dynamic> createGroupChat({required String name, String? topic, String? avatarUrl, List<String>? members}) =>
      post('/chats/group', {'name': name, 'topic': topic, 'avatarUrl': avatarUrl, 'members': members});
  static Future<dynamic> getMessages(String chatId) => get('/chats/$chatId/messages');
  static Future<dynamic> sendMessage(String chatId, Map<String, dynamic> data) => post('/chats/$chatId/messages', data);
  static Future<dynamic> editMessage(String chatId, String msgId, String text) =>
      patch('/chats/$chatId/messages/$msgId', {'text': text});
  static Future<dynamic> deleteMessage(String chatId, String msgId) => delete('/chats/$chatId/messages/$msgId');
  static Future<dynamic> reactToMessage(String chatId, String msgId, String emoji) =>
      patch('/chats/$chatId/messages/$msgId/react', {'emoji': emoji});
  static Future<dynamic> markChatRead(String chatId) => post('/chats/$chatId/read', null);
  static Future<dynamic> pinChat(String chatId, bool pinned) => post('/chats/$chatId/pin', {'pinned': pinned});
  static Future<dynamic> leaveGroup(String chatId) => post('/chats/$chatId/leave', null);
  static Future<dynamic> deleteGroup(String chatId) => delete('/chats/$chatId');
  static Future<dynamic> joinGroup(String code) => post('/chats/join', {'code': code});

  // Notifications
  static Future<dynamic> getPlatformNotifications() => get('/notifications/platform');
  static Future<dynamic> markPlatformRead(List<String> ids) => post('/notifications/platform/read', {'ids': ids});
  static Future<dynamic> getNotificationCounts() => get('/notifications/counts');
  static Future<dynamic> getFollowRequests() => get('/notifications/follow-requests');
  static Future<dynamic> respondFollowRequest(String id, bool accept) =>
      post('/notifications/follow-requests/$id/respond', {'accept': accept});
  static Future<dynamic> getSuggestedUsers() => get('/notifications/suggested-users');
  static Future<dynamic> getNews() => get('/notifications/news');
  static Future<dynamic> markFollowersViewed() => post('/notifications/followers/mark-viewed', null);

  // 2FA
  static Future<dynamic> get2faStatus() => get('/2fa/status');
  static Future<dynamic> start2faSetup() => post('/2fa/setup', null);
  static Future<dynamic> enable2fa(String code) => post('/2fa/enable', {'code': code});
  static Future<dynamic> verify2fa(String code) => post('/2fa/verify', {'code': code});
  static Future<dynamic> disable2fa(String code) => post('/2fa/disable', {'code': code});

  // Premium
  static Future<dynamic> getPremiumPlans() => get('/premium/plans', auth: false);
  static Future<dynamic> getPremiumStatus() => get('/premium/status');
  static Future<dynamic> startCheckout(String planId) => post('/premium/checkout', {'plan': planId});

  // Shop
  static Future<dynamic> getShopProducts() => get('/shop/products', auth: false);
  static Future<dynamic> getShopProduct(String id) => get('/shop/products/$id', auth: false);
  static Future<dynamic> createShopProduct(Map<String, dynamic> data) => post('/shop/products', data);

  // Ads
  static Future<dynamic> getAds() => get('/ads', auth: false);
  static Future<dynamic> createAd(Map<String, dynamic> data) => post('/ads', data);

  // Presence
  static Future<dynamic> setPresence(bool online) => post('/presence', {'online': online});
  static Future<dynamic> getPresence(String uid) => get('/presence/$uid');

  // Push
  static Future<dynamic> registerPushToken(String token) => post('/push/register', {'token': token});
  static Future<dynamic> unregisterPushToken(String token) => post('/push/unregister', {'token': token});

  // Reports
  static Future<dynamic> report(Map<String, dynamic> data) => post('/reports', data);

  // GIFs
  static Future<dynamic> searchGifs(String q) => get('/gifs/search?q=${Uri.encodeComponent(q)}');
}
