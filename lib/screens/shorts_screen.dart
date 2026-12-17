import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';
import 'package:video_player/video_player.dart';
import '../widgets/comments_sheet.dart';

class ShortsScreen extends StatelessWidget {
  final String? initialId;
  const ShortsScreen({super.key, this.initialId});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(title: const Text('Shorts')),
        body: Load(
          fetch: () async {
            final all = listOf(await ApiService.getVideos(), 'videos');
            final i = all.indexWhere((v) => idOf(v) == initialId);
            if (i > 0) all.insert(0, all.removeAt(i));
            return all;
          },
          builder: (videos) => PageView(scrollDirection: Axis.vertical, children: [for (final v in videos) _Video(v)]),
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
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => c.value.isPlaying ? c.pause() : c.play(),
        child: Stack(children: [
          Center(child: c.value.isInitialized ? AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)) : const CircularProgressIndicator()),
          Positioned(left: 16, bottom: 24, child: Text('@${widget.v['username'] ?? ''}  ${widget.v['caption'] ?? ''}')),
          Positioned(
            right: 8,
            bottom: 80,
            child: Column(children: [
              IconButton(icon: const Icon(Icons.favorite), onPressed: () => ApiService.likeVideo(idOf(widget.v)).then((_) {}).catchError((_) {})),
              IconButton(
                  icon: const Icon(Icons.chat_bubble),
                  onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => CommentsSheet(postId: idOf(widget.v), type: 'videos'))),
              IconButton(icon: const Icon(Icons.share), onPressed: () => native.invokeMethod('share', 'https://kubshub.vercel.app/video/${widget.v['id']}')),
            ]),
          ),
        ]),
      );
}
