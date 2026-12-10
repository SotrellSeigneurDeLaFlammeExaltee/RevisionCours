import 'dart:convert';

import 'package:fsrs/fsrs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../review/domain/memory.dart';
import '../domain/progress.dart';

/// Stores progress and review cards on the device only.
///
/// Corrupted data never crashes the app: it is ignored and starts afresh.
class LocalStore implements CardStore {
  LocalStore(this._prefs);

  static const _progressKey = 'progress.v1';
  static const _cardsKey = 'cards.v1';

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
}
