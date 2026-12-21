import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/progress/domain/week.dart';

void main() {
  const rules = ProgressRules();
  final monday = DateTime(2026, 12, 7, 20);
  DateTime day(int i) => DateTime(2026, 12, 7 + i, 20);

  /// The first week from [from] whose challenge has this title.
  DateTime weekOf(String title) {
    for (var i = 0; i < 4; i++) {
      final d = day(7 * i);
      if (WeeklyChallenge.of(d, dailyGoal: 50).title.contains(title)) return d;
    }
    fail('Défi introuvable : $title');
  }

  test('the challenge lasts the whole week, then changes', () {
    String title(DateTime d) => WeeklyChallenge.of(d, dailyGoal: 50).title;
    for (var i = 1; i < 7; i++) {
      expect(title(day(i)), title(monday));
    }
    expect({for (var i = 0; i < 4; i++) title(day(7 * i))}, hasLength(4));
  });

  test('a week starts on Monday, even when the clocks change', () {
    expect(Week.of(DateTime(2026, 3, 29, 23)).monday, DateTime(2026, 3, 23));
    expect(Week.of(DateTime(2026, 3, 30, 1)).monday, DateTime(2026, 3, 30));
    expect(
      Week.of(DateTime(2026, 3, 30)).number,
      Week.of(DateTime(2026, 3, 29)).number + 1,
    );
  });

  test('the reward is given once, and the counters restart on Monday', () {
    final start = weekOf('8 sessions');
    var p = const Progress();
    for (var i = 0; i < 7; i++) {
      p = rules.completeSession(p, start, 10);
    }
    expect((p.xp, p.challengesWon), (70, 0));
    p = rules.completeSession(p, start, 10);
    expect((p.xp, p.challengesWon), (80 + WeeklyChallenge.reward, 1));
    p = rules.completeSession(p, start, 10);
    expect((p.xp, p.challengesWon), (90 + WeeklyChallenge.reward, 1));
    // The bonus is not work done today: the daily goal ignores it.
    expect(rules.xpToday(p, start), 90);

    final next = start.add(const Duration(days: 7));
    expect(Week.of(next).tally(p).sessions, 0);
    expect(rules.completeSession(p, next, 10).week.sessions, 1);
  });

  test('active days are counted once', () {
    final start = weekOf('5 jours');
    final challenge = WeeklyChallenge.of(start, dailyGoal: 50);
    var p = const Progress();
    for (final i in [0, 0, 1, 3]) {
      p = rules.completeSession(p, start.add(Duration(days: i)), 10);
    }
    expect(challenge.value(p, start), 3);
  });

  test('the race compares both weeks at the same point', () {
    var p = const Progress();
    expect(GhostRace.of(p, monday), isNull);
    p = rules.completeSession(p, day(0), 30);
    p = rules.completeSession(p, day(4), 100);
    p = rules.completeSession(p, day(7), 20);
    final onMonday = GhostRace.of(p, day(7))!;
    expect((onMonday.mine, onMonday.ghost, onMonday.ahead), (20, 30, false));
    expect(GhostRace.of(p, day(11))!.ghost, 130);
  });

  test('progress saved before this version still loads', () {
    final old = Progress.fromJson({
      'xp': 5,
      'streak': 1,
      'bestStreak': 1,
      'freezes': 0,
    });
    expect(old.dayXp, isEmpty);
    expect(old.challengesWon, 0);
    final p = rules.completeSession(old, monday, 10);
    final back = Progress.fromJson(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>,
    );
    expect(back.dayXp, {DateTime(2026, 12, 7): 10});
    expect(back.week.sessions, 1);
  });
}
