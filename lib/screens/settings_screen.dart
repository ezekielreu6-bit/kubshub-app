import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _twoFactorEnabled = false;
  bool _loading2fa = false;

  @override
  void initState() {
    super.initState();
    _load2faStatus();
  }

  Future<void> _load2faStatus() async {
    setState(() => _loading2fa = true);
    try {
      final status = await ApiService.get('/2fa/status');
      if (mounted) {
        setState(() => _twoFactorEnabled = status['enabled'] == true);
      }
    } catch (_) {}
    finally {
      if (mounted) setState(() => _loading2fa = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.person_outline, color: AppTheme.accent),
            title: Text('Edit Profile'),
            trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_none, color: AppTheme.accent),
            title: Text('Notifications'),
            trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ),
          ListTile(
            leading: const Icon(Icons.security, color: AppTheme.accent),
            title: const Text('Two-Factor Authentication'),
            subtitle: Text(_twoFactorEnabled ? 'Enabled' : 'Off'),
            trailing: _loading2fa
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: KubsHubLoader(size: 20, showWordmark: false),
                  )
                : Switch(
                    value: _twoFactorEnabled,
                    activeColor: AppTheme.accent,
                    onChanged: (v) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('2FA setup will be fully wired next')),
                      );
                    },
                  ),
          ),
          const ListTile(
            leading: Icon(Icons.workspace_premium, color: AppTheme.accent),
            title: Text('Premium'),
            trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ),
          const ListTile(
            leading: Icon(Icons.dark_mode_outlined, color: AppTheme.accent),
            title: Text('Appearance'),
            trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ),
          const Divider(color: AppTheme.border),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.danger),
            title: const Text('Log out', style: TextStyle(color: AppTheme.danger)),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
