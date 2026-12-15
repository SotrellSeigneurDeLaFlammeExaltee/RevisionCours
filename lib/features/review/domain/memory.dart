import 'dart:math';

import 'package:fsrs/fsrs.dart';

import '../../content/domain/exercise.dart';

/// Persists one FSRS card per exercise id.
abstract class CardStore {
  Future<Map<String, Card>> loadAll();
  Future<void> saveAll(Map<String, Card> cards);
}

/// Spaced repetition: decides when each exercise comes back.
class Memory {
  Memory([Scheduler? scheduler]) : _scheduler = scheduler ?? Scheduler();

  final Scheduler _scheduler;

  Card review(Card? card, {required bool correct, required DateTime now}) =>
      _scheduler
          .reviewCard(
            card ?? Card(cardId: 0, due: now),
            correct ? Rating.good : Rating.again,
            reviewDateTime: now,
          )
          .card;
}

/// Picks the exercises of a session.
///
/// Order of priority: exercises due for review (oldest first), then never
/// seen ones, then the ones coming back soonest, so a session is never empty.
/// The result is shuffled to mix notions together (interleaving).
class SessionPlanner {
  SessionPlanner([Random? random]) : _random = random ?? Random();

  static const defaultSize = 10;

  final Random _random;

  List<Exercise> plan({
    required List<Exercise> pool,
    required Map<String, Card> cards,
    required DateTime now,
    String? subjectId,
    String? notion,
    int size = defaultSize,
  }) {
    final candidates = [
      for (final e in pool)
        if ((subjectId == null || e.subjectId == subjectId) &&
            (notion == null || e.notion == notion))
          e,
    ];
    final fresh = [
      for (final e in candidates)
        if (!cards.containsKey(e.id)) e,
    ];
    final seen = [
      for (final e in candidates)
        if (cards.containsKey(e.id)) e,
    ]..sort((a, b) => cards[a.id]!.due.compareTo(cards[b.id]!.due));
    final due = seen.where((e) => !cards[e.id]!.due.isAfter(now));
    final later = seen.where((e) => cards[e.id]!.due.isAfter(now));
    return [...due, ...fresh, ...later].take(size).toList()..shuffle(_random);
  }
}

/// Saves the outcome of a session into spaced repetition.
class ReviewRecorder {
  ReviewRecorder(this._store, [Memory? memory]) : _memory = memory ?? Memory();

  final CardStore _store;
  final Memory _memory;

  Future<void> record(Map<String, bool> results, DateTime now) async {
    final utc = now.toUtc();
    final cards = await _store.loadAll();
    for (final r in results.entries) {
      cards[r.key] = _memory.review(cards[r.key], correct: r.value, now: utc);
    }
    await _store.saveAll(cards);
  }
}
