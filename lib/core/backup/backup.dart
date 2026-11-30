import 'dart:convert';

import '../state/app_store.dart';

/// Backup format: a small JSON document with the birthday list only.
/// Settings are not part of it, so restoring never changes language or theme.
String exportBackup(AppState state) => const JsonEncoder.withIndent('  ')
    .convert({
      'app': 'age_calculator_hijri',
      'schema': 1,
      'people': state.people.map((p) => p.toJson()).toList(),
    });

/// Parses backup text. Throws [FormatException] when it is not a backup.
List<Person> parseBackup(String raw) {
  final Object? j;
  try {
    j = jsonDecode(raw.trim());
  } catch (_) {
    throw const FormatException('not json');
  }
  if (j is! Map || j['app'] != 'age_calculator_hijri' || j['people'] is! List) {
    throw const FormatException('not a backup');
  }
  final out = <Person>[];
  for (final e in j['people'] as List) {
    try {
      final p = Person.fromJson(Map<String, dynamic>.from(e as Map));
      if (p.name.trim().isEmpty || p.id.isEmpty) continue;
      out.add(p);
    } catch (_) {
      continue; // skip a broken entry, keep the rest
    }
  }
  return out;
}
