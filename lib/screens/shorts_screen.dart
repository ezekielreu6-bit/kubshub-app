import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/kubs_toast.dart';

class ShortsScreen extends StatelessWidget {
  final String? initialId;
  const ShortsScreen({super.key, this.initialId});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, title: const Text('Shorts')),
        body: Load(
          fetch: () async {
            final all = listOf(await ApiService.getVideos(), 'videos');
            final i = all.indexWhere((v) => idOf(v) == initialId);
            if (i > 0) all.insert(0, all.removeAt(i));
            return all;
          },
          builder: (videos) => PageView(
            scrollDirection: Axis.vertical,
            children: [for (final v in videos) _Video(v)],
          ),
        ),
      );
}

class _Video extends StatefulWidget {
  final Map<String, dynamic> v;
  const _Video(this.v);
  @override
  State<_Video> createState() => _VideoState();
}

class _VideoState extends State<_Video> {
  late final c = VideoPlayerController.networkUrl(Uri.parse('${widget.v['videoUrl'] ?? widget.v['url'] ?? ''}'));
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    c.initialize().then((_) {
      if (!mounted) return;
      c.setLooping(true);
      c.play();
      setState(() {});
    }).catchError((_) {});
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    return GestureDetector(
      onTap: () => c.value.isPlaying ? c.pause() : c.play(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: c.value.isInitialized
                ? AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c))
                : const CircularProgressIndicator(color: Colors.white),
          ),
          if (!c.value.isPlaying)
            const Center(child: Icon(Icons.play_arrow, color: Colors.white70, size: 72)),
          Positioned(
            left: 16,
            right: 80,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 16, backgroundColor: AppTheme.surfaceLight, child: Text('${(v['username'] ?? '?')[0]}'.toUpperCase())),
                    const SizedBox(width: 8),
                    Text('@${v['username'] ?? 'user'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 28),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: Colors.white54),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Follow', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(v['caption'] ?? v['title'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Positioned(
            right: 8,
            bottom: 40,
            child: Column(
              children: [
                _btn(Icons.favorite, 'Like', () async {
                  setState(() => _liked = !_liked);
                  try {
                    await ApiService.likeVideo(idOf(v));
                  } catch (e) {
                    setState(() => _liked = !_liked);
                  }
                }, active: _liked),
                _btn(Icons.chat_bubble_outline, 'Comment', () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CommentsSheet(postId: idOf(v), type: 'videos'),
                  );
                }),
                _btn(Icons.share_outlined, 'Share', () => native.invokeMethod('share', 'https://kubshub.vercel.app/video/${v['id']}')),
                _btn(Icons.download_outlined, 'Save', () async {
                  try {
                    await ApiService.saveVideo(idOf(v));
                    if (context.mounted) KubsToast.show(context, message: 'Saved', type: KubsToastType.success);
                  } catch (e) {
                    if (context.mounted) KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
                  }
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, String label, VoidCallback onTap, {bool active = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, color: active ? AppTheme.danger : Colors.white, size: 28),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
