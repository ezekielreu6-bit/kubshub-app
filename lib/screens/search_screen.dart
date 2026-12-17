import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/kubs_hub_loader.dart';
import 'view_profile_screen.dart';
import 'photo_viewer_screen.dart';
import 'shorts_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();
  int _tab = 0;
  bool _loading = false;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _videos = [];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _search(String term) async {
    final q = term.trim();
    if (q.length < 2) {
      setState(() {
        _users = [];
        _posts = [];
        _videos = [];
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.search(q: q, type: 'users'),
        ApiService.getFeed(limit: 40),
        ApiService.search(q: q, type: 'videos'),
      ]);
      final users = listOf(results[0], 'results');
      final allPosts = listOf(results[1], 'posts');
      final posts = allPosts.where((p) {
        final c = '${p['caption'] ?? ''} ${p['username'] ?? ''}'.toLowerCase();
        return c.contains(q.toLowerCase());
      }).toList();
      final videos = listOf(results[2], 'results');
      if (!mounted) return;
      setState(() {
        _users = users;
        _posts = posts;
        _videos = videos;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _q,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search term',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: AppTheme.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
          ),
          onSubmitted: _search,
          onChanged: (v) {
            if (v.trim().length >= 2) _search(v);
          },
        ),
      ),
      body: Column(
        children: [
          Row(
            children: [
              _tabBtn(0, 'Users'),
              _tabBtn(1, 'Posts'),
              _tabBtn(2, 'Videos'),
            ],
          ),
          const Divider(color: AppTheme.border, height: 1),
          Expanded(
            child: _loading
                ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
                : _tab == 0
                    ? _usersView()
                    : _tab == 1
                        ? _postsView()
                        : _videosView(),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(int i, String label) {
    final selected = _tab == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = i),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: selected ? Colors.white : AppTheme.textSecondary)),
            ),
            Container(height: 2, color: selected ? AppTheme.accent : Colors.transparent),
          ],
        ),
      ),
    );
  }

  Widget _usersView() {
    if (_users.isEmpty) return const Center(child: Text('No users', style: TextStyle(color: AppTheme.textSecondary)));
    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, i) {
        final u = _users[i];
        final avatar = u['avatarUrl'] ?? u['photoURL'];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.surfaceLight,
            backgroundImage: avatar != null && avatar.toString().isNotEmpty ? CachedNetworkImageProvider(avatar) : null,
            child: avatar == null ? const Icon(Icons.person, color: AppTheme.textSecondary) : null,
          ),
          title: Text(u['displayName'] ?? u['username'] ?? ''),
          subtitle: Text('@${u['username'] ?? ''}', style: const TextStyle(color: AppTheme.textSecondary)),
          trailing: OutlinedButton(
            onPressed: () async {
              try {
                await ApiService.follow(idOf(u));
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Followed')));
              } catch (_) {}
            },
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Follow'),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ViewProfileScreen(userId: idOf(u), username: '${u['username'] ?? ''}')),
          ),
        );
      },
    );
  }

  Widget _postsView() {
    if (_posts.isEmpty) return const Center(child: Text('No posts', style: TextStyle(color: AppTheme.textSecondary)));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
      itemCount: _posts.length,
      itemBuilder: (context, i) {
        final p = _posts[i];
        final url = (p['imageUrls'] is List && (p['imageUrls'] as List).isNotEmpty) ? '${p['imageUrls'][0]}' : '${p['imageUrl'] ?? ''}';
        return GestureDetector(
          onTap: url.isNotEmpty
              ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url, username: p['username'])))
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              color: AppTheme.surfaceLight,
              child: url.isNotEmpty ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover) : null,
            ),
          ),
        );
      },
    );
  }

  Widget _videosView() {
    if (_videos.isEmpty) return const Center(child: Text('No videos', style: TextStyle(color: AppTheme.textSecondary)));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.75),
      itemCount: _videos.length,
      itemBuilder: (context, i) {
        final v = _videos[i];
        final thumb = v['thumbnailUrl'] ?? v['imageUrl'] ?? '';
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShortsScreen(initialId: v['id']))),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: AppTheme.surfaceLight,
                  child: thumb.toString().isNotEmpty ? CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover) : null,
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.play_arrow, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Expanded(child: Text(v['title'] ?? v['caption'] ?? 'Caption', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                        ],
                      ),
                      Text('@${v['username'] ?? 'username'}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
