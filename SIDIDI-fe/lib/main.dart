import 'dart:async';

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

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    SididiApp(
      authRepositoryFuture: _buildAuthRepository(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_initializeNotifications());
  });
}

Future<void> _initializeNotifications() async {
  try {
    await NotificationService.instance.initialize();
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'SIDIDI notification bootstrap',
        context: ErrorDescription('while initializing local notifications'),
      ),
    );
  }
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
    return SididiApp(
      authRepositoryFuture: Future<AuthRepository>.value(authRepository),
    );
  }
}

class SididiApp extends StatelessWidget {
  const SididiApp({
    required this.authRepositoryFuture,
    super.key,
  });

  final Future<AuthRepository> authRepositoryFuture;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: SplashGate(authRepositoryFuture: authRepositoryFuture),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({
    required this.authRepositoryFuture,
    super.key,
  });

  final Future<AuthRepository> authRepositoryFuture;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _showSplash = true;
  AuthController? _authController;

  @override
  void initState() {
    super.initState();
    _prepareAuthentication();
  }

  Future<void> _prepareAuthentication() async {
    final repository = await widget.authRepositoryFuture;
    if (!mounted) return;

    setState(() {
      _authController = AuthController(repository);
    });
  }

  void _enterApp() {
    if (_authController == null) return;
    setState(() => _showSplash = false);
  }

  @override
  void dispose() {
    _authController?.dispose();
    super.dispose();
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
          ? SplashPage(
              key: const ValueKey('splash'),
              onEnter: _enterApp,
              isPreparing: _authController == null,
            )
          : ChangeNotifierProvider<AuthController>.value(
              key: const ValueKey('app-gate'),
              value: _authController!,
              child: const AppGate(),
            ),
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
      AuthStatus.checkingSession => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      AuthStatus.unauthenticated => const AuthPage(),
      AuthStatus.authenticatedNeedsBaseline => const BaselinePage(),
      AuthStatus.authenticated => const HomePage(),
    };
  }
}
