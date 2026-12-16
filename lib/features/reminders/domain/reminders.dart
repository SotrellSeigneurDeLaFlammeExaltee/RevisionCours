/// When and whether to remind the user to practise.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.hour = 18,
    this.minute = 0,
  });

  final bool enabled;
  final int hour;
  final int minute;

  ReminderSettings copyWith({bool? enabled, int? hour, int? minute}) =>
      ReminderSettings(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
  };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    final hour = json['hour'] as int;
    final minute = json['minute'] as int;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw const FormatException('Heure de rappel invalide');
    }
    return ReminderSettings(
      enabled: json['enabled'] as bool,
      hour: hour,
      minute: minute,
    );
  }
}

/// One notification to show at [at].
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Shows notifications; the app replaces the whole plan at each change.
abstract class ReminderScheduler {
  Future<void> replaceAll(List<PlannedReminder> reminders);
}

/// Plans the next two weeks of reminders.
///
/// Notifications cannot check at display time whether a session was done,
/// so the plan is rebuilt at launch and after each session: today's
/// reminders disappear once the flame is safe.
class ReminderPlanner {
  const ReminderPlanner();

  static const days = 14;
  static const eveningHour = 20;
  static const eveningMinute = 30;

  static const _daily = [
    'Ta session du jour t\'attend : 10 questions, 3 minutes.',
    'Un petit quiz avant de souffler ? Ta mémoire te dira merci.',
    'Le renard a préparé tes révisions du jour 🦊',
    'Quelques questions maintenant, beaucoup moins de stress au contrôle.',
  ];

  List<PlannedReminder> plan({
    required ReminderSettings settings,
    required DateTime now,
    required bool doneToday,
    required int streak,
  }) {
    if (!settings.enabled) return const [];
    final today = DateTime(now.year, now.month, now.day);
    final eveningAfterDaily =
        settings.hour * 60 + settings.minute < eveningHour * 60 + eveningMinute;
    final out = <PlannedReminder>[];
    for (var d = 0; d < days; d++) {
      if (d == 0 && doneToday) continue;
      final day = DateTime(today.year, today.month, today.day + d);
      final daily = DateTime(
        day.year,
        day.month,
        day.day,
        settings.hour,
        settings.minute,
      );
      if (daily.isAfter(now)) {
        out.add(
          PlannedReminder(
            id: 100 + d,
            at: daily,
            title: 'Revizz',
            body: _daily[day.day % _daily.length],
          ),
        );
      }
      final evening = DateTime(
        day.year,
        day.month,
        day.day,
        eveningHour,
        eveningMinute,
      );
      if (eveningAfterDaily && evening.isAfter(now)) {
        out.add(
          PlannedReminder(
            id: 200 + d,
            at: evening,
            title: '🔥 Série en danger',
            body: d == 0 && streak > 0
                ? 'Ta flamme de $streak jour${streak > 1 ? 's' : ''} '
                      's\'éteint à minuit. Une session et elle est sauvée !'
                : 'Ta flamme s\'éteint à minuit. 3 minutes suffisent !',
          ),
        );
      }
    }
    return out;
  }
}

/// What the home-screen widget shows.
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.streak,
    required this.level,
    required this.lastSessionDay,
  });

  final int streak;
  final int level;

  /// `yyyy-MM-dd`, so the widget can tell alone whether today is done.
  final String? lastSessionDay;

  static String day(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';
}

/// Pushes a [WidgetSnapshot] to the home-screen widget.
abstract class WidgetPublisher {
  Future<void> publish(WidgetSnapshot snapshot);
}
