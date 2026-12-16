import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/reminders/domain/reminders.dart';

void main() {
  const planner = ReminderPlanner();
  final morning = DateTime(2026, 12, 16, 9);

  test('two weeks of daily and evening reminders', () {
    final plan = planner.plan(
      settings: const ReminderSettings(),
      now: morning,
      doneToday: false,
      streak: 4,
    );
    expect(plan, hasLength(ReminderPlanner.days * 2));
    expect(plan.first.at, DateTime(2026, 12, 16, 18));
    final tonight = plan.firstWhere((r) => r.id == 200);
    expect(tonight.at, DateTime(2026, 12, 16, 20, 30));
    expect(tonight.body, contains('4 jours'));
    expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
  });

  test('nothing today once the session is done', () {
    final plan = planner.plan(
      settings: const ReminderSettings(),
      now: morning,
      doneToday: true,
      streak: 5,
    );
    expect(plan.every((r) => r.at.day != 16), isTrue);
    expect(plan.first.at, DateTime(2026, 12, 17, 18));
  });

  test(
    'past times are skipped and late daily reminders drop the evening one',
    () {
      final plan = planner.plan(
        settings: const ReminderSettings(hour: 21),
        now: DateTime(2026, 12, 16, 22),
        doneToday: false,
        streak: 0,
      );
      expect(plan, hasLength(ReminderPlanner.days - 1));
      expect(plan.every((r) => r.at.hour == 21), isTrue);
    },
  );

  test('disabled reminders plan nothing; settings round-trip', () {
    expect(
      planner.plan(
        settings: const ReminderSettings(enabled: false),
        now: morning,
        doneToday: false,
        streak: 1,
      ),
      isEmpty,
    );
    final s = ReminderSettings.fromJson(
      const ReminderSettings(hour: 7, minute: 45).toJson(),
    );
    expect((s.hour, s.minute, s.enabled), (7, 45, true));
    expect(
      () =>
          ReminderSettings.fromJson({'enabled': true, 'hour': 25, 'minute': 0}),
      throwsFormatException,
    );
  });

  test('the widget day is written yyyy-MM-dd', () {
    expect(WidgetSnapshot.day(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
