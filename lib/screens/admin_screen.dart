import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 64, showWordmark: false))
          : Column(
              children: [
                Row(
                  children: [
                    _tabBtn(0, 'Stats'),
                    _tabBtn(1, 'Users'),
                    _tabBtn(2, 'Reports'),
                  ],
                ),
                Expanded(
                  child: _tab == 0
                      ? _statsView()
                      : _tab == 1
                          ? _usersView()
                          : _reportsView(),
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
          Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.accent)),
        ],
      ),
    );
  }

  Widget _usersView() {
    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, i) {
        final u = _users[i] as Map;
        return ListTile(
          title: Text(u['username'] ?? ''),
          subtitle: Text(u['email'] ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          trailing: u['isAdmin'] == true ? const Icon(Icons.admin_panel_settings, color: AppTheme.accent, size: 18) : null,
        );
      },
    );
  }

  Widget _reportsView() {
    if (_reports.isEmpty) return const Center(child: Text('No pending reports', style: TextStyle(color: AppTheme.textSecondary)));
    return ListView.builder(
      itemCount: _reports.length,
      itemBuilder: (context, i) {
        final r = _reports[i] as Map;
        return ListTile(
          title: Text(r['reason'] ?? 'Report'),
          subtitle: Text(r['contentType'] ?? '', style: const TextStyle(color: AppTheme.textSecondary)),
        );
      },
    );
  }
}
