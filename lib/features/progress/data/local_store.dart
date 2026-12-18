import 'dart:convert';

import 'package:fsrs/fsrs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../insights/domain/insights.dart';
import '../../reminders/domain/reminders.dart';
import '../../review/domain/memory.dart';
import '../domain/engagement.dart';
import '../domain/progress.dart';

/// Stores progress and review cards on the device only.
///
/// Corrupted data never crashes the app: it is ignored and starts afresh.
class LocalStore implements CardStore {
  LocalStore(this._prefs);

  static const _progressKey = 'progress.v1';
  static const _cardsKey = 'cards.v1';
  static const _mistakesKey = 'mistakes.v1';
  static const _examsKey = 'exams.v1';
  static const _remindersKey = 'reminders.v1';
  static const _prefsKey = 'prefs.v1';

  final SharedPreferencesAsync _prefs;

  Future<Progress> loadProgress() async {
    final raw = await _prefs.getString(_progressKey);
    try {
      return raw == null
          ? Progress.initial
          : Progress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return Progress.initial;
    }
  }

  Future<void> saveProgress(Progress p) =>
      _prefs.setString(_progressKey, jsonEncode(p.toJson()));

  @override
  Future<Map<String, Card>> loadAll() async {
    final raw = await _prefs.getString(_cardsKey);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in map.entries)
          e.key: Card.fromMap(e.value as Map<String, dynamic>),
      };
    } on Object {
      return {};
    }
  }

  @override
  Future<void> saveAll(Map<String, Card> cards) => _prefs.setString(
    _cardsKey,
    jsonEncode({for (final e in cards.entries) e.key: e.value.toMap()}),
  );

  Future<MistakeBook> loadMistakes() async =>
      _read(_mistakesKey, MistakeBook.fromJson, const MistakeBook());

  Future<void> saveMistakes(MistakeBook book) =>
      _prefs.setString(_mistakesKey, jsonEncode(book.toJson()));

  Future<ExamCalendar> loadExams() =>
      _read(_examsKey, ExamCalendar.fromJson, const ExamCalendar());

  Future<void> saveExams(ExamCalendar exams) =>
      _prefs.setString(_examsKey, jsonEncode(exams.toJson()));

  Future<ReminderSettings> loadReminders() =>
      _read(_remindersKey, ReminderSettings.fromJson, const ReminderSettings());

  Future<void> saveReminders(ReminderSettings settings) =>
      _prefs.setString(_remindersKey, jsonEncode(settings.toJson()));

  Future<AppPrefs> loadPrefs() =>
      _read(_prefsKey, AppPrefs.fromJson, const AppPrefs());

  Future<void> savePrefs(AppPrefs prefs) =>
      _prefs.setString(_prefsKey, jsonEncode(prefs.toJson()));

  Future<T> _read<T>(
    String key,
    T Function(Map<String, dynamic>) parse,
    T fallback,
  ) async {
    final raw = await _prefs.getString(key);
    if (raw == null) return fallback;
    try {
      return parse(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return fallback;
    }
  }
}
