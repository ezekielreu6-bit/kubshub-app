import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FollowingScreen extends StatelessWidget {
  final String title;
  const FollowingScreen({super.key, this.title = 'Following'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: 12,
        itemBuilder: (context, i) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.surfaceLight,
              child: Text('${i + 1}'),
            ),
            title: Text('user${i + 1}'),
            subtitle: const Text('@animefan', style: TextStyle(color: AppTheme.textSecondary)),
            trailing: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.accent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Following', style: TextStyle(color: AppTheme.accent, fontSize: 13)),
            ),
          );
        },
      ),
    );
  }
}
