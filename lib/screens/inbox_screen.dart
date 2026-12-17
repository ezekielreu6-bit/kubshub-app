import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/kubs_toast.dart';
import 'chat_detail_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});
  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  List<Map<String, dynamic>>? _chats, _requests, _activity;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait([ApiService.getChats(), ApiService.getFollowRequests(), ApiService.getPlatformNotifications()]);
      if (!mounted) return;
      setState(() {
        _chats = listOf(r[0], 'chats');
        _requests = listOf(r[1], 'requests');
        _activity = listOf(r[2], 'notifications');
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await _load();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: errorText(e), type: KubsToastType.error);
    }
  }

  String _name(Map c) {
    final me = idOf(context.read<AuthProvider>().currentUser);
    final names = c['participantNames'];
    final others = names is Map ? names.entries.where((e) => e.key != me).map((e) => e.value).toList() : const [];
    final other = others.isEmpty ? null : others.first;
    return '${c['chatName'] ?? c['name'] ?? c['otherName'] ?? c['otherUser']?['username'] ?? other ?? 'Chat'}';
  }

  void _open(String id, String name) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => ChatDetailScreen(chatId: id, name: name))).then((_) => _load());

  Future<void> _newChat() async {
    final c = TextEditingController();
    final username = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New chat'),
        content: TextField(controller: c, decoration: const InputDecoration(hintText: 'Username')),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Start chat'))],
      ),
    );
    if (username == null || username.isEmpty) return;
    await _run(() async {
      final d = await ApiService.getUserByUsername(username);
      final u = Map<String, dynamic>.from(d['user'] ?? d);
      final res = await ApiService.createPrivateChat(otherUid: idOf(u), otherName: u['username']);
      if (mounted) _open('${res['chatId'] ?? res['id'] ?? res['chat']?['id']}', username);
    });
  }

  Widget _list(List<Map<String, dynamic>>? items, String empty, Widget Function(Map<String, dynamic>) row) {
    if (_error != null) return Center(child: TextButton(onPressed: _load, child: Text('$_error. Retry')));
    if (items == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(children: [
        if (items.isEmpty) Padding(padding: const EdgeInsets.all(48), child: Center(child: Text(empty))),
        ...items.map(row),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inbox'),
          actions: [IconButton(icon: const Icon(Icons.edit_square), onPressed: _newChat)],
          bottom: const TabBar(tabs: [Tab(text: 'Chats'), Tab(text: 'Requests'), Tab(text: 'Activity')]),
        ),
        body: TabBarView(children: [
          _list(_chats, 'No chats yet', (c) {
            final last = c['lastMessage'];
            final unread = c['unreadCount'] ?? 0;
            return ListTile(
              leading: CircleAvatar(child: Text(_name(c).characters.first.toUpperCase())),
              title: Text(_name(c)),
              subtitle: Text('${last is Map ? last['text'] ?? 'Media' : last ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: unread is int && unread > 0 ? Badge(label: Text('$unread')) : null,
              onTap: () {
                ApiService.markChatRead(idOf(c)).ignore();
                _open(idOf(c), _name(c));
              },
            );
          }),
          _list(_requests, 'No follow requests', (r) => ListTile(
                title: Text('${r['username'] ?? r['fromUsername'] ?? 'Someone'}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.check), onPressed: () => _run(() => ApiService.respondFollowRequest(idOf(r), true))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => _run(() => ApiService.respondFollowRequest(idOf(r), false))),
                ]),
              )),
          _list(_activity, 'No activity yet', (n) {
            final who = n['username'] ?? n['fromUsername'] ?? n['actor']?['username'];
            final kind = '${n['type'] ?? n['title'] ?? ''}';
            final text = who != null
                ? '@$who ${kind.toLowerCase().contains('like') ? 'liked your post' : (n['message'] ?? n['text'] ?? kind)}'
                : '${n['title'] ?? n['message'] ?? n['text'] ?? 'Update'}';
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.favorite, size: 18)),
              title: Text(text),
              subtitle: n['body'] == null ? null : Text('${n['body']}', style: const TextStyle(color: AppTheme.textSecondary)),
            );
          }),
        ]),
      ),
    );
  }
}
