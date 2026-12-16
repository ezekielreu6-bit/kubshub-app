import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';
import '../widgets/comments_sheet.dart';

class ShortsScreen extends StatefulWidget {
  final String? initialId;
  const ShortsScreen({super.key, this.initialId});

  @override
  State<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends State<ShortsScreen> {
  List<Map<String, dynamic>> _videos = [];
  bool _loading = true;
  PageController? _controller;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getVideos(limit: 30);
      final list = (data['videos'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        _videos = list;
        _loading = false;
      });
      if (widget.initialId != null) {
        final idx = list.indexWhere((v) => v['id'] == widget.initialId);
        if (idx >= 0) {
          _controller = PageController(initialPage: idx);
        }
      }
      _controller ??= PageController();
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  void _onLongPress(Map<String, dynamic> video) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.share, color: AppTheme.accent),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(ctx);
                final link = 'https://kubshub.links/${video['id']}';
                Clipboard.setData(ClipboardData(text: link));
                KubsToast.show(context, message: 'Link copied', type: KubsToastType.success);
              },
            ),
            ListTile(
              leading: const Icon(Icons.download, color: AppTheme.accent),
              title: const Text('Download'),
              subtitle: const Text('Watermark will be added', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                KubsToast.show(context, message: 'Download with watermark coming next', type: KubsToastType.info);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: KubsHubLoader(size: 80, showWordmark: false)),
      );
    }
    if (_videos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: const Center(child: Text('No videos yet', style: TextStyle(color: AppTheme.textSecondary))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _controller,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        itemBuilder: (context, i) {
          final v = _videos[i];
          return _ShortItem(
            video: v,
            onLongPress: () => _onLongPress(v),
            onLike: () async {
              try {
                await ApiService.likeVideo(v['id']);
                if (context.mounted) KubsToast.show(context, message: 'Liked', type: KubsToastType.success);
              } catch (e) {
                if (context.mounted) {
                  KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
                }
              }
            },
            onComment: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => CommentsSheet(postId: v['id'], type: 'videos'),
              );
            },
            onShare: () => _onLongPress(v),
          );
        },
      ),
    );
  }
}

class _ShortItem extends StatefulWidget {
  final Map<String, dynamic> video;
  final VoidCallback onLongPress;
  final Future<void> Function() onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  const _ShortItem({
    required this.video,
    required this.onLongPress,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  @override
  State<_ShortItem> createState() => _ShortItemState();
}

class _ShortItemState extends State<_ShortItem> {
  bool _playing = true;

  @override
  Widget build(BuildContext context) {
    final v = widget.video;
    return GestureDetector(
      onTap: () => setState(() => _playing = !_playing),
      onLongPress: widget.onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: AppTheme.surfaceLight,
            child: Center(
              child: Icon(
                _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                size: 72,
                color: Colors.white54,
              ),
            ),
          ),
          // Right side actions
          Positioned(
            right: 8,
            bottom: 100,
            child: Column(
              children: [
                _ActionBtn(icon: Icons.favorite, label: '${v['likes'] ?? 0}', onTap: widget.onLike),
                const SizedBox(height: 16),
                _ActionBtn(icon: Icons.chat_bubble, label: '${v['commentsCount'] ?? 0}', onTap: widget.onComment),
                const SizedBox(height: 16),
                _ActionBtn(icon: Icons.bookmark_border, label: 'Save', onTap: () {}),
                const SizedBox(height: 16),
                _ActionBtn(icon: Icons.share, label: 'Share', onTap: widget.onShare),
              ],
            ),
          ),
          // Bottom info
          Positioned(
            left: 16,
            bottom: 40,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('@${v['username'] ?? 'user'}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 6),
                Text(v['caption'] ?? v['title'] ?? '', style: const TextStyle(fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
