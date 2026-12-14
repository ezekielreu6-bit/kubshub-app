import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _twoFactorEnabled = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() => _loading = true);
    try {
      final status = await ApiService.get2faStatus();
      if (mounted) setState(() => _twoFactorEnabled = status['enabled'] == true);
    } catch (_) {}
    finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Two-Factor Authentication', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: const Icon(Icons.security, color: AppTheme.accent),
            title: const Text('Authenticator app (TOTP)'),
            subtitle: Text(_twoFactorEnabled ? 'Enabled' : 'Off', style: const TextStyle(color: AppTheme.textSecondary)),
            trailing: _loading
                ? const SizedBox(width: 20, height: 20, child: KubsHubLoader(size: 20, showWordmark: false))
                : Switch(
                    value: _twoFactorEnabled,
                    activeColor: AppTheme.accent,
                    onChanged: (v) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(v ? 'Opening TOTP setup…' : 'Disable requires a code')),
                      );
                    },
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.password, color: AppTheme.accent),
            title: const Text('Change password'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.devices, color: AppTheme.accent),
            title: const Text('Active sessions'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () {},
          ),
          const Divider(color: AppTheme.border),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Danger Zone', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppTheme.danger),
            title: const Text('Delete account', style: TextStyle(color: AppTheme.danger)),
            subtitle: const Text('Permanently delete your account and data', style: TextStyle(color: AppTheme.textSecondary)),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.surface,
                  title: const Text('Delete account?'),
                  content: const Text('This action cannot be undone.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Account deletion will be wired to the backend')),
                        );
                      },
                      child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
