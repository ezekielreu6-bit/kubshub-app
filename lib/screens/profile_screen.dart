import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'settings_screen.dart';
import 'edit_profile_screen.dart';
import 'following_screen.dart';
import 'premium_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(radius: 48, backgroundColor: AppTheme.surfaceLight, child: Icon(Icons.person, size: 48, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            const Text('Your Name', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('@username', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FollowingScreen(title: 'Followers'))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  _Stat('0', 'Posts'),
                  _Stat('0', 'Followers'),
                  _Stat('0', 'Following'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Edit Profile'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.accent),
                        shape: RoundedCornerShape(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Pro', style: TextStyle(color: AppTheme.accent)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: AppTheme.border),
            const SizedBox(height: 40),
            const Icon(Icons.grid_on, size: 40, color: AppTheme.textSecondary),
            const SizedBox(height: 8),
            const Text('No posts yet', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () => context.read<AuthState>().setAuthenticated(false),
              child: const Text('Log out', style: TextStyle(color: AppTheme.danger)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
