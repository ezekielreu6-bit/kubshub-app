import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KUBS Pro')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accentDark]),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(Icons.workspace_premium, color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: 16),
          const Center(child: Text('Unlock KUBS Pro', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Stand out with the Pro badge and download wallpapers without the watermark.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: _feature('Pro Badge', 'Shown on profile & posts', Icons.workspace_premium)),
              const SizedBox(width: 12),
              Expanded(child: _feature('No Watermark', 'Clean wallpaper downloads', Icons.download)),
            ],
          ),
          const SizedBox(height: 28),
          _planCard('Monthly Pro', '\\$4.99', 'per month', 'Flexible', true),
          const SizedBox(height: 12),
          _planCard('Annual Pro', '\\$39.99', 'per year • save 33%', 'Best Value', false),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Checkout will open once backend is fully connected')),
              );
            },
            child: const Text('Subscribe'),
          ),
        ],
      ),
    );
  }

  Widget _feature(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.accent),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _planCard(String title, String price, String period, String tag, bool selected) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? AppTheme.surfaceLight : AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? AppTheme.accent : AppTheme.border, width: selected ? 2 : 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text(tag, style: const TextStyle(fontSize: 10, color: AppTheme.accent, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                Text(period, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.accent)),
        ],
      ),
    );
  }
}
