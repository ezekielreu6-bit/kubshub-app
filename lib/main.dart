import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'widgets/kubs_hub_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();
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
          MaterialPageRoute(builder: (_) => const AuthWrapper()),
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

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: KubsHubLoader(size: 120, showWordmark: false)),
      );
    }
    return auth.isAuthenticated ? const MainScreen() : const AuthScreen();
  }
}

class AuthProvider extends ChangeNotifier {
  bool isAuthenticated = false;
  bool isLoading = true;
  Map<String, dynamic>? currentUser;

  AuthProvider() {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    isAuthenticated = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await ApiService.setToken(null);
    isAuthenticated = false;
    currentUser = null;
    notifyListeners();
  }
}
