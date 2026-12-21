import 'dart:convert';

import 'package:fsrs/fsrs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../backup/domain/backup.dart';
import '../../insights/domain/insights.dart';
import '../../reminders/domain/reminders.dart';
import '../../reports/domain/content_report.dart';
import '../../review/domain/memory.dart';
import '../../session/domain/paused_session.dart';
import '../domain/engagement.dart';
import '../domain/progress.dart';

/// Stores progress and review cards on the device only.
///
/// Corrupted data never crashes the app: it is ignored and starts afresh.
class LocalStore implements CardStore, BackupStore {
  LocalStore(this._prefs);

  static const _progressKey = 'progress.v1';
  static const _cardsKey = 'cards.v1';
  static const _mistakesKey = 'mistakes.v1';
  static const _examsKey = 'exams.v1';
  static const _remindersKey = 'reminders.v1';
  static const _prefsKey = 'prefs.v1';
  static const _reportsKey = 'reports.v1';
  static const _sessionKey = 'session.v1';

  /// Everything saved, with how each entry is read: a backup is accepted
  /// only if all its entries can be.
  static final Map<String, Object? Function(Map<String, dynamic>)> _readers = {
    _progressKey: Progress.fromJson,
    _cardsKey: _cards,
    _mistakesKey: MistakeBook.fromJson,
    _examsKey: ExamCalendar.fromJson,
    _remindersKey: ReminderSettings.fromJson,
    _prefsKey: AppPrefs.fromJson,
    _reportsKey: ReportBook.fromJson,
    _sessionKey: PausedSession.fromJson,
  };

  final SharedPreferencesAsync _prefs;

  Future<Progress> loadProgress() =>
      _read(_progressKey, Progress.fromJson, Progress.initial);

  Future<void> saveProgress(Progress p) =>
      _prefs.setString(_progressKey, jsonEncode(p.toJson()));

  @override
  Future<Map<String, Card>> loadAll() => _read(_cardsKey, _cards, {});

  static Map<String, Card> _cards(Map<String, dynamic> json) => {
    for (final e in json.entries)
      e.key: Card.fromMap(e.value as Map<String, dynamic>),
  };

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

  Future<ReportBook> loadReports() =>
      _read(_reportsKey, ReportBook.fromJson, const ReportBook());

  Future<void> saveReports(ReportBook book) =>
      _prefs.setString(_reportsKey, jsonEncode(book.toJson()));

  /// The session left unfinished, if any.
  Future<PausedSession?> loadSession() =>
      _read<PausedSession?>(_sessionKey, PausedSession.fromJson, null);

  Future<void> saveSession(PausedSession? session) => session == null
      ? _prefs.remove(_sessionKey)
      : _prefs.setString(_sessionKey, jsonEncode(session.toJson()));

  @override
  Future<Map<String, String>> exportAll() async => {
    for (final key in _readers.keys) key: ?await _prefs.getString(key),
  };

  @override
  Future<void> importAll(Map<String, String> data) async {
    for (final MapEntry(:key, :value) in data.entries) {
      final reader = _readers[key];
      // Written by a newer version of the app: ignored below.
      if (reader == null) continue;
      try {
        reader(jsonDecode(value) as Map<String, dynamic>);
      } on Object {
        throw const BackupException('Cette sauvegarde est abîmée.');
      }
    }
    if (!data.containsKey(_progressKey)) {
      throw const BackupException('Cette sauvegarde est vide.');
    }
    for (final key in _readers.keys) {
      final value = data[key];
      value == null
          ? await _prefs.remove(key)
          : await _prefs.setString(key, value);
    }
  }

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
