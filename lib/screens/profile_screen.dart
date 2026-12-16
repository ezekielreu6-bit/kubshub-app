import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/kubs_hub_loader.dart';
import 'settings_screen.dart';
import 'edit_profile_screen.dart';
import 'following_screen.dart';
import 'premium_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final me = await ApiService.getMe();
      setState(() {
        _user = me is Map ? Map<String, dynamic>.from(me) : null;
        _loading = false;
      });
      if (mounted && _user != null) {
        context.read<AuthProvider>().currentUser = _user;
        context.read<AuthProvider>().notifyListeners();
      }
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = _user;
    final name = u?['displayName'] ?? u?['username'] ?? 'Your Name';
    final username = u?['username'] ?? 'username';
    final avatar = u?['avatarUrl'] ?? u?['photoURL'];
    final isVerified = u?['isVerified'] == true;
    final isPro = u?['isPremium'] == true || u?['isPro'] == true;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(username),
            if (isVerified) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, color: AppTheme.accent, size: 18)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: KubsHubLoader(size: 64, showWordmark: false))
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppTheme.surfaceLight,
                    backgroundImage: avatar != null && avatar.toString().isNotEmpty ? CachedNetworkImageProvider(avatar) : null,
                    child: avatar == null ? const Icon(Icons.person, size: 48, color: AppTheme.textSecondary) : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      if (isPro) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.workspace_premium, color: Colors.amber, size: 20)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('@$username', style: const TextStyle(color: AppTheme.textSecondary)),
                  if (u?['bio'] != null && u!['bio'].toString().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                      child: Text(u['bio'], textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary)),
                    ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FollowingScreen(title: 'Followers'))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Stat('${u?['postsCount'] ?? 0}', 'Posts'),
                        _Stat('${u?['followersCount'] ?? 0}', 'Followers'),
                        _Stat('${u?['followingCount'] ?? 0}', 'Following'),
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
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    onPressed: () => context.read<AuthProvider>().logout(),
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
