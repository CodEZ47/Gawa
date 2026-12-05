import 'package:budget/struct/startupSteps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a failing optional step is reported and does not throw', () async {
    final bool ok = await runOptionalStartupStep('broken', () async {
      throw StateError('notification icon missing');
    });
    expect(ok, isFalse);
  });

  test('later steps still run after a failure', () async {
    final List<String> ran = [];
    await runOptionalStartupStep('a', () => throw Exception('a failed'));
    await runOptionalStartupStep('b', () => ran.add('b'));
    expect(ran, ['b']);
  });

  test('a succeeding step returns true', () async {
    expect(await runOptionalStartupStep('ok', () async {}), isTrue);
  });
}
