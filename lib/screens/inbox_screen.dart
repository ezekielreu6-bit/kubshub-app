import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'chat_detail_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      body: ListView.separated(
        itemCount: 6,
        separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border),
        itemBuilder: (context, i) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.surfaceLight,
              child: Text('${i + 1}'),
            ),
            title: Text('user${i + 1}'),
            subtitle: const Text('Hey! Check this out', style: TextStyle(color: AppTheme.textSecondary)),
            trailing: const Text('2h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailScreen(chatId: 'chat_$i', name: 'user${i + 1}'),
              ),
            ),
          );
        },
      ),
    );
  }
}
