import 'dart:convert';

import 'package:flutter/services.dart';

class Famous {
  const Famous(this.year, this.names);
  final int year;

  /// Order: en, ar, tr, ur, id, fr. Empty string means "use English".
  final List<String> names;

  String name(String lang) {
    const order = ['en', 'ar', 'tr', 'ur', 'id', 'fr'];
    final i = order.indexOf(lang);
    if (i > 0 && names[i].isNotEmpty) return names[i];
    return names[0];
  }
}

/// Public figures born on a given day, from Wikidata/Wikipedia (names and
/// birth years only), bundled so it works offline.
Map<String, List<Famous>>? _cache;

Map<String, List<Famous>> parseFamous(String raw) {
  final j = jsonDecode(raw) as Map<String, dynamic>;
  return {
    for (final e in j.entries)
      e.key: [
        for (final r in e.value as List)
          Famous(r[0] as int, [for (final x in (r as List).skip(1)) '$x']),
      ],
  };
}

Future<List<Famous>> famousOn(int month, int day) async {
  _cache ??= parseFamous(
    await rootBundle.loadString('assets/famous_birthdays.json'),
  );
  final key =
      '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  return _cache![key] ?? const [];
}
