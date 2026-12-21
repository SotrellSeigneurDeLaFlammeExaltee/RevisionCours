import 'dart:math';

import 'week.dart';

/// Long-term progress of the user: XP, daily streak and history.
class Progress {
  const Progress({
    this.xp = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.freezes = 0,
    this.lastSessionDay,
    this.xpOfDay = 0,
    this.sessions = 0,
    this.perfectSessions = 0,
    this.activeDays = const [],
    this.repairStreak = 0,
    this.repairDay,
    this.dayXp = const {},
    this.week = const WeekTally(),
    this.challengesWon = 0,
  });

  /// Starting state: the first level bar is already 20 % full, because
  /// progress already started is more motivating (endowed progress effect).
  static const initial = Progress(xp: 20);

  /// Days of history kept for the week strip.
  static const historyDays = 28;

  final int xp;
  final int streak;
  final int bestStreak;

  /// Streak freezes: each one covers one missed day automatically.
  final int freezes;

  /// Calendar day (local, time at midnight) of the last finished session.
  final DateTime? lastSessionDay;

  /// XP earned on [lastSessionDay], for the daily goal.
  final int xpOfDay;

  final int sessions;

  /// Sessions with every first answer right.
  final int perfectSessions;

  /// Days with at least one session, oldest first, at most [historyDays].
  final List<DateTime> activeDays;

  /// A streak broken by one missed day, saved by a second session on
  /// [repairDay] (no "what is lost is lost" effect).
  final int repairStreak;
  final DateTime? repairDay;

  /// XP of each day of [activeDays], by calendar day.
  final Map<DateTime, int> dayXp;

  final WeekTally week;
  final int challengesWon;

  /// Level n needs 100·n XP more than level n-1.
  int get level => (sqrt(1 + 8 * xp / 100) - 1) ~/ 2 + 1;

  int xpForLevel(int n) => 100 * n * (n - 1) ~/ 2;

  /// 0..1 progress inside the current level.
  double get levelProgress {
    final start = xpForLevel(level);
    return (xp - start) / (xpForLevel(level + 1) - start);
  }

  Map<String, dynamic> toJson() => {
    'xp': xp,
    'streak': streak,
    'bestStreak': bestStreak,
    'freezes': freezes,
    'lastSessionDay': lastSessionDay?.toIso8601String(),
    'xpOfDay': xpOfDay,
    'sessions': sessions,
    'perfectSessions': perfectSessions,
    'activeDays': [for (final d in activeDays) d.toIso8601String()],
    'repairStreak': repairStreak,
    'repairDay': repairDay?.toIso8601String(),
    'dayXp': {for (final e in dayXp.entries) e.key.toIso8601String(): e.value},
    'week': week.toJson(),
    'challengesWon': challengesWon,
  };

  /// Reads data saved by any version: fields added later are optional.
  factory Progress.fromJson(Map<String, dynamic> json) => Progress(
    xp: _positive(json['xp']),
    streak: json['streak'] as int,
    bestStreak: json['bestStreak'] as int,
    freezes: json['freezes'] as int,
    lastSessionDay: _date(json['lastSessionDay']),
    xpOfDay: json['xpOfDay'] as int? ?? 0,
    sessions: json['sessions'] as int? ?? 0,
    perfectSessions: json['perfectSessions'] as int? ?? 0,
    activeDays: [
      for (final d in json['activeDays'] as List<dynamic>? ?? const [])
        DateTime.parse(d as String),
    ],
    repairStreak: json['repairStreak'] as int? ?? 0,
    repairDay: _date(json['repairDay']),
    dayXp: {
      for (final e
          in (json['dayXp'] as Map<String, dynamic>? ?? const {}).entries)
        DateTime.parse(e.key): _positive(e.value),
    },
    week: WeekTally.fromJson(json['week'] as Map<String, dynamic>? ?? const {}),
    challengesWon: _positive(json['challengesWon'] ?? 0),
  );

  static int _positive(Object? raw) => switch (raw) {
    final int n when n >= 0 => n,
    _ => throw const FormatException('Nombre positif attendu'),
  };

  static DateTime? _date(Object? raw) =>
      raw == null ? null : DateTime.parse(raw as String);
}

/// Counters of one week, for its challenge.
class WeekTally {
  const WeekTally({
    this.monday,
    this.sessions = 0,
    this.perfect = 0,
    this.challengeWon = false,
  });

  final DateTime? monday;
  final int sessions;
  final int perfect;

  /// Whether the reward of the week was given already.
  final bool challengeWon;

  Map<String, dynamic> toJson() => {
    'monday': monday?.toIso8601String(),
    'sessions': sessions,
    'perfect': perfect,
    'challengeWon': challengeWon,
  };

  factory WeekTally.fromJson(Map<String, dynamic> json) => WeekTally(
    monday: Progress._date(json['monday']),
    sessions: json['sessions'] as int? ?? 0,
    perfect: json['perfect'] as int? ?? 0,
    challengeWon: json['challengeWon'] as bool? ?? false,
  );
}

/// A broken streak that can still be saved today.
typedef StreakRepair = ({int streak, int sessionsLeft});

enum StreakStatus {
  /// Today's session is done.
  safe,

  /// No session yet today: the streak breaks tonight.
  atRisk,

  /// Too many days missed: the streak is already lost.
  lost,
}

