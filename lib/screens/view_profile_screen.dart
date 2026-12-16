import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';
import '../models/models.dart';
import 'feed_screen.dart';
import 'following_screen.dart';

class ViewProfileScreen extends StatefulWidget {
  final String userId, username;
  const ViewProfileScreen({super.key, required this.userId, required this.username});
  @override
  State<ViewProfileScreen> createState() => _S();
}

class _S extends State<ViewProfileScreen> {
  Map? u;
  bool following = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _say(Object e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
  }

  Future<void> _load() async {
    try {
      final d = await ApiService.getUser(widget.userId);
      u = d['user'] ?? d;
      if (ApiService.isSignedIn) following = (await ApiService.followStatus(widget.userId))['following'] == true;
      if (mounted) setState(() {});
    } catch (e) {
      _say(e);
    }
  }

  Future<void> _toggle() async {
    try {
      following ? await ApiService.unfollow(widget.userId) : await ApiService.follow(widget.userId);
      await _load();
    } catch (e) {
      _say(e);
    }
  }

  Widget _stat(String key, String label) => TextButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FollowingScreen(title: label, uid: widget.userId))),
        child: Text('${u?[key] ?? 0} $label'),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('@${widget.username}')),
        body: Column(children: [
          Text('${u?['displayName'] ?? widget.username}', style: const TextStyle(fontSize: 22)),
          if (u?['bio'] != null) Text('${u!['bio']}'),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [_stat('followersCount', 'Followers'), _stat('followingCount', 'Following')]),
          ElevatedButton(onPressed: _toggle, child: Text(following ? 'Unfollow' : 'Follow')),
          Expanded(
            child: Load(
              fetch: () async => listOf(await ApiService.getFeed(userId: widget.userId), 'posts'),
              builder: (posts) => ListView(children: [for (final p in posts) PostCard(post: PostModel.fromJson(p))]),
            ),
          ),
        ]),
      );
}
