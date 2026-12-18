import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/progress/domain/engagement.dart';
import 'package:revizz/features/progress/domain/progress.dart';

void main() {
  const rules = ProgressRules();
  final monday = DateTime(2026, 12, 7, 20);
  final wednesday = monday.add(const Duration(days: 2));

  group('streak repair', () {
    final broken = Progress(streak: 12, lastSessionDay: monday);

    test('a streak broken by one day can be saved with two sessions', () {
      expect(rules.status(broken, wednesday), StreakStatus.lost);
      expect(rules.repair(broken, wednesday), (streak: 12, sessionsLeft: 2));

      final first = rules.completeSession(broken, wednesday, 30);
      expect(first.streak, 1);
      expect(rules.repair(first, wednesday), (streak: 12, sessionsLeft: 1));

      final second = rules.completeSession(
        first,
        wednesday.add(const Duration(hours: 1)),
        30,
      );
      expect(second.streak, 13);
      expect(rules.repair(second, wednesday), isNull);
    });

    test('the offer ends at midnight', () {
      final first = rules.completeSession(broken, wednesday, 30);
      final thursday = wednesday.add(const Duration(days: 1));
      expect(rules.repair(first, thursday), isNull);
      expect(rules.completeSession(first, thursday, 0).streak, 2);
    });

    test('two missed days cannot be repaired, freezes count', () {
      final friday = monday.add(const Duration(days: 4));
      expect(rules.repair(broken, friday), isNull);
      final frozen = Progress(streak: 12, freezes: 1, lastSessionDay: monday);
      final thursday = monday.add(const Duration(days: 3));
      expect(rules.repair(frozen, thursday), (streak: 12, sessionsLeft: 2));
      var p = rules.completeSession(frozen, thursday, 0);
      p = rules.completeSession(p, thursday, 0);
      expect((p.streak, p.freezes), (13, 0));
    });
  });

  group('daily goal and history', () {
    test('XP of the day resets the next day', () {
      var p = rules.completeSession(const Progress(), monday, 30);
      p = rules.completeSession(p, monday, 25);
      expect(rules.xpToday(p, monday), 55);
      final tuesday = monday.add(const Duration(days: 1));
      expect(rules.xpToday(p, tuesday), 0);
      p = rules.completeSession(p, tuesday, 10);
      expect(rules.xpToday(p, tuesday), 10);
    });

    test('active days, sessions and perfect sessions are kept', () {
      var p = rules.completeSession(
        const Progress(),
        monday,
        10,
        perfect: true,
      );
      p = rules.completeSession(p, monday, 10);
      p = rules.completeSession(p, wednesday, 10);
      expect(p.activeDays, hasLength(2));
      expect(rules.wasActive(p, monday), isTrue);
      expect(rules.wasActive(p, monday.add(const Duration(days: 1))), isFalse);
      expect((p.sessions, p.perfectSessions), (3, 1));
      final later = rules.completeSession(
        p,
        monday.add(const Duration(days: 40)),
        0,
      );
      expect(later.activeDays, hasLength(1), reason: 'vieux jours oubliés');
    });

    test('progress saved by an older version still loads', () {
      final old = Progress.fromJson({
        'xp': 120,
        'streak': 3,
        'bestStreak': 4,
        'freezes': 1,
        'lastSessionDay': null,
      });
      expect((old.xp, old.sessions), (120, 0));
      expect(old.activeDays, isEmpty);
      final again = Progress.fromJson(
        rules.completeSession(old, monday, 5, perfect: true).toJson(),
      );
      expect((again.sessions, again.perfectSessions), (1, 1));
      expect(again.activeDays.single, DateTime(2026, 12, 7));
    });

    test('prefs fall back on safe values', () {
      expect(AppPrefs.fromJson({'dailyGoal': 7, 'sound': 'oui'}).dailyGoal, 50);
      expect(
        AppPrefs.fromJson({'dailyGoal': 100, 'sound': false}).sound,
        isFalse,
      );
    });
  });

  group('badges', () {
    test('newly unlocked badges are found between two states', () {
      const before = BadgeStats(bestStreak: 2, sessions: 1);
      const after = BadgeStats(bestStreak: 3, sessions: 2, perfectSessions: 1);
      final ids = Achievements.newlyUnlocked(before, after).map((b) => b.id);
      expect(ids, containsAll(['streak3', 'perfect1']));
      expect(ids, isNot(contains('first')));
    });

    test('ids are unique and progress is capped', () {
      final ids = Achievements.all.map((b) => b.id).toSet();
      expect(ids, hasLength(Achievements.all.length));
      final b = Achievements.all.firstWhere((b) => b.id == 'streak7');
      expect(b.progress(const BadgeStats(bestStreak: 30)), 1);
      expect(b.progress(const BadgeStats(bestStreak: 0)), 0);
    });

    test('the flame changes color at 7, 30 and 100 days', () {
      expect(FlameTier.of(0), FlameTier.ember);
      expect(FlameTier.of(7), FlameTier.fire);
      expect(FlameTier.of(45), FlameTier.blaze);
      expect(FlameTier.of(365), FlameTier.diamond);
    });
  });
}
