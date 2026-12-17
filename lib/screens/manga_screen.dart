import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/data.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';

/// Manga reader using MangaDex. Only safe-rated titles. Chapters can be saved offline.
class MangaScreen extends StatefulWidget {
  const MangaScreen({super.key});

  @override
  State<MangaScreen> createState() => _MangaScreenState();
}

class _MangaScreenState extends State<MangaScreen> {
  final _q = TextEditingController();
  List<Map<String, dynamic>> _manga = [];
  bool _loading = true;
  Set<String> _saved = {};

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _search('');
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<Directory> _cacheDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/manga');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<void> _loadSaved() async {
    final dir = await _cacheDir();
    final ids = dir.listSync().whereType<Directory>().map((d) => d.path.split('/').last).toSet();
    if (mounted) setState(() => _saved = ids);
  }

  Future<void> _search(String q) async {
    setState(() => _loading = true);
    try {
      final uri = Uri.https('api.mangadex.org', '/manga', {
        'limit': '20',
        'contentRating[]': 'safe',
        'includes[]': 'cover_art',
        'order[followedCount]': 'desc',
        if (q.trim().isNotEmpty) 'title': q.trim(),
      });
      final res = await http.get(uri, headers: {'User-Agent': 'KubsHub/1.0'});
      if (res.statusCode != 200) throw Exception('MangaDex ${res.statusCode}');
      final data = jsonDecode(res.body);
      final list = (data['data'] as List?) ?? [];
      final out = <Map<String, dynamic>>[];
      for (final m in list) {
        final attrs = m['attributes'] is Map ? m['attributes'] as Map : {};
        final titles = attrs['title'] is Map ? attrs['title'] as Map : {};
        final title = '${titles['en'] ?? titles.values.firstOrNull ?? 'Untitled'}';
        String? cover;
        for (final rel in (m['relationships'] as List?) ?? []) {
          if (rel is Map && rel['type'] == 'cover_art') {
            final file = rel['attributes']?['fileName'];
            if (file != null) cover = 'https://uploads.mangadex.org/covers/${m['id']}/$file.256.jpg';
          }
        }
        out.add({'id': m['id'], 'title': title, 'cover': cover, 'desc': ''});
      }
      if (mounted) setState(() { _manga = out; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manga'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_done),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedMangaScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _q,
              decoration: InputDecoration(
                hintText: 'Search manga',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppTheme.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              ),
              onSubmitted: _search,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
                : _manga.isEmpty
                    ? const Center(child: Text('No manga found', style: TextStyle(color: AppTheme.textSecondary)))
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.65),
                        itemCount: _manga.length,
                        itemBuilder: (context, i) {
                          final m = _manga[i];
                          final saved = _saved.contains(m['id']);
                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MangaDetailScreen(manga: m))),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          width: double.infinity,
                                          color: AppTheme.surfaceLight,
                                          child: m['cover'] != null ? CachedNetworkImage(imageUrl: m['cover'], fit: BoxFit.cover) : null,
                                        ),
                                      ),
                                      if (saved)
                                        const Positioned(top: 6, right: 6, child: Icon(Icons.download_done, color: AppTheme.accent, size: 20)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(m['title'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class MangaDetailScreen extends StatefulWidget {
  final Map<String, dynamic> manga;
  const MangaDetailScreen({super.key, required this.manga});

  @override
  State<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends State<MangaDetailScreen> {
  List<Map<String, dynamic>> _chapters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uri = Uri.https('api.mangadex.org', '/manga/${widget.manga['id']}/feed', {
        'limit': '50',
        'translatedLanguage[]': 'en',
        'order[chapter]': 'asc',
        'contentRating[]': 'safe',
      });
      final res = await http.get(uri, headers: {'User-Agent': 'KubsHub/1.0'});
      final data = jsonDecode(res.body);
      final list = (data['data'] as List?) ?? [];
      setState(() {
        _chapters = list.map((c) => {
          'id': c['id'],
          'chapter': c['attributes']?['chapter'] ?? '?',
          'title': c['attributes']?['title'] ?? '',
        }).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _download(Map c) async {
    try {
      final pages = await _fetchPages(c['id']);
      final base = await getApplicationDocumentsDirectory();
      final dir = Directory('${base.path}/manga/${widget.manga['id']}/${c['id']}');
      dir.createSync(recursive: true);
      File('${dir.path}/meta.json').writeAsStringSync(jsonEncode({
        'mangaId': widget.manga['id'],
        'title': widget.manga['title'],
        'cover': widget.manga['cover'],
        'chapter': c['chapter'],
        'chapterTitle': c['title'],
      }));
      for (var i = 0; i < pages.length; i++) {
        final bytes = await http.readBytes(Uri.parse(pages[i]));
        File('${dir.path}/$i.jpg').writeAsBytesSync(bytes);
      }
      if (mounted) KubsToast.show(context, message: 'Chapter ${c['chapter']} saved', type: KubsToastType.success);
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.manga['title']),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => native.invokeMethod('share', 'https://kubshub.vercel.app/manga/${widget.manga['id']}'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
          : ListView.builder(
              itemCount: _chapters.length,
              itemBuilder: (context, i) {
                final c = _chapters[i];
                return ListTile(
                  title: Text('Chapter ${c['chapter']}'),
                  subtitle: c['title'].toString().isNotEmpty ? Text(c['title']) : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.download_outlined, color: AppTheme.accent),
                    onPressed: () => _download(c),
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MangaReaderScreen(chapterId: c['id'], title: 'Ch. ${c['chapter']}'))),
                );
              },
            ),
    );
  }
}

Future<List<String>> _fetchPages(String chapterId) async {
  final res = await http.get(Uri.parse('https://api.mangadex.org/at-home/server/$chapterId'));
  final data = jsonDecode(res.body);
  final base = data['baseUrl'];
  final hash = data['chapter']?['hash'];
  final files = (data['chapter']?['data'] as List?) ?? [];
  return files.map((f) => '$base/data/$hash/$f').toList();
}

class MangaReaderScreen extends StatefulWidget {
  final String chapterId;
  final String title;
  final List<String>? localPages;
  const MangaReaderScreen({super.key, required this.chapterId, required this.title, this.localPages});

  @override
  State<MangaReaderScreen> createState() => _MangaReaderScreenState();
}

class _MangaReaderScreenState extends State<MangaReaderScreen> {
  List<String> _pages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.localPages != null) {
      _pages = widget.localPages!;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final pages = await _fetchPages(widget.chapterId);
      setState(() { _pages = pages; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(widget.title)),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: _pages.length,
              itemBuilder: (context, i) {
                final p = _pages[i];
                final isLocal = p.startsWith('/');
                return InteractiveViewer(
                  child: Center(
                    child: isLocal
                        ? Image.file(File(p), fit: BoxFit.contain)
                        : CachedNetworkImage(imageUrl: p, fit: BoxFit.contain),
                  ),
                );
              },
            ),
    );
  }
}

class SavedMangaScreen extends StatefulWidget {
  const SavedMangaScreen({super.key});

  @override
  State<SavedMangaScreen> createState() => _SavedMangaScreenState();
}

class _SavedMangaScreenState extends State<SavedMangaScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final base = await getApplicationDocumentsDirectory();
    final root = Directory('${base.path}/manga');
    if (!root.existsSync()) {
      setState(() => _loading = false);
      return;
    }
    final items = <Map<String, dynamic>>[];
    for (final manga in root.listSync().whereType<Directory>()) {
      for (final ch in manga.listSync().whereType<Directory>()) {
        final meta = File('${ch.path}/meta.json');
        if (!meta.existsSync()) continue;
        final data = jsonDecode(meta.readAsStringSync());
        final pages = ch.listSync().whereType<File>().where((f) => f.path.endsWith('.jpg')).map((f) => f.path).toList()..sort();
        items.add({...data, 'pages': pages, 'dir': ch.path});
      }
    }
    setState(() { _items = items; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved manga')),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
          : _items.isEmpty
              ? const Center(child: Text('Nothing saved yet', style: TextStyle(color: AppTheme.textSecondary)))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final it = _items[i];
                    return ListTile(
                      leading: it['cover'] != null ? Image.network(it['cover'], width: 40, fit: BoxFit.cover) : const Icon(Icons.menu_book),
                      title: Text(it['title'] ?? ''),
                      subtitle: Text('Chapter ${it['chapter']}'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MangaReaderScreen(chapterId: '', title: 'Ch. ${it['chapter']}', localPages: List<String>.from(it['pages']))),
                      ),
                    );
                  },
                ),
    );
  }
}
