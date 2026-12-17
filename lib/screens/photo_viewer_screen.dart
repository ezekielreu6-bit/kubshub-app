import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/kubs_toast.dart';

class PhotoViewerScreen extends StatefulWidget {
  final String url;
  final String? username;
  final String? wallpaperId;
  const PhotoViewerScreen({super.key, required this.url, this.username, this.wallpaperId});
  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  bool _loved = false;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _love() async {
    final r = await ApiService.likeWallpaper(widget.wallpaperId!);
    _loved = r is Map && r['liked'] is bool ? r['liked'] : !_loved;
  }

  Future<void> _apply() async {
    final res = await http.get(Uri.parse(widget.url));
    if (res.statusCode != 200) throw Exception('Could not download the image');
    await native.invokeMethod('setWallpaper', res.bodyBytes);
    if (mounted) KubsToast.show(context, message: 'Wallpaper applied', type: KubsToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: widget.username != null ? Text('@${widget.username}') : null),
      body: Center(
        child: InteractiveViewer(maxScale: 4, child: CachedNetworkImage(imageUrl: widget.url, fit: BoxFit.contain)),
      ),
      bottomNavigationBar: SafeArea(
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          if (widget.wallpaperId != null) ...[
            IconButton(
              icon: Icon(_loved ? Icons.favorite : Icons.favorite_border, color: _loved ? AppTheme.danger : Colors.white),
              onPressed: _busy ? null : () => _run(_love),
            ),
            ElevatedButton(onPressed: _busy ? null : () => _run(_apply), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Apply as wallpaper'))),
          ] else if (widget.username != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('@${widget.username}', style: const TextStyle(color: Colors.white)),
              ),
            ),
          IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: () => native.invokeMethod('share', widget.wallpaperId != null ? 'https://kubshub.vercel.app/wallpaper/${widget.wallpaperId}' : widget.url)),
        ]),
      ),
    );
  }
}
