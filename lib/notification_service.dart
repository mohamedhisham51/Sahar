import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:sahar/arabic_format.dart';
import 'package:sahar/night_calculator.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationScheduleResult {
  const NotificationScheduleResult({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;
}

class NotificationService {
  static const String _channelId = 'sahar_last_third';
  static const String _channelName = 'الثلث الأخير من الليل';
  static const String _channelDescription =
      'تنبيه بداية الثلث الأخير من الليل مع العدّ التنازلي حتى الفجر';
  static const int _baseNotificationId = 1000;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz_data.initializeTimeZones();
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<NotificationScheduleResult> scheduleNights(
    List<NightTimes> nights,
    DateTime now,
  ) async {
    await initialize();

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final notificationsGranted =
        await androidPlugin?.requestNotificationsPermission() ?? true;

    bool exactAlarmsGranted =
        await androidPlugin?.canScheduleExactNotifications() ?? false;
    if (!exactAlarmsGranted) {
      exactAlarmsGranted =
          await androidPlugin?.requestExactAlarmsPermission() ?? false;
      exactAlarmsGranted =
          await androidPlugin?.canScheduleExactNotifications() ??
              exactAlarmsGranted;
    }

    await _plugin.cancelAll();

    if (!notificationsGranted) {
      return NotificationScheduleResult(
        notificationsGranted: false,
        exactAlarmsGranted: exactAlarmsGranted,
      );
    }

    final scheduleMode = exactAlarmsGranted
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (var i = 0; i < nights.length; i++) {
      final night = nights[i];
      final id = _baseNotificationId + i;
      final body = 'المتبقي حتى الفجر • الفجر ${formatArabicTime(night.fajr)}';

      final inLastThirdNow =
          !now.isBefore(night.lastThirdStart) && now.isBefore(night.fajr);

      if (inLastThirdNow) {
        final remainingMs = night.fajr.difference(now).inMilliseconds;
        if (remainingMs > 0) {
          await _plugin.show(
            id: id,
            title: _channelName,
            body: body,
            notificationDetails: _buildDetails(
              fajr: night.fajr,
              timeoutAfterMs: remainingMs,
            ),
          );
        }
        continue;
      }

      if (night.lastThirdStart.isAfter(now)) {
        final timeoutAfterMs = night.duration.inMilliseconds;
        if (timeoutAfterMs > 0) {
          await _plugin.zonedSchedule(
            id: id,
            title: _channelName,
            body: body,
            scheduledDate: tz.TZDateTime.from(night.lastThirdStart, tz.local),
            notificationDetails: _buildDetails(
              fajr: night.fajr,
              timeoutAfterMs: timeoutAfterMs,
            ),
            androidScheduleMode: scheduleMode,
          );
        }
      }
    }

    return NotificationScheduleResult(
      notificationsGranted: true,
      exactAlarmsGranted: exactAlarmsGranted,
    );
  }

  NotificationDetails _buildDetails({
    required DateTime fajr,
    required int timeoutAfterMs,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: false,
        enableVibration: false,
        silent: true,
        ongoing: true,
        autoCancel: false,
        showWhen: true,
        when: fajr.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: true,
        timeoutAfter: timeoutAfterMs,
      ),
    );
  }
}
