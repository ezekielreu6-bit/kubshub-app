import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'feed_screen.dart';
import 'wallpapers_screen.dart';
import 'upload_screen.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static const _icons = [
    _NavIcon(label: 'Home', asset: 'assets/icons/home.svg'),
    _NavIcon(label: 'Walls', asset: 'assets/icons/wallpaper.svg'),
    _NavIcon(label: 'Create', asset: 'assets/icons/add.svg'),
    _NavIcon(label: 'Inbox', asset: 'assets/icons/chat.svg'),
    _NavIcon(label: 'Profile', asset: 'assets/icons/profile.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final signedIn = context.watch<AuthProvider>().isAuthenticated;
    final current = !signedIn && _index > 1 ? 0 : _index;
    return Scaffold(
      body: IndexedStack(index: current, children: [
        const FeedScreen(),
        const WallpapersScreen(),
        // Built only when signed in, so they load fresh for that account.
        signedIn ? const UploadScreen() : const SizedBox(),
        signedIn ? const InboxScreen() : const SizedBox(),
        signedIn ? const ProfileScreen() : const SizedBox(),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_icons.length, (i) {
                final selected = current == i;
                final icon = _icons[i];
                return GestureDetector(
                  onTap: () async {
                    if (i > 1 && !ApiService.isSignedIn && await ApiService.onAuthRequired?.call() != true) return;
                    if (mounted) setState(() => _index = i);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          icon.asset,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            selected ? AppTheme.accent : AppTheme.textSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          icon.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? AppTheme.accent : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon {
  final String label;
  final String asset;
  const _NavIcon({required this.label, required this.asset});
}
