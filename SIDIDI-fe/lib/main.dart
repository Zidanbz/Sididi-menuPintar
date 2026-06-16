import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/auth_page.dart';
import 'features/baseline/presentation/baseline_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/splash/presentation/splash_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();

  runApp(
    SididiRoot(
      authRepository: await _buildAuthRepository(),
    ),
  );
}

Future<AuthRepository> _buildAuthRepository() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseBackendAuthRepository();
  } catch (_) {
    return LocalDemoAuthRepository();
  }
}

class SididiRoot extends StatelessWidget {
  const SididiRoot({
    required this.authRepository,
    super.key,
  });

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(authRepository),
      child: const SididiApp(),
    );
  }
}

class SididiApp extends StatelessWidget {
  const SididiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashGate(),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1850), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .98, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: _showSplash
          ? const SplashPage(key: ValueKey('splash'))
          : const AppGate(key: ValueKey('app-gate')),
    );
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthController, AuthStatus>(
      (controller) => controller.status,
    );

    return switch (status) {
      AuthStatus.unauthenticated => const AuthPage(),
      AuthStatus.authenticatedNeedsBaseline => const BaselinePage(),
      AuthStatus.authenticated => const HomePage(),
    };
  }
}
