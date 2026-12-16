import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum KubsToastType { success, error, info }

class KubsToast {
  static void show(
    BuildContext context, {
    required String message,
    String? title,
    KubsToastType type = KubsToastType.info,
  }) {
    final color = switch (type) {
      KubsToastType.success => AppTheme.success,
      KubsToastType.error => AppTheme.danger,
      KubsToastType.info => AppTheme.accent,
    };

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(message, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
