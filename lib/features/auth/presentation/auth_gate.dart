import 'package:flutter/material.dart';

import 'auth_provider.dart';
import 'login_screen.dart';
import '../../shell/presentation/main_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.authProvider});

  final AuthProvider authProvider;

  @override
  Widget build(BuildContext context) {
    switch (authProvider.status) {
      case AuthStatus.initial:
      case AuthStatus.loading:
        return const _SplashScreen();
      case AuthStatus.unauthenticated:
        return LoginScreen(errorMessage: authProvider.errorMessage);
      case AuthStatus.authenticated:
        return const MainShell();
    }
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF2FF), Color(0xFFF7F8FA)],
          ),
        ),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
