import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/features/auth/domain/auth_repository.dart';
import 'package:dummy_json_showcase/main.dart';

void main() {
  setUp(configureDependencies);
  tearDown(() => getIt.reset());

  testWidgets('Shows login after restoring a missing session', (tester) async {
    final repository = _PendingAuthRepository();
    getIt.pushNewScope(
      init: (scope) => scope.registerSingleton<AuthRepository>(repository),
    );

    await tester.pumpWidget(const MyApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Username'), findsNothing);

    repository.session.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });
}

class _PendingAuthRepository implements AuthRepository {
  final session = Completer<bool>();

  @override
  Future<bool> restoreSession() => session.future;

  @override
  Future<SignInResult> signIn({
    required String username,
    required String password,
  }) async => SignInResult.unavailable;
}
