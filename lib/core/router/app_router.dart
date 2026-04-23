import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/onboarding/login_screen.dart';
import '../../features/onboarding/register_screen.dart';
import '../../features/onboarding/forgot_password_screen.dart';
import '../../features/onboarding/role_selector_screen.dart';
import '../../features/onboarding/profile_setup_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/home/home_screen.dart';
import '../../features/spots/camping_spots_screen.dart';
import '../../features/create/create_screen.dart';
import '../../features/messages/messages_screen.dart';
import '../../features/profile/profile_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Onboarding
      GoRoute(path: '/welcome', name: 'welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', name: 'login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', name: 'signup', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', name: 'forgotPassword', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/role-selector', name: 'roleSelector', builder: (_, __) => const RoleSelectorScreen()),
      GoRoute(path: '/profile-setup', name: 'profileSetup', builder: (_, __) => const ProfileSetupScreen()),
      // Main app shell with bottom nav
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', name: 'home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/spots', name: 'spots', builder: (_, __) => const CampingSpotsScreen()),
          GoRoute(path: '/create', name: 'create', builder: (_, __) => const CreateScreen()),
          GoRoute(path: '/messages', name: 'messages', builder: (_, __) => const MessagesScreen()),
          GoRoute(path: '/profile', name: 'profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri.path}')),
    ),
  );
}
