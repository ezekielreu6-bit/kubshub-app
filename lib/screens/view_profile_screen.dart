import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';
import 'chat_detail_screen.dart';
import 'following_screen.dart';
import 'photo_viewer_screen.dart';

class ViewProfileScreen extends StatefulWidget {
  final String userId;
  final String username;
  const ViewProfileScreen({super.key, required this.userId, required this.username});

  @override
  State<ViewProfileScreen> createState() => _ViewProfileScreenState();
}

class _ViewProfileScreenState extends State<ViewProfileScreen> {
  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _posts = [];
  bool _following = false;
  bool _loading = true;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await ApiService.getUser(widget.userId);
      final u = Map<String, dynamic>.from(d['user'] ?? d);
      List<Map<String, dynamic>> posts = [];
      try {
        posts = listOf(await ApiService.getFeed(userId: widget.userId), 'posts');
      } catch (_) {}
      var following = false;
      if (ApiService.isSignedIn) {
        try {
          following = (await ApiService.followStatus(widget.userId))['following'] == true;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _user = u;
        _posts = posts;
        _following = following;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
      }
    }
  }

  Future<void> _toggleFollow() async {
    try {
      if (_following) {
        await ApiService.unfollow(widget.userId);
      } else {
        await ApiService.follow(widget.userId);
      }
      await _load();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
    }
  }

  Future<void> _message() async {
    try {
      final chat = await ApiService.createPrivateChat(
        otherUid: widget.userId,
        otherName: _user?['displayName'] ?? widget.username,
        otherPhoto: _user?['avatarUrl'],
      );
      final id = '${chat['id'] ?? chat['chatId'] ?? chat['chat']?['id']}';
      if (!mounted || id.isEmpty) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatDetailScreen(chatId: id, name: _user?['displayName'] ?? widget.username)),
      );
    } catch (e) {
      if (mounted) KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = _user;
    final name = u?['displayName'] ?? widget.username;
    final handle = u?['username'] ?? widget.username;
    final bio = u?['bio']?.toString() ?? '';
    final avatar = u?['avatarUrl'] ?? u?['photoURL'];
    final cover = u?['coverPhoto'] ?? u?['coverUrl'];
    final postsCount = u?['postsCount'] ?? _posts.length;
    final followers = u?['followersCount'] ?? 0;
    final following = u?['followingCount'] ?? 0;
    final verified = u?['isVerified'] == true;

    return Scaffold(
      appBar: AppBar(
        title: Text('@$handle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => native.invokeMethod('share', 'https://kubshub.vercel.app/$handle'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 64, showWordmark: false))
          : RefreshIndicator(
              color: AppTheme.accent,
              onRefresh: _load,
              child: ListView(
                children: [
                  SizedBox(
                    height: 150,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 110,
                          width: double.infinity,
                          color: AppTheme.surfaceLight,
                          child: cover != null && cover.toString().isNotEmpty
                              ? CachedNetworkImage(imageUrl: cover, fit: BoxFit.cover)
                              : null,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Center(
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: AppTheme.surface,
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: AppTheme.surfaceLight,
                                backgroundImage: avatar != null && avatar.toString().isNotEmpty
                                    ? CachedNetworkImageProvider(avatar)
                                    : null,
                                child: avatar == null || avatar.toString().isEmpty
                                    ? const Icon(Icons.person, size: 40, color: AppTheme.textSecondary)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      if (verified) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, color: AppTheme.accent, size: 18)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('@$handle', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary)),
                  if (bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 10, 32, 0),
                      child: Text(bio, textAlign: TextAlign.center),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Stat('$postsCount', 'Posts', null),
                      _Stat('$followers', 'Followers', () => Navigator.push(context, MaterialPageRoute(builder: (_) => FollowingScreen(title: 'Followers', uid: widget.userId)))),
                      _Stat('$following', 'Following', () => Navigator.push(context, MaterialPageRoute(builder: (_) => FollowingScreen(title: 'Following', uid: widget.userId)))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _toggleFollow,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _following ? AppTheme.surfaceLight : AppTheme.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(_following ? 'Following' : 'Follow', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _message,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.border),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('Message', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.border, height: 1),
                  Row(
                    children: [
                      _tabBtn(0, Icons.grid_on, 'Grid'),
                      _tabBtn(1, Icons.view_agenda_outlined, 'Feed'),
                    ],
                  ),
                  const Divider(color: AppTheme.border, height: 1),
                  if (_posts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: Text('No posts yet', style: TextStyle(color: AppTheme.textSecondary))),
                    )
                  else if (_tab == 0)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(2),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2),
                      itemCount: _posts.length,
                      itemBuilder: (context, i) {
                        final p = _posts[i];
                        final url = (p['imageUrls'] is List && (p['imageUrls'] as List).isNotEmpty)
                            ? '${p['imageUrls'][0]}'
                            : '${p['imageUrl'] ?? ''}';
                        return GestureDetector(
                          onTap: url.isNotEmpty
                              ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url, username: handle)))
                              : null,
                          child: Container(
                            color: AppTheme.surfaceLight,
                            child: url.isNotEmpty ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover) : null,
                          ),
                        );
                      },
                    )
                  else
                    ..._posts.map((p) => ListTile(
                          title: Text(p['caption'] ?? p['title'] ?? ''),
                          subtitle: Text('@$handle', style: const TextStyle(color: AppTheme.textSecondary)),
                        )),
                ],
              ),
            ),
    );
  }

  Widget _tabBtn(int i, IconData icon, String label) {
    final selected = _tab == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : AppTheme.textSecondary),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? Colors.white : AppTheme.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;
  const _Stat(this.value, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
