import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import 'manga_screen.dart';
import 'photo_viewer_screen.dart';
import 'shorts_screen.dart';
import 'view_profile_screen.dart';

/// Opens the exact content a shared link points at.
Future<void> openSharedLink(BuildContext context, Uri uri) async {
  final parts = uri.pathSegments;
  if (parts.isEmpty) return;
  final kind = parts[0];
  final id = parts.length > 1 ? parts[1] : null;

  try {
    if (kind == 'wallpaper' && id != null) {
      final w = await ApiService.getWallpaper(id);
      final url = '${w['imageUrl'] ?? w['url'] ?? ''}';
      if (url.isEmpty || !context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url, username: w['username'], wallpaperId: id)));
    } else if ((kind == 'video' || kind == 'shorts') && id != null) {
      if (!context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => ShortsScreen(initialId: id)));
    } else if (kind == 'post' && id != null) {
      final p = await ApiService.getFeedPost(id);
      final url = (p['imageUrls'] is List && (p['imageUrls'] as List).isNotEmpty) ? '${p['imageUrls'][0]}' : '${p['imageUrl'] ?? ''}';
      if (url.isEmpty || !context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url, username: p['username'])));
    } else if (kind == 'manga' && id != null) {
      if (!context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => MangaDetailScreen(manga: {'id': id, 'title': 'Manga'})));
    } else if (parts.length == 1 && RegExp(r'^[A-Za-z0-9_]{1,30}$').hasMatch(kind)) {
      final found = await ApiService.getUserByUsername(kind);
      final uid = idOf(found['user'] ?? found);
      if (uid.isEmpty || !context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => ViewProfileScreen(userId: uid, username: kind)));
    }
  } catch (_) {}
}
