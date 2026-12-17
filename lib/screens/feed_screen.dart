import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';
import '../widgets/comments_sheet.dart';
import 'shorts_screen.dart';
import 'search_screen.dart';
import 'manga_screen.dart';
import 'shop_screen.dart';
import '../services/data.dart';
import 'photo_viewer_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<PostModel> _posts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.getFeed(limit: 30),
        ApiService.getVideos(limit: 20),
      ]);
      final feed = (results[0]['posts'] as List?) ?? (results[0]['items'] as List?) ?? [];
      final videos = (results[1]['videos'] as List?) ?? (results[1]['items'] as List?) ?? [];
      final all = [...feed, ...videos];
      setState(() {
        _posts = all.map((e) => PostModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [AppTheme.accent, AppTheme.accentDark],
          ).createShader(b),
          child: const Text(
            'KUBS',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5, color: Colors.white),
          ),
        ),
        actions: [
          for (final e in <(IconData, Widget)>[
            (Icons.search, const SearchScreen()),
            (Icons.menu_book, const MangaScreen()),
            (Icons.shopping_bag_outlined, const ShopScreen()),
          ])
            IconButton(icon: Icon(e.$1), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.$2))),
        ],
      ),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 80, showWordmark: false))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      OutlinedButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : _posts.isEmpty
                  ? const Center(child: Text('No posts yet', style: TextStyle(color: AppTheme.textSecondary)))
                  : RefreshIndicator(
                      color: AppTheme.accent,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: _posts.length,
                        itemBuilder: (context, i) => PostCard(post: _posts[i]),
                      ),
                    ),
    );
  }
}

class PostCard extends StatefulWidget {
  final PostModel post;
  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  late int _likes;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _likes = widget.post.likes;
  }

  Future<void> _toggleLike() async {
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    try {
      await ApiService.likePost(widget.post.id, widget.post.type);
    } catch (e) {
      setState(() {
        _liked = !_liked;
        _likes += _liked ? 1 : -1;
      });
      if (mounted) {
        KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isVideo = post.type == 'videos' || (post.imageUrls.isNotEmpty && post.imageUrls.first.contains('.mp4'));

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.surfaceLight,
                  backgroundImage: post.userAvatar != null ? CachedNetworkImageProvider(post.userAvatar!) : null,
                  child: post.userAvatar == null ? const Icon(Icons.person, size: 18) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.username, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (isVideo) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => ShortsScreen(initialId: post.id)));
              } else if (post.imageUrls.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: post.imageUrls.first, username: post.username)),
                );
              }
            },
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (post.imageUrls.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: post.imageUrls.first,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppTheme.surfaceLight),
                      errorWidget: (_, __, ___) => Container(
                        color: AppTheme.surfaceLight,
                        child: const Icon(Icons.image_not_supported, color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    Container(color: AppTheme.surfaceLight, child: const Center(child: Icon(Icons.image, size: 48, color: AppTheme.textSecondary))),
                  if (isVideo)
                    const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(_liked ? Icons.favorite : Icons.favorite_border, color: _liked ? AppTheme.danger : AppTheme.textPrimary),
                  onPressed: _toggleLike,
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.textPrimary),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => CommentsSheet(postId: post.id, type: post.type),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.send_outlined, color: AppTheme.textPrimary),
                  onPressed: () {
                    final kind = post.type == 'videos' ? 'video' : 'post';
                    native.invokeMethod('share', 'https://kubshub.vercel.app/$kind/${post.id}');
                  },
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.bookmark_border, color: AppTheme.textPrimary),
                  onPressed: () async {
                    try {
                      await ApiService.savePost(post.id, post.type);
                      if (context.mounted) KubsToast.show(context, message: 'Saved', type: KubsToastType.success);
                    } catch (e) {
                      if (context.mounted) {
                        KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('$_likes likes', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if (post.caption != null && post.caption!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: AppTheme.textPrimary, height: 1.3),
                  children: [
                    TextSpan(text: '${post.username} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(text: post.caption),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
