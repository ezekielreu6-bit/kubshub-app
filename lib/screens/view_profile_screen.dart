import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ViewProfileScreen extends StatelessWidget {
  final String userId;
  final String username;
  const ViewProfileScreen({super.key, required this.userId, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('@$username')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(radius: 48, backgroundColor: AppTheme.surfaceLight, child: Icon(Icons.person, size: 48)),
            const SizedBox(height: 12),
            Text(username, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('@username', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _Stat('128', 'Posts'),
                _Stat('4.2k', 'Followers'),
                _Stat('312', 'Following'),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ElevatedButton(onPressed: () {}, child: const Text('Follow')),
            ),
            const SizedBox(height: 24),
            const Divider(color: AppTheme.border),
            const SizedBox(height: 40),
            const Icon(Icons.grid_on, size: 40, color: AppTheme.textSecondary),
            const SizedBox(height: 8),
            const Text('No posts yet', style: TextStyle(color: AppTheme.textSecondary)),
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
