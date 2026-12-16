import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';
import 'photo_viewer_screen.dart';

class WallpapersScreen extends StatefulWidget {
  const WallpapersScreen({super.key});

  @override
  State<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends State<WallpapersScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getWallpapers(limit: 40);
      final list = (data['wallpapers'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wallpapers')),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 64, showWordmark: false))
          : _items.isEmpty
              ? const Center(child: Text('No wallpapers yet', style: TextStyle(color: AppTheme.textSecondary)))
              : RefreshIndicator(
                  color: AppTheme.accent,
                  onRefresh: _load,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: _items.length,
                    itemBuilder: (context, i) {
                      final w = _items[i];
                      final url = w['imageUrl'] ?? w['url'] ?? '';
                      return GestureDetector(
                        onTap: () {
                          if (url.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url, username: w['username'], wallpaperId: '${w['id']}')),
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: url.isNotEmpty
                              ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover)
                              : Container(color: AppTheme.surfaceLight, child: const Icon(Icons.image, color: AppTheme.textSecondary)),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