/// Streak and XP rules. Pure functions, easy to test.
class ProgressRules {
  const ProgressRules();

  static const maxFreezes = 2;

  /// A freeze is earned every [freezeEvery] streak days.
  static const freezeEvery = 7;

  StreakStatus status(Progress p, DateTime now) {
    final last = p.lastSessionDay;
    if (last == null) return StreakStatus.atRisk;
    final gap = _days(last, now);
    if (gap == 0) return StreakStatus.safe;
    return gap - 1 <= p.freezes ? StreakStatus.atRisk : StreakStatus.lost;
  }

  /// The streak to display: 0 once it is lost.
  int visibleStreak(Progress p, DateTime now) =>
      status(p, now) == StreakStatus.lost ? 0 : p.streak;

  /// XP earned today, for the daily goal.
  int xpToday(Progress p, DateTime now) {
    final last = p.lastSessionDay;
    return last != null && _days(last, now) == 0 ? p.xpOfDay : 0;
  }

  /// The broken streak that can be saved today, if any: it was broken by
  /// one missed day only, and two sessions today bring it back.
  StreakRepair? repair(Progress p, DateTime now) {
    final day = p.repairDay;
    if (p.repairStreak > 0 && day != null && _days(day, now) == 0) {
      return (streak: p.repairStreak, sessionsLeft: 1);
    }
    final last = p.lastSessionDay;
    if (last == null || p.streak == 0) return null;
    final missed = _days(last, now) - 1;
    return missed == p.freezes + 1 ? (streak: p.streak, sessionsLeft: 2) : null;
  }

  Progress completeSession(
    Progress p,
    DateTime now,
    int xpEarned, {
    bool perfect = false,
    int dailyGoal = 50,
  }) {
    final today = _day(now);
    final last = p.lastSessionDay;
    final pending = repair(p, now);
    var streak = p.streak;
    var freezes = p.freezes;
    var repairStreak = 0;
    DateTime? repairDay;
    if (last == null) {
      streak = 1;
    } else {
      final missed = _days(last, now) - 1;
      if (missed >= 0 && missed <= freezes) {
        freezes -= missed;
        streak += 1;
      } else if (missed > freezes) {
        if (pending != null) {
          // First of the two sessions: the old streak waits for the second.
          repairStreak = pending.streak;
          repairDay = today;
        }
        streak = 1;
      } else if (pending != null && pending.sessionsLeft == 1) {
        // Second session of the day: the broken streak comes back, today
        // included; the freezes went into covering the gap.
        streak = pending.streak + 1;
        freezes = 0;
      }
    }
    if (streak > p.streak && streak % freezeEvery == 0) {
      freezes = min(freezes + 1, maxFreezes);
    }
    final activeDays = _history(p.activeDays, today);
    final tally = Week.of(now).tally(p);
    Progress next({int bonus = 0}) => Progress(
      xp: p.xp + xpEarned + bonus,
      streak: streak,
      bestStreak: max(p.bestStreak, streak),
      freezes: freezes,
      lastSessionDay: today,
      xpOfDay: xpToday(p, now) + xpEarned,
      sessions: p.sessions + 1,
      perfectSessions: p.perfectSessions + (perfect ? 1 : 0),
      activeDays: activeDays,
      repairStreak: repairStreak,
      repairDay: repairDay,
      dayXp: {
        for (final d in activeDays) d: ?p.dayXp[d],
        today: xpToday(p, now) + xpEarned,
      },
      week: WeekTally(
        monday: tally.monday,
        sessions: tally.sessions + 1,
        perfect: tally.perfect + (perfect ? 1 : 0),
        challengeWon: tally.challengeWon || bonus > 0,
      ),
      challengesWon: p.challengesWon + (bonus > 0 ? 1 : 0),
    );
    final done = next();
    final challenge = WeeklyChallenge.of(now, dailyGoal: dailyGoal);
    return !tally.challengeWon && challenge.won(done, now)
        ? next(bonus: WeeklyChallenge.reward)
        : done;
  }

  /// Whether [day] had a session.
  bool wasActive(Progress p, DateTime day) =>
      p.activeDays.any((d) => _days(d, day) == 0);

  static List<DateTime> _history(List<DateTime> days, DateTime today) {
    final all = [
      for (final d in days)
        if (_days(d, today) > 0 && _days(d, today) < Progress.historyDays) d,
      today,
    ];
    return List.unmodifiable(all);
  }

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  static int _days(DateTime from, DateTime to) =>
      (_day(to).difference(_day(from)).inHours / 24).round(); // DST-safe
}

/// XP earned during a session.
class XpRules {
  const XpRules();

  static const perCorrect = 10;
  static const sessionBonus = 20;

  /// +2 XP per consecutive right answer beyond the 2nd, capped at +10.
  int forAnswer({required bool correct, required int combo}) =>
      correct ? perCorrect + min(max(combo - 2, 0) * 2, 10) : 0;

  /// Variable reward: a chest with a random amount, rare big prizes.
  int chest(Random random) {
    final roll = random.nextInt(100);
    if (roll < 60) return 5 + random.nextInt(11); // 5-15
    if (roll < 90) return 20 + random.nextInt(11); // 20-30
    return 50 + random.nextInt(51); // 50-100, the jackpot
  }
}
