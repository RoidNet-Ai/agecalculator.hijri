import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A saved birthday. [birth] is always the Gregorian date; [hijriInput]
/// remembers which calendar the user typed it in.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.birth,
    this.hijriInput = false,
  });

  final String id;
  final String name;
  final DateTime birth;
  final bool hijriInput;

  Person copyWith({String? name, DateTime? birth, bool? hijriInput}) => Person(
        id: id,
        name: name ?? this.name,
        birth: birth ?? this.birth,
        hijriInput: hijriInput ?? this.hijriInput,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birth': _isoDate(birth),
        'hijriInput': hijriInput,
      };

  factory Person.fromJson(Map<String, dynamic> j) => Person(
        id: j['id'] as String,
        name: j['name'] as String,
        birth: DateTime.parse('${j['birth']}T00:00:00Z'),
        hijriInput: (j['hijriInput'] as bool?) ?? false,
      );
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Root application state, persisted as one JSON document.
class AppState {
  const AppState({
    this.people = const [],
    this.localeCode = 'system',
    this.themeCode = 'system',
    this.hijriAdjust = 0,
    this.lastBirth,
    this.lastHijriInput = false,
    this.reminders = false,
  });

  final List<Person> people;
  final String localeCode;
  final String themeCode;

  /// Whole days added to the Hijri date, -2..2.
  final int hijriAdjust;

  /// Last date of birth typed in the calculator, restored on next launch.
  final DateTime? lastBirth;
  final bool lastHijriInput;

  /// Birthday notifications on or off.
  final bool reminders;

  AppState copyWith({
    List<Person>? people,
    String? localeCode,
    String? themeCode,
    int? hijriAdjust,
    DateTime? lastBirth,
    bool? lastHijriInput,
    bool? reminders,
  }) =>
      AppState(
        people: people ?? this.people,
        localeCode: localeCode ?? this.localeCode,
        themeCode: themeCode ?? this.themeCode,
        hijriAdjust: hijriAdjust ?? this.hijriAdjust,
        lastBirth: lastBirth ?? this.lastBirth,
        lastHijriInput: lastHijriInput ?? this.lastHijriInput,
        reminders: reminders ?? this.reminders,
      );

  Map<String, dynamic> toJson() => {
        'schema': 1,
        'people': people.map((p) => p.toJson()).toList(),
        'locale': localeCode,
        'theme': themeCode,
        'hijriAdjust': hijriAdjust,
        'lastBirth': lastBirth == null ? null : _isoDate(lastBirth!),
        'lastHijriInput': lastHijriInput,
        'reminders': reminders,
      };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
        people: ((j['people'] as List?) ?? const [])
            .map((e) => Person.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        localeCode: (j['locale'] as String?) ?? 'system',
        themeCode: (j['theme'] as String?) ?? 'system',
        hijriAdjust: ((j['hijriAdjust'] as int?) ?? 0).clamp(-2, 2),
        lastBirth: j['lastBirth'] == null
            ? null
            : DateTime.parse('${j['lastBirth']}T00:00:00Z'),
        lastHijriInput: (j['lastHijriInput'] as bool?) ?? false,
        reminders: (j['reminders'] as bool?) ?? false,
      );
}

const _storageKey = 'app_state_v1';

/// Loads the persisted state before runApp.
Future<AppState> loadInitialState() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return const AppState();
    return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    debugPrint('State load failed, starting empty: $e');
    return const AppState();
  }
}

final initialStateProvider = Provider<AppState>(
  (ref) => throw UnimplementedError('initialStateProvider must be overridden'),
);

final appProvider =
    NotifierProvider<AppController, AppState>(AppController.new);

class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.read(initialStateProvider);

  Future<void> _persist(AppState s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(s.toJson()));
    } catch (e) {
      debugPrint('State save failed: $e');
    }
  }

  void _set(AppState s) {
    state = s;
    _persist(s);
  }

  void setLocale(String code) => _set(state.copyWith(localeCode: code));
  void setTheme(String code) => _set(state.copyWith(themeCode: code));
  void setHijriAdjust(int days) =>
      _set(state.copyWith(hijriAdjust: days.clamp(-2, 2)));

  void setReminders(bool on) => _set(state.copyWith(reminders: on));

  void rememberBirth(DateTime birth, bool hijriInput) => _set(
      state.copyWith(lastBirth: birth, lastHijriInput: hijriInput));

  void savePerson(Person person) {
    final exists = state.people.any((p) => p.id == person.id);
    _set(state.copyWith(
      people: exists
          ? [for (final p in state.people) p.id == person.id ? person : p]
          : [...state.people, person],
    ));
  }

  /// Adds or replaces people by id. Returns how many were added or changed.
  int mergePeople(List<Person> incoming) {
    final byId = {for (final p in state.people) p.id: p};
    var changed = 0;
    for (final p in incoming) {
      final old = byId[p.id];
      if (old == null ||
          old.name != p.name ||
          old.birth != p.birth ||
          old.hijriInput != p.hijriInput) {
        changed++;
      }
      byId[p.id] = p;
    }
    _set(state.copyWith(people: byId.values.toList()));
    return changed;
  }

  void deletePerson(String id) =>
      _set(state.copyWith(people: state.people.where((p) => p.id != id).toList()));

  String newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
