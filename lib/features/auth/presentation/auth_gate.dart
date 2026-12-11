import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../home/presentation/home_screen.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<AuthProvider, AuthState>((auth) => auth.state);

    return switch (state) {
      AuthState.initializing => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Restoring session'),
        ),
      ),
      AuthState.authenticated => const HomeScreen(),
      AuthState.unauthenticated => const LoginScreen(),
    };
  }
}
