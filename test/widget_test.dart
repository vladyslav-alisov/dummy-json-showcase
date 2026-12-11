import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dummy_json_showcase/dependencies.dart';
import 'package:dummy_json_showcase/main.dart';

void main() {
  setUp(configureDependencies);
  tearDown(() => getIt.reset());

  testWidgets('Shows the login form on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });
}
