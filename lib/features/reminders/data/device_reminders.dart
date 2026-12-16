import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminders.dart';

/// Local notifications through the system (no server, no network).
class DeviceReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Rappels de révision',
      channelDescription: 'Session du jour et série en danger',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _init();
    await _plugin.cancelAll();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details,
        // Inexact: no exact-alarm permission, a few minutes late is fine.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
      );
    }
  }
}

/// The Android home-screen widget (RevizzWidgetProvider on the native side).
class DeviceWidgetPublisher implements WidgetPublisher {
  @override
  Future<void> publish(WidgetSnapshot s) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await HomeWidget.saveWidgetData<int>('streak', s.streak);
    await HomeWidget.saveWidgetData<int>('level', s.level);
    await HomeWidget.saveWidgetData<String>('lastSessionDay', s.lastSessionDay);
    await HomeWidget.updateWidget(androidName: 'RevizzWidgetProvider');
  }
}
