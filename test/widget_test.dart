import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/core/network/dio_client.dart';
import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/features/auth/data/data_sources/token_storage_service.dart';
import 'package:dummy_json_showcase/features/auth/data/models/auth_tokens_response.dart';
import 'package:dummy_json_showcase/features/auth/domain/auth_repository.dart';
import 'package:dummy_json_showcase/features/home/presentation/home_screen.dart';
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

  testWidgets('Logout clears routes and stays signed out after restart', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final storage = getIt<TokenStorageService>();
    await storage.saveTokens(AuthTokensResponse.fromJson(_testTokens));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Authenticated details')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isTrue);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(
      find.text('Authenticated details', skipOffstage: false),
      findsNothing,
    );
    expect(navigator.mounted, isFalse);
    expect(
      tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
      isFalse,
    );
    expect(await storage.readTokens(), isNull);
    expect(await getIt<AuthRepository>().sessionForRequest(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await getIt.reset();
    configureDependencies();
    final authDio = getIt<Dio>(instanceName: authDioInstanceName);
    authDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.path, '/auth/login');
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: _testTokens,
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Username'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'test-user');
    await tester.enterText(fields.at(1), 'test-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Log out'), findsOneWidget);
    expect(
      (await getIt<TokenStorageService>().readTokens())?.toJson(),
      _testTokens,
    );
  });
}

const _testTokens = {
  'accessToken': 'test-access',
  'refreshToken': 'test-refresh',
};

class _PendingAuthRepository extends Fake implements AuthRepository {
  final session = Completer<bool>();

  @override
  Stream<AuthSessionEvent> get sessionEvents => const Stream.empty();

  @override
  Future<bool> restoreSession() => session.future;
}
