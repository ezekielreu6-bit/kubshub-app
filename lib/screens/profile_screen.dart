import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'following_screen.dart';
import 'photo_viewer_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _u;
  List<List<Map<String, dynamic>>> _tabs = [[], [], []];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await ApiService.getMe();
      final u = Map<String, dynamic>.from(d['user'] ?? d);
      final r = await Future.wait([ApiService.getFeed(userId: idOf(u)), ApiService.getMyLiked(), ApiService.getMySaved()]);
      if (!mounted) return;
      setState(() {
        _u = u;
        _tabs = [for (final x in r) listOf(x, 'posts')];
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Widget _grid(List<Map<String, dynamic>> posts) {
    if (posts.isEmpty) return const Center(child: Text('Nothing here yet'));
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      children: [
        for (final p in posts)
          Builder(builder: (context) {
            final urls = p['imageUrls'] as List?;
            final url = '${urls != null && urls.isNotEmpty ? urls.first : p['imageUrl'] ?? p['thumbnailUrl'] ?? ''}';
            if (url.isEmpty) return Center(child: Text('${p['caption'] ?? ''}', maxLines: 3));
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url))),
              child: CachedNetworkImage(imageUrl: url, fit: BoxFit.cover),
            );
          }),
      ],
    );
  }

  Widget _stat(String key, String label) => Expanded(child: GestureDetector(onTap: label == 'Posts' ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => FollowingScreen(title: label, uid: idOf(_u)))), child: Column(children: [
        Text('${_u?[key] ?? 0}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label),
      ])));

  @override
  Widget build(BuildContext context) {
    final u = _u;
    if (u == null) {
      return Scaffold(body: Center(child: _error == null ? const CircularProgressIndicator() : TextButton(onPressed: _load, child: Text('$_error. Retry'))));
    }
    final avatar = '${u['avatarUrl'] ?? u['photoURL'] ?? ''}';
    final cover = '${u['coverUrl'] ?? ''}';
    final about = [u['bio'], u['website']].where((v) => v != null && '$v'.isNotEmpty).join('\n');
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: Text('${u['username'] ?? ''}'), actions: [
          IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ]),
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverToBoxAdapter(
              child: Column(children: [
                Container(
                  height: 90,
                  width: double.infinity,
                  color: AppTheme.surfaceLight,
                  child: cover.isEmpty ? null : CachedNetworkImage(imageUrl: cover, fit: BoxFit.cover),
                ),
                const SizedBox(height: 12),
                CircleAvatar(
                  radius: 40,
                  backgroundImage: avatar.isEmpty ? null : CachedNetworkImageProvider(avatar),
                  child: avatar.isEmpty ? const Icon(Icons.person, size: 40) : null,
                ),
                Text('${u['displayName'] ?? u['username'] ?? ''}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text('@${u['username'] ?? ''}', style: const TextStyle(color: AppTheme.textSecondary)),
                if (about.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(about, textAlign: TextAlign.center)),
                const SizedBox(height: 12),
                Row(children: [_stat('postsCount', 'Posts'), _stat('followersCount', 'Followers'), _stat('followingCount', 'Following')]),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(child: OutlinedButton(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                          _load();
                        },
                        child: const Text('Edit profile'))),
                    const SizedBox(width: 10),
                    Expanded(child: OutlinedButton(
                        onPressed: () => native.invokeMethod('share', 'https://kubshub.vercel.app/${u['username']}'),
                        child: const Text('Share'))),
                  ]),
                ),
                const TabBar(tabs: [Tab(icon: Icon(Icons.grid_on)), Tab(icon: Icon(Icons.favorite_border)), Tab(icon: Icon(Icons.bookmark_border))]),
              ]),
            ),
          ],
          body: TabBarView(children: [for (final t in _tabs) _grid(t)]),
        ),
      ),
    );
  }
}
