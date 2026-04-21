import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/token_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Artificial delay for splash screen aesthetics
    await Future.delayed(const Duration(seconds: 2));

    final hasToken = await TokenManager.getAccessToken() != null;
    final isExpired = await TokenManager.isTokenExpired();

    if (mounted) {
      if (hasToken && !isExpired) {
        context.go('/home');
      } else {
        // We will navigate to welcome screen later
        // For now, if no auth, just go home as guest
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.terrain, size: 80, color: Colors.green),
            SizedBox(height: 24),
            Text(
              'Camping Buddy',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
