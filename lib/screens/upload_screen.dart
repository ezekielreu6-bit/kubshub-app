import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../services/media.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  static const modes = ['Feed', 'Wallpaper', 'Shorts'];
  int mode = 1;
  String? path;
  bool busy = false;
  final caption = TextEditingController();

  @override
  void dispose() {
    caption.dispose();
    super.dispose();
  }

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
        await ApiService.createWallpaper({...data, 'imageUrl': url, 'title': caption.text.trim()});
      } else {
        await ApiService.createVideo({...data, 'videoUrl': url, 'title': caption.text.trim()});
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New post'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: busy ? null : _post,
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: Text(busy ? '…' : 'Post'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(modes.length, (i) {
              final selected = mode == i;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(modes[i]),
                  selected: selected,
                  selectedColor: AppTheme.accent,
                  labelStyle: TextStyle(color: selected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w700),
                  backgroundColor: AppTheme.surfaceLight,
                  onSelected: (_) => setState(() { mode = i; path = null; }),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Center(
            child: GestureDetector(
              onTap: () async {
                final p = await pickFile(mode == 2 ? 'video/*' : 'image/*');
                if (p != null && mounted) setState(() => path = p);
              },
              child: Container(
                width: 220,
                height: 280,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.5), style: BorderStyle.solid),
                ),
                child: path != null && mode != 2
                    ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(path!), fit: BoxFit.cover))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(mode == 2 ? Icons.videocam_outlined : Icons.add_photo_alternate_outlined, color: AppTheme.accent, size: 40),
                          const SizedBox(height: 8),
                          Text(path == null ? 'Choose an ${mode == 2 ? 'video' : 'image'}' : 'Change', style: const TextStyle(fontWeight: FontWeight.w700)),
                          const Text('Preview shows here', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: caption,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Write a caption...',
              filled: true,
              fillColor: AppTheme.surfaceLight,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}
