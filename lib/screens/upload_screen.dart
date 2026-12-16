import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_toast.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  int _mode = 0; // 0 feed, 1 wallpapers, 2 shorts
  final _caption = TextEditingController();
  bool _posting = false;

  final _modes = ['Feed', 'Wallpapers', 'Shorts'];

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    setState(() => _posting = true);
    try {
      final data = {'caption': _caption.text.trim()};
      if (_mode == 0) {
        await ApiService.createFeedPost(data);
      } else if (_mode == 1) {
        await ApiService.createWallpaper(data);
      } else {
        await ApiService.createVideo(data);
      }
      if (mounted) {
        KubsToast.show(context, message: 'Posted to ${_modes[_mode]}', type: KubsToastType.success);
        _caption.clear();
      }
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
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
              onPressed: _posting ? null : _post,
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: const Text('Post', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Mode selector
          Row(
            children: List.generate(_modes.length, (i) {
              final selected = _mode == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _mode = i),
                  child: Container(
                    margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.accent.withOpacity(0.2) : AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
                    ),
                    child: Text(
                      _modes[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? AppTheme.accent : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          // Media preview area
          AspectRatio(
            aspectRatio: _mode == 2 ? 9 / 16 : 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 48, color: AppTheme.accent),
                    SizedBox(height: 8),
                    Text('Tap to choose media', style: TextStyle(color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Quick tools
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _tool('Crop', Icons.crop),
              _tool('Filters', Icons.filter),
              _tool('Text', Icons.text_fields),
              if (_mode == 2) _tool('Sound', Icons.music_note),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _caption,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "What's happening? Add #tags or @friends",
            ),
          ),
          const SizedBox(height: 16),
          _row('Tag people', 'Add'),
          _row('Add location', 'None'),
          _row('Who can see this', 'Everyone'),
          if (_mode == 0) _row('Also share to Walls', 'Off'),
        ],
      ),
    );
  }

  Widget _tool(String label, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(color: AppTheme.surfaceLight, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _row(String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: Text(value, style: const TextStyle(color: AppTheme.textSecondary)),
      onTap: () {},
    );
  }
}
