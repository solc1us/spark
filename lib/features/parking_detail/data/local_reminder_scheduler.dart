import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';

class LocalReminderScheduler implements ReminderScheduler {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _payloadPrefix = 'spark-parking-session:';

  Future<void> _initialize() async {
    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(settings: settings);
  }

  int _notificationId(String sessionId) {
    var id = 0;

    for (final character in sessionId.codeUnits) {
      id = (id * 31 + character) & 0x7fffffff;
    }

    return id;
  }

  @override
  Future<bool> scheduleReminder(ParkingSession session) async {
    final reminderAt = session.reminderAt;

    if (session.status != 'active' || reminderAt == null) {
      await cancelReminder(session.id);
      return false;
    }

    try {
      await _initialize();

      final scheduledDate = tz.TZDateTime.from(reminderAt, tz.local);
      if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        await cancelReminder(session.id);
        return false;
      }

      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      final allowed = await android?.requestNotificationsPermission();
      if (allowed == false) return false;

      await _notifications.zonedSchedule(
        id: _notificationId(session.id),
        title: 'Pengingat parkir',
        body: 'Waktu pengingat parkir Anda sudah tiba.',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'parking_reminders',
            'Pengingat parkir',
            channelDescription: 'Pengingat untuk sesi parkir.',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '$_payloadPrefix${session.id}',
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> cancelReminder(String id) async {
    try {
      await _initialize();
      await _notifications.cancel(id: _notificationId(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelForLogout() async {
    await _initialize();

    final pending = await _notifications.pendingNotificationRequests();

    for (final request in pending) {
      if (request.payload?.startsWith(_payloadPrefix) == true) {
        await _notifications.cancel(id: request.id);
      }
    }
  }
}
