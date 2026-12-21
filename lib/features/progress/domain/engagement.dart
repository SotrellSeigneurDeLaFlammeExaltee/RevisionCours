/// Choices of the user about motivation: daily goal and sounds.
class AppPrefs {
  const AppPrefs({this.dailyGoal = 50, this.sound = true});

  /// XP goals offered, from relaxed to intense. Choosing one is a small
  /// commitment the user then wants to keep (consistency effect).
  static const goals = {
    20: 'Détente',
    50: 'Régulier',
    100: 'Sérieux',
    150: 'Intense',
  };

  final int dailyGoal;
  final bool sound;

  AppPrefs copyWith({int? dailyGoal, bool? sound}) => AppPrefs(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    sound: sound ?? this.sound,
  );

  Map<String, dynamic> toJson() => {'dailyGoal': dailyGoal, 'sound': sound};

  factory AppPrefs.fromJson(Map<String, dynamic> json) {
    final goal = json['dailyGoal'];
    return AppPrefs(
      dailyGoal: goals.containsKey(goal) ? goal as int : 50,
      sound: json['sound'] is bool ? json['sound'] as bool : true,
    );
  }
}

/// What badges are computed from.
class BadgeStats {
  const BadgeStats({
    this.bestStreak = 0,
    this.xp = 0,
    this.sessions = 0,
    this.perfectSessions = 0,
    this.seenQuestions = 0,
    this.solidNotions = 0,
    this.challengesWon = 0,
  });

  final int bestStreak;
  final int xp;
  final int sessions;
  final int perfectSessions;
  final int seenQuestions;

  /// Notions whose mastery is "solid".
  final int solidNotions;

  /// Weekly challenges won.
  final int challengesWon;
}

/// A collectible goal; tiers of the same family share a [family].
class Achievement {
  const Achievement({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.target,
    required this.value,
  });

  final String id;
  final String emoji;
  final String title;
  final String description;
  final int target;
  final int Function(BadgeStats) value;

  bool unlocked(BadgeStats s) => value(s) >= target;

  /// 0..1, shown on locked badges so the next one always looks close.
  double progress(BadgeStats s) => (value(s) / target).clamp(0, 1).toDouble();
}

/// Every badge of the app. A new badge is one more entry.
abstract final class Achievements {
  static int _streak(BadgeStats s) => s.bestStreak;
  static int _xp(BadgeStats s) => s.xp;
  static int _sessions(BadgeStats s) => s.sessions;
  static int _perfect(BadgeStats s) => s.perfectSessions;
  static int _seen(BadgeStats s) => s.seenQuestions;
  static int _solid(BadgeStats s) => s.solidNotions;
  static int _challenges(BadgeStats s) => s.challengesWon;

  static final List<Achievement> all = [
    Achievement(
      id: 'first',
      emoji: '🐣',
      title: 'Premier pas',
      description: 'Finir une session',
      target: 1,
      value: _sessions,
    ),
    Achievement(
      id: 'streak3',
      emoji: '🔥',
      title: 'Ça chauffe',
      description: '3 jours de suite',
      target: 3,
      value: _streak,
    ),
    Achievement(
      id: 'streak7',
      emoji: '🌶️',
      title: 'Une semaine pleine',
      description: '7 jours de suite',
      target: 7,
      value: _streak,
    ),
    Achievement(
      id: 'streak30',
      emoji: '☄️',
      title: 'Inarrêtable',
      description: '30 jours de suite',
      target: 30,
      value: _streak,
    ),
    Achievement(
      id: 'streak100',
      emoji: '💎',
      title: 'Légende',
      description: '100 jours de suite',
      target: 100,
      value: _streak,
    ),
    Achievement(
      id: 'perfect1',
      emoji: '🎯',
      title: 'Sans faute',
      description: 'Une session sans erreur',
      target: 1,
      value: _perfect,
    ),
    Achievement(
      id: 'perfect10',
      emoji: '🏹',
      title: 'Tireur d\'élite',
      description: '10 sessions sans erreur',
      target: 10,
      value: _perfect,
    ),
    Achievement(
      id: 'sessions25',
      emoji: '🏃',
      title: 'Habitué',
      description: '25 sessions',
      target: 25,
      value: _sessions,
    ),
    Achievement(
      id: 'seen100',
      emoji: '📚',
      title: 'Curieux',
      description: '100 questions différentes',
      target: 100,
      value: _seen,
    ),
    Achievement(
      id: 'seen500',
      emoji: '🧠',
      title: 'Encyclopédie',
      description: '500 questions différentes',
      target: 500,
      value: _seen,
    ),
    Achievement(
      id: 'solid1',
      emoji: '🥉',
      title: 'Première notion',
      description: '1 fiche maîtrisée',
      target: 1,
      value: _solid,
    ),
    Achievement(
      id: 'solid10',
      emoji: '🥈',
      title: 'Solide',
      description: '10 fiches maîtrisées',
      target: 10,
      value: _solid,
    ),
    Achievement(
      id: 'solid40',
      emoji: '🥇',
      title: 'Major de promo',
      description: '40 fiches maîtrisées',
      target: 40,
      value: _solid,
    ),
    Achievement(
      id: 'xp1000',
      emoji: '⭐',
      title: 'Mille',
      description: '1 000 XP',
      target: 1000,
      value: _xp,
    ),
    Achievement(
      id: 'xp5000',
      emoji: '🌟',
      title: 'Étoile',
      description: '5 000 XP',
      target: 5000,
      value: _xp,
    ),
    Achievement(
      id: 'challenge1',
      emoji: '🚩',
      title: 'Défi relevé',
      description: '1 défi de la semaine',
      target: 1,
      value: _challenges,
    ),
    Achievement(
      id: 'challenge5',
      emoji: '🏔️',
      title: 'Alpiniste',
      description: '5 défis de la semaine',
      target: 5,
      value: _challenges,
    ),
    Achievement(
      id: 'challenge15',
      emoji: '👑',
      title: 'Semestre de feu',
      description: '15 défis de la semaine',
      target: 15,
      value: _challenges,
    ),
  ];

  static List<Achievement> newlyUnlocked(BadgeStats before, BadgeStats after) =>
      [
        for (final b in all)
          if (!b.unlocked(before) && b.unlocked(after)) b,
      ];
}

/// Flame color by streak length: it changes at 7, 30 and 100 days so a long
/// streak looks worth keeping (endowment effect).
enum FlameTier {
  ember(0),
  fire(7),
  blaze(30),
  diamond(100);

  const FlameTier(this.from);

  final int from;

  static FlameTier of(int streak) =>
      values.lastWhere((t) => streak >= t.from, orElse: () => ember);
}
