import 'progress.dart';

/// A goal for the week, from Monday to Sunday. It changes every week.
class WeeklyChallenge {
  const WeeklyChallenge._({
    required this.emoji,
    required this.title,
    required this.target,
    required this._value,
  });

  /// XP added once, when the challenge is won.
  static const reward = 100;

  final String emoji;
  final String title;
  final int target;
  final int Function(Progress, DateTime now) _value;

  /// The challenge of the week of [now]; XP targets follow [dailyGoal], so
  /// that they stay within reach of the pace the user chose.
  factory WeeklyChallenge.of(DateTime now, {required int dailyGoal}) {
    final all = [
      const WeeklyChallenge._(
        emoji: '📅',
        title: 'Réviser 5 jours différents',
        target: 5,
        value: _days,
      ),
      WeeklyChallenge._(
        emoji: '⚡',
        title: 'Gagner ${dailyGoal * 6} XP',
        target: dailyGoal * 6,
        value: _xp,
      ),
      const WeeklyChallenge._(
        emoji: '🎯',
        title: 'Réussir 2 sessions sans erreur',
        target: 2,
        value: _perfect,
      ),
      const WeeklyChallenge._(
        emoji: '🏃',
        title: 'Finir 8 sessions',
        target: 8,
        value: _sessions,
      ),
    ];
    return all[Week.of(now).number % all.length];
  }

  /// How far [p] is in the week of [now], at most [target].
  int value(Progress p, DateTime now) => _value(p, now).clamp(0, target);

  bool won(Progress p, DateTime now) => _value(p, now) >= target;

  static int _days(Progress p, DateTime now) => Week.of(now).activeDays(p);
  static int _xp(Progress p, DateTime now) => Week.of(now).xp(p);
  static int _sessions(Progress p, DateTime now) =>
      Week.of(now).tally(p).sessions;
  static int _perfect(Progress p, DateTime now) =>
      Week.of(now).tally(p).perfect;
}

/// A week from Monday to Sunday, and what [Progress] holds about it.
class Week {
  const Week._(this.monday);

  factory Week.of(DateTime now) =>
      Week._(DateTime(now.year, now.month, now.day - (now.weekday - 1)));

  final DateTime monday;

  Week get previous =>
      Week._(DateTime(monday.year, monday.month, monday.day - 7));

  /// Weeks since a fixed Monday: the same for everyone, never reset.
  int get number =>
      (DateTime.utc(
                monday.year,
                monday.month,
                monday.day,
              ).difference(DateTime.utc(2024)).inDays /
              7)
          .round();

  DateTime day(int i) => DateTime(monday.year, monday.month, monday.day + i);

  /// XP of the first [days] days of the week.
  int xp(Progress p, {int days = 7}) =>
      [for (var i = 0; i < days; i++) p.dayXp[day(i)] ?? 0]
          .fold(0, (a, b) => a + b);

  int activeDays(Progress p) => [
    for (var i = 0; i < 7; i++)
      if (const ProgressRules().wasActive(p, day(i))) i,
  ].length;

  /// The counters of this week, empty if [p] has those of another one.
  WeekTally tally(Progress p) =>
      p.week.monday == monday ? p.week : WeekTally(monday: monday);
}

/// This week against the last one, at the same point of the week: the only
/// opponent is the user, there is no invented rival.
class GhostRace {
  const GhostRace({required this.mine, required this.ghost});

  final int mine;
  final int ghost;

  bool get ahead => mine >= ghost;

  /// Null while there is no last week to race against.
  static GhostRace? of(Progress p, DateTime now) {
    final week = Week.of(now);
    if (week.previous.xp(p) == 0) return null;
    return GhostRace(
      mine: week.xp(p),
      ghost: week.previous.xp(p, days: now.weekday),
    );
  }
}
