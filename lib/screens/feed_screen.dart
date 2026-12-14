import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';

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
      final data = await ApiService.getFeed(limit: 20);
      final list = (data['posts'] as List?) ?? [];
      setState(() {
        _posts = list.map((e) => PostModel.fromJson(Map<String, dynamic>.from(e))).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _posts = _demoPosts;
        _loading = false;
        _error = null;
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
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 80, showWordmark: false))
          : RefreshIndicator(
              color: AppTheme.accent,
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: _posts.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) return const _StoriesRow();
                  return PostCard(post: _posts[i - 1]);
                },
              ),
            ),
    );
  }
}

class _StoriesRow extends StatelessWidget {
  const _StoriesRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: 8,
        itemBuilder: (context, i) {
          final isYou = i == 0;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isYou
                        ? null
                        : const LinearGradient(colors: [AppTheme.accent, AppTheme.accentDark]),
                    border: isYou ? Border.all(color: AppTheme.accent, width: 2) : null,
                    color: isYou ? AppTheme.surfaceLight : null,
                  ),
                  padding: const EdgeInsets.all(2.5),
                  child: Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.surface),
                    child: Center(
                      child: isYou
                          ? const Icon(Icons.add, color: AppTheme.accent, size: 22)
                          : Icon(Icons.person, color: Colors.white.withOpacity(0.8)),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isYou ? 'Your Story' : 'user$i',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final PostModel post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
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
                      Row(
                        children: [
                          Text(post.username, style: const TextStyle(fontWeight: FontWeight.w700)),
                          if (post.username == 'kubs') ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified, color: AppTheme.accent, size: 14),
                          ],
                        ],
                      ),
                      const Text('Just now', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.more_horiz, color: AppTheme.textSecondary), onPressed: () {}),
              ],
            ),
          ),
          if (post.imageUrls.isNotEmpty)
            AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: post.imageUrls.first,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppTheme.surfaceLight),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.surfaceLight,
                  child: const Icon(Icons.image_not_supported, color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: AppTheme.surfaceLight,
                child: const Center(child: Icon(Icons.image, size: 48, color: AppTheme.textSecondary)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_border, color: AppTheme.textPrimary),
                  onPressed: () async {
                    try {
                      await ApiService.likePost(post.id, post.type);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Liked'), duration: Duration(seconds: 1)),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                        );
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.textPrimary),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.send_outlined, color: AppTheme.textPrimary),
                  onPressed: () {},
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.bookmark_border, color: AppTheme.textPrimary),
                  onPressed: () async {
                    try {
                      await ApiService.savePost(post.id, post.type);
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('${post.likes} likes', style: const TextStyle(fontWeight: FontWeight.w700)),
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

final _demoPosts = [
  PostModel(
    id: '1',
    type: 'feed',
    userId: 'u1',
    username: 'animefan',
    caption: 'Just finished watching the latest episode. Absolute cinema.',
    likes: 128,
    commentsCount: 14,
  ),
  PostModel(
    id: '2',
    type: 'feed',
    userId: 'u2',
    username: 'kubs',
    caption: 'New wallpaper drop coming soon.',
    likes: 342,
    commentsCount: 27,
  ),
];
