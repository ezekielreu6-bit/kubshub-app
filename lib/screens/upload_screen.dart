import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import 'dart:io';
import '../services/media.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _S();
}

class _S extends State<UploadScreen> {
  static const modes = ['Feed', 'Wallpapers', 'Shorts'];
  int mode = 0;
  String? path;
  bool busy = false;
  final caption = TextEditingController();

  Future<void> _post() async {
    setState(() => busy = true);
    var message = 'Posted';
    try {
      if (path == null) throw Exception('Choose a file first');
      final url = await uploadFile(path!);
      final data = <String, dynamic>{'caption': caption.text.trim()};
      if (mode == 0) {
        await ApiService.createFeedPost({...data, 'imageUrls': [url]});
      } else if (mode == 1) {
        await ApiService.createWallpaper({...data, 'imageUrl': url});
      } else {
        await ApiService.createVideo({...data, 'videoUrl': url});
      }
      path = null;
      caption.clear();
    } catch (e) {
      message = errorText(e);
    }
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('New post'), actions: [TextButton(onPressed: busy ? null : _post, child: Text(busy ? 'Posting…' : 'Post'))]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<int>(
            segments: [for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(modes[i]))],
            selected: {mode},
            onSelectionChanged: (s) => setState(() { mode = s.first; path = null; }),
          ),
          const SizedBox(height: 16),
          if (path != null && mode != 2) Image.file(File(path!), height: 300),
          OutlinedButton(
            onPressed: () async {
              final p = await pickFile(mode == 2 ? 'video/*' : 'image/*');
              if (p != null && mounted) setState(() => path = p);
            },
            child: Text(path == null ? 'Choose media' : 'Change media'),
          ),
          TextField(controller: caption, maxLines: 3, decoration: const InputDecoration(hintText: 'Caption')),
        ]),
      );
}
