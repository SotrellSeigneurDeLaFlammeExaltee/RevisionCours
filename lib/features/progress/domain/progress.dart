import 'dart:math';

/// Long-term progress of the user: XP and daily streak.
class Progress {
  const Progress({
    this.xp = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.freezes = 0,
    this.lastSessionDay,
  });

  /// Starting state: the first level bar is already 20 % full, because
  /// progress already started is more motivating (endowed progress effect).
  static const initial = Progress(xp: 20);

  final int xp;
  final int streak;
  final int bestStreak;

  /// Streak freezes: each one covers one missed day automatically.
  final int freezes;

  /// Calendar day (local, time at midnight) of the last finished session.
  final DateTime? lastSessionDay;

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
  };

  factory Progress.fromJson(Map<String, dynamic> json) => Progress(
    xp: json['xp'] as int,
    streak: json['streak'] as int,
    bestStreak: json['bestStreak'] as int,
    freezes: json['freezes'] as int,
    lastSessionDay: json['lastSessionDay'] == null
        ? null
        : DateTime.parse(json['lastSessionDay'] as String),
  );
}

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

  Progress completeSession(Progress p, DateTime now, int xpEarned) {
    final today = _day(now);
    final last = p.lastSessionDay;
    var streak = p.streak;
    var freezes = p.freezes;
    if (last == null) {
      streak = 1;
    } else {
      final missed = _days(last, now) - 1;
      if (missed >= 0 && missed <= freezes) {
        freezes -= missed;
        streak += 1;
      } else if (missed > freezes) {
        streak = 1;
      }
    }
    if (streak != p.streak && streak % freezeEvery == 0) {
      freezes = min(freezes + 1, maxFreezes);
    }
    return Progress(
      xp: p.xp + xpEarned,
      streak: streak,
      bestStreak: max(p.bestStreak, streak),
      freezes: freezes,
      lastSessionDay: today,
    );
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
