import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _users = [];
  List<dynamic> _reports = [];
  bool _loading = true;
  int _tab = 0;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final stats = await ApiService.get('/admin/stats');
      final users = await ApiService.get('/admin/users?filter=all');
      final reports = await ApiService.get('/admin/reports');
      setState(() {
        _stats = stats;
        _users = (users['users'] as List?) ?? [];
        _reports = (reports['reports'] as List?) ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  Future<void> _searchUsers(String q) async {
    if (q.trim().length < 2) return;
    try {
      final data = await ApiService.get('/admin/users?q=${Uri.encodeComponent(q.trim())}');
      setState(() => _users = (data['users'] as List?) ?? []);
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  Future<void> _ban(String id, bool ban) async {
    try {
      await ApiService.post('/admin/users/$id/ban', {'banned': ban});
      await _load();
      if (mounted) KubsToast.show(context, message: ban ? 'User banned' : 'User unbanned', type: KubsToastType.success);
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  Future<void> _toggleAdmin(String id, bool make) async {
    try {
      await ApiService.patch('/admin/users/$id/admin-status', {'makeAdmin': make});
      await _load();
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }


  Future<void> _verify(String id, bool verified) async {
    try {
      await ApiService.patch('/admin/users/$id/verified-status', {'verified': verified});
      await _load();
      if (mounted) KubsToast.show(context, message: verified ? 'Verified' : 'Verification removed', type: KubsToastType.success);
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 64, showWordmark: false))
          : Column(
              children: [
                Row(children: [
                  _tabBtn(0, 'Stats'),
                  _tabBtn(1, 'Users'),
                  _tabBtn(2, 'Reports'),
                ]),
                Expanded(
                  child: _tab == 0 ? _statsView() : _tab == 1 ? _usersView() : _reportsView(),
                ),
              ],
            ),
    );
  }

  Widget _tabBtn(int i, String label) {
    final selected = _tab == i;
    return Expanded(
      child: TextButton(
        onPressed: () => setState(() => _tab = i),
        child: Text(label, style: TextStyle(color: selected ? AppTheme.accent : AppTheme.textSecondary, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
      ),
    );
  }

  Widget _statsView() {
    final s = _stats ?? {};
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _statCard('Users', s['users']),
        _statCard('Verified', s['verified']),
        _statCard('Videos', s['videos']),
        _statCard('Wallpapers', s['wallpapers']),
        _statCard('Admins', s['admins']),
        _statCard('Pro', s['pro']),
        _statCard('Pending Reports', s['pendingReports']),
      ],
    );
  }

  Widget _statCard(String label, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('${value ?? 0}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.accent)),
        ],
      ),
    );
  }

  Widget _usersView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search username or email',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onSubmitted: _searchUsers,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _users.length,
            itemBuilder: (context, i) {
              final u = _users[i] as Map;
              final isAdmin = u['isAdmin'] == true;
              final banned = u['banned'] == true;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.surfaceLight,
                  backgroundImage: (u['avatarUrl'] as String?)?.isNotEmpty == true ? CachedNetworkImageProvider(u['avatarUrl']) : null,
                  child: (u['avatarUrl'] as String?)?.isNotEmpty != true ? Text((u['username'] ?? '?')[0].toUpperCase()) : null,
                ),
                title: Row(
                  children: [
                    Text(u['username'] ?? ''),
                    if (u['isVerified'] == true) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, color: AppTheme.accent, size: 16)),
                    if (u['isPro'] == true) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.workspace_premium, color: Colors.amber, size: 16)),
                  ],
                ),
                subtitle: Text(u['email'] ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'ban') _ban(u['id'], !banned);
                    if (v == 'admin') _toggleAdmin(u['id'], !isAdmin);
                    if (v == 'verify') _verify(u['id'], u['isVerified'] != true);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'ban', child: Text(banned ? 'Unban' : 'Ban')),
                    PopupMenuItem(value: 'admin', child: Text(isAdmin ? 'Remove admin' : 'Make admin')),
                    PopupMenuItem(value: 'verify', child: Text(u['isVerified'] == true ? 'Remove verified' : 'Verify')),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _reportsView() {
    if (_reports.isEmpty) return const Center(child: Text('No pending reports', style: TextStyle(color: AppTheme.textSecondary)));
    return ListView.builder(
      itemCount: _reports.length,
      itemBuilder: (context, i) {
        final r = _reports[i] as Map;
        final user = r['reportedUser'] as Map?;
        return ListTile(
          title: Text(r['reason'] ?? 'Report'),
          subtitle: Text('${r['contentType'] ?? ''} · ${user?['username'] ?? ''}', style: const TextStyle(color: AppTheme.textSecondary)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check, color: AppTheme.success),
                onPressed: () async {
                  await ApiService.patch('/admin/reports/${r['id']}', {'action': 'action'});
                  await _load();
                },
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.danger),
                onPressed: () async {
                  await ApiService.patch('/admin/reports/${r['id']}', {'action': 'dismiss'});
                  await _load();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
