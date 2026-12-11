import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dependencies.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/auth/presentation/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) => getIt<AuthProvider>(),
      child: Selector<AuthProvider, bool>(
        selector: (_, auth) => auth.state == AuthState.authenticated,
        builder: (_, isAuthenticated, _) => MaterialApp(
          // Replace the Navigator when entering or leaving a signed-in session.
          key: ValueKey(isAuthenticated),
          title: 'DummyJSON Showcase',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
