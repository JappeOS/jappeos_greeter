import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jappeos_greeter/src/widgets/login_form.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

void main() {
  testWidgets('failed login clears the password and allows a retry', (tester) async {
    final attempts = <String>[];
    final result = Completer<void>();
    await tester.pumpWidget(ShadcnApp(
      home: LoginForm(
        displayName: 'Test User',
        onActivity: () {},
        onLogin: (password) {
          attempts.add(password);
          return attempts.length == 1 ? result.future : Future<void>.value();
        },
      ),
    ));

    final field = find.byType(TextField);
    TextField input() => tester.widget<TextField>(field);
    await tester.enterText(field, 'first');
    input().onSubmitted!('first');
    input().onSubmitted!('duplicate');
    await tester.pump();
    expect(input().enabled, isFalse);
    expect(attempts, ['first']);

    result.completeError(Exception('Session creation failed'));
    await tester.pump();
    await tester.pump();
    final message = find.text('Login failed. Please try again.');
    expect(message, findsOneWidget);
    expect(input().enabled, isTrue);
    expect(input().controller!.text, isEmpty);

    await tester.enterText(field, 'second');
    input().onSubmitted!('second');
    await tester.pump();
    expect(attempts, ['first', 'second']);
    expect(message, findsNothing);
  });
}
