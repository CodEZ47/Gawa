// The app's split calculator reproduces the server's shared rounding vectors
// exactly (docs/supabase-design.md §4.7, D23). The fixture is the single source
// for this test and for supabase/tests/split_vectors_test.sql.
import 'dart:convert';
import 'dart:io';

import 'package:budget/services/split_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Map<String, dynamic> fixture = jsonDecode(
      File('../supabase/tests/fixtures/split_vectors.json').readAsStringSync());
  final Map<String, dynamic> members = fixture['members'];

  for (final Map<String, dynamic> c in (fixture['cases'] as List).cast()) {
    test(c['name'], () {
      final Map<String, int> weights = {
        for (final List p in (c['participants'] as List).cast<List>())
          members[p[0]] as String: scaleWeightString(p[1] as String),
      };
      final Map<String, int> result = allocate(c['amount'] as int, weights);
      final Map<String, int> expected = {
        for (final MapEntry e in (c['expected'] as Map).entries)
          members[e.key] as String: e.value as int,
      };
      expect(result, expected);
    });
  }
}
