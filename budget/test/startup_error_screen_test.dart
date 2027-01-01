import 'package:budget/widgets/startupErrorScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the startup error and its details', (tester) async {
    await tester.pumpWidget(StartupErrorApp(
      error: StateError('database is locked'),
      stackTrace: StackTrace.fromString('#0 constructDb (main.dart:79)'),
    ));

    expect(find.text("Gawa couldn't start"), findsOneWidget);
    expect(find.textContaining('database is locked'), findsOneWidget);
    expect(find.textContaining('constructDb'), findsOneWidget);
    expect(find.text('Copy details'), findsOneWidget);
  });
}
