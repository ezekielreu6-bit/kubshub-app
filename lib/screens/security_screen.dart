import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/kubs_hub_loader.dart';
import '../widgets/kubs_toast.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _enabled = false;
  bool _loading = true;
  String? _qrUrl;
  String? _secret;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final status = await ApiService.get2faStatus();
      if (mounted) setState(() => _enabled = status['enabled'] == true);
    } catch (_) {}
    finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startSetup() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.start2faSetup();
      setState(() {
        _qrUrl = data['qr'] ?? data['qrCode'] ?? data['otpauth'];
        _secret = data['secret'];
        _loading = false;
      });
      if (mounted) _showEnableDialog();
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  void _showEnableDialog() {
    final code = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Enable TOTP'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_secret != null)
              SelectableText('Secret: $_secret', style: const TextStyle(fontSize: 13, color: AppTheme.accent)),
            const SizedBox(height: 12),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Enter 6-digit code'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.enable2fa(code.text.trim());
                await _load();
                if (mounted) KubsToast.show(context, message: 'TOTP enabled', type: KubsToastType.success);
              } catch (e) {
                if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
              }
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  Future<void> _disable() async {
    final code = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Disable TOTP'),
        content: TextField(
          controller: code,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Enter current code'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Disable', style: TextStyle(color: AppTheme.danger))),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ApiService.disable2fa(code.text.trim());
      await _load();
      if (mounted) KubsToast.show(context, message: 'TOTP disabled', type: KubsToastType.success);
    } catch (e) {
      if (mounted) KubsToast.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: KubsToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 48, showWordmark: false))
          : ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text('Two-Factor Authentication', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                ),
                ListTile(
                  leading: const Icon(Icons.security, color: AppTheme.accent),
                  title: const Text('Authenticator app (TOTP)'),
                  subtitle: Text(_enabled ? 'Enabled' : 'Off', style: const TextStyle(color: AppTheme.textSecondary)),
                  trailing: Switch(
                    value: _enabled,
                    activeColor: AppTheme.accent,
                    onChanged: (v) => v ? _startSetup() : _disable(),
                  ),
                ),
                const Divider(color: AppTheme.border),
                ListTile(
                  leading: const Icon(Icons.password, color: AppTheme.accent),
                  title: const Text('Change password'),
                  trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                  onTap: () async {
                    var message = 'Password reset email sent';
                    try {
                      await AuthService.resetPassword();
                    } catch (e) {
                      message = '$e';
                    }
                    if (mounted) KubsToast.show(context, message: message);
                  },
                ),
              ],
            ),
    );
  }
}
