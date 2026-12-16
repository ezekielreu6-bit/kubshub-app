import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String name;
  final String? avatarUrl;
  const ChatDetailScreen({super.key, required this.chatId, required this.name, this.avatarUrl});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getMessages(widget.chatId);
      final list = (data['messages'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        _messages = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    try {
      await ApiService.sendMessage(widget.chatId, {'text': text, 'type': 'text'});
      await _load();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  void _onLongPress(Map<String, dynamic> msg) {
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
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.emoji_emotions_outlined, color: AppTheme.accent),
              title: const Text('React'),
              onTap: () {
                Navigator.pop(ctx);
                _react(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: AppTheme.accent),
              title: const Text('Copy'),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: msg['text'] ?? ''));
                KubsToast.show(context, message: 'Copied', type: KubsToastType.success);
              },
            ),
            if (msg['senderId'] == 'me' || msg['isMe'] == true)
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.danger),
                title: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    await ApiService.deleteMessage(widget.chatId, msg['id']);
                    await _load();
                  } catch (e) {
                    if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
                  }
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _react(Map<String, dynamic> msg) async {
    final emojis = ['❤️', '😂', '😮', '😢', '👍', '🔥'];
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surface,
      builder: (ctx) => SafeArea(
        child: Wrap(
          alignment: WrapAlignment.center,
          children: emojis
              .map((e) => IconButton(
                    icon: Text(e, style: const TextStyle(fontSize: 28)),
                    onPressed: () => Navigator.pop(ctx, e),
                  ))
              .toList(),
        ),
      ),
    );
    if (chosen != null) {
      try {
        await ApiService.reactToMessage(widget.chatId, msg['id'], chosen);
        await _load();
      } catch (e) {
        if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
      }
    }
  }

  void _openGifPicker() async {
    final q = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final c = TextEditingController();
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('Search GIFs'),
          content: TextField(controller: c, decoration: const InputDecoration(hintText: 'Search...')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Search')),
          ],
        );
      },
    );
    if (q == null || q.isEmpty) return;
    try {
      final data = await ApiService.searchGifs(q);
      final results = (data['results'] as List?) ?? [];
      if (results.isEmpty) {
        if (mounted) KubsToast.show(context, message: 'No GIFs found', type: KubsToastType.info);
        return;
      }
      // Send the first result for now; full picker grid can be expanded later
      final gif = results.first as Map;
      await ApiService.sendMessage(widget.chatId, {
        'type': 'gif',
        'mediaUrl': gif['url'] ?? gif['mediaUrl'],
        'text': null,
      });
      await _load();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(radius: 16, backgroundColor: AppTheme.surfaceLight, child: Text(widget.name[0].toUpperCase())),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const Text('online', style: TextStyle(fontSize: 11, color: AppTheme.success)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: KubsHubLoader(size: 40, showWordmark: false))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) {
                      final msg = _messages[_messages.length - 1 - i];
                      final isMe = msg['isMe'] == true || msg['senderId'] == 'me';
                      final isGif = msg['type'] == 'gif' || msg['mediaUrl'] != null;
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: GestureDetector(
                          onLongPress: () => _onLongPress(msg),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: isMe ? AppTheme.accent : AppTheme.surface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: isGif && msg['mediaUrl'] != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(msg['mediaUrl'], fit: BoxFit.cover),
                                  )
                                : Text(msg['text'] ?? '', style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.gif_box_outlined, color: AppTheme.accent), onPressed: _openGifPicker),
                  IconButton(icon: const Icon(Icons.add_circle_outline, color: AppTheme.accent), onPressed: () {}),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Message...',
                        filled: true,
                        fillColor: AppTheme.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send, color: AppTheme.accent), onPressed: _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
