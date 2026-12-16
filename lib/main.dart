import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'widgets/kubs_hub_loader.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();
  ApiService.onAuthRequired = () async =>
      await navigatorKey.currentState?.push<bool>(MaterialPageRoute(builder: (_) => const AuthScreen())) ?? false;
  runApp(const KubsHubApp());
}

class KubsHubApp extends StatelessWidget {
  const KubsHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'KubsHub',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: KubsHubLoader(size: 180),
      ),
    );
  }
}

class AuthProvider extends ChangeNotifier {
  bool isAuthenticated = ApiService.isSignedIn;
  Map<String, dynamic>? currentUser;

  AuthProvider() {
    if (isAuthenticated) _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final d = await ApiService.getMe();
      currentUser = Map<String, dynamic>.from(d['user'] ?? d);
      currentUser!['id'] ??= currentUser!['uid'];
    } catch (_) {
      isAuthenticated = ApiService.isSignedIn;
    }
    notifyListeners();
  }

  Future<void> completeLogin() async {
    isAuthenticated = true;
    notifyListeners();
    await _loadUser();
  }

  Future<void> logout() async {
    await ApiService.clearSession();
    isAuthenticated = false;
    currentUser = null;
    notifyListeners();
  }
}
