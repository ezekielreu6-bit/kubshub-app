import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'account_screen.dart';
import 'security_screen.dart';
import 'premium_screen.dart';
import 'admin_screen.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Account', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppTheme.accent),
            title: const Text('Your account'),
            subtitle: const Text('Name, username, bio, website…', style: TextStyle(color: AppTheme.textSecondary)),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.security, color: AppTheme.accent),
            title: const Text('Security'),
            subtitle: const Text('Two-factor auth, password, sessions', style: TextStyle(color: AppTheme.textSecondary)),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecurityScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium, color: AppTheme.accent),
            title: const Text('Premium'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
          ),
          // Admin only
          if (context.watch<AuthProvider>().currentUser?['isAdmin'] == true)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: AppTheme.accent),
              title: const Text('Admin'),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())),
            ),
          const Divider(color: AppTheme.border),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('Preferences', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_none, color: AppTheme.accent),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _PlaceholderScreen(title: 'Notifications'))),
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined, color: AppTheme.accent),
            title: const Text('Appearance'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _PlaceholderScreen(title: 'Appearance'))),
          ),
          ListTile(
            leading: const Icon(Icons.language, color: AppTheme.accent),
            title: const Text('Language'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _PlaceholderScreen(title: 'Language'))),
          ),
          const Divider(color: AppTheme.border),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.danger),
            title: const Text('Log out', style: TextStyle(color: AppTheme.danger)),
            onTap: () {
              // handled higher up
            },
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title coming soon', style: const TextStyle(color: AppTheme.textSecondary)),
      ),
    );
  }
}
