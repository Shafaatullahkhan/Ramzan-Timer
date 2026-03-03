import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/ramadan_schedule.dart';

const String stopAftariActionId = 'stop_aftari_alerts';

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  if (response.actionId != stopAftariActionId) {
    return;
  }
  final notificationService = NotificationService();
  await notificationService.initForBackground();
  await notificationService.stopAllNotifications();
}

class NotificationDebugStatus {
  const NotificationDebugStatus({
    required this.notificationsEnabled,
    required this.exactAlarmEnabled,
    required this.pendingScheduledCount,
  });

  final bool notificationsEnabled;
  final bool? exactAlarmEnabled;
  final int pendingScheduledCount;
}

class NotificationTestDebugInfo {
  const NotificationTestDebugInfo({
    required this.lastTestTapAt,
    required this.lastScheduledFor,
  });

  final DateTime? lastTestTapAt;
  final DateTime? lastScheduledFor;
}

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const int _maghribNotificationBaseId = 1000;
  static const int _scheduledMaghribDays = 30;
  static const int _testNotificationId = 9999;
  static const int _instantTestNotificationId = 9998;
  static const int _quickTestNotificationId = 9997;
  static const int _remoteIftarNotificationId = 9996;
  // Channel IDs are effectively immutable on Android once created.
  // Bump this ID when changing sound/importance behavior.
  static const String maghribChannelId = 'maghrib_azan_channel_v2';
  static const String _fallbackChannelId = 'maghrib_default_channel_v1';
  DateTime? _lastTestTapAt;
  DateTime? _lastScheduledFor;

  Future<void> init() async {
    await _initializeNotifications(requestPermissions: true);
  }

  Future<void> initForBackground() async {
    await _initializeNotifications(requestPermissions: false);
  }

  Future<void> _initializeNotifications({required bool requestPermissions}) async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    tz.initializeTimeZones();
    // Swabi is in Pakistan Standard Time (Asia/Karachi).
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (requestPermissions) {
      await _ensureAndroidPermissions();
    }

    const channel = AndroidNotificationChannel(
      maghribChannelId,
      'Maghrib Azan',
      description: 'Azan alert at Maghrib time',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('azan'),
      playSound: true,
    );
    const fallbackChannel = AndroidNotificationChannel(
      _fallbackChannelId,
      'Maghrib Alerts',
      description: 'Maghrib alert without custom sound fallback',
      importance: Importance.max,
    );

    await android?.createNotificationChannel(channel);
    await android?.createNotificationChannel(fallbackChannel);
  }

  Future<bool> scheduleUpcomingMaghrib(DateTime firstMaghrib) async {
    final hasPermissions = await _ensureAndroidPermissions();
    if (!hasPermissions) {
      return false;
    }
    final scheduleMode = await _resolveScheduleMode();

    await cancelMaghrib();

    final startDate = DateTime(
      firstMaghrib.year,
      firstMaghrib.month,
      firstMaghrib.day,
    );

    for (var dayOffset = 0; dayOffset < _scheduledMaghribDays; dayOffset++) {
      final date = startDate.add(Duration(days: dayOffset));
      final maghrib = RamadanSchedule.maghribForDate(date);

      await _scheduleWithSoundFallback(
        _maghribNotificationBaseId + dayOffset,
        'Maghrib Time',
        'It is time for Azan',
        tz.TZDateTime.from(maghrib, tz.local),
        scheduleMode,
      );
    }
    return true;
  }

  Future<void> cancelMaghrib() async {
    for (var dayOffset = 0; dayOffset < _scheduledMaghribDays; dayOffset++) {
      await _safeCancel(_maghribNotificationBaseId + dayOffset);
    }
  }

  Future<void> stopAllNotifications() async {
    await cancelMaghrib();
    await _safeCancel(_testNotificationId);
    await _safeCancel(_instantTestNotificationId);
    await _safeCancel(_quickTestNotificationId);
    await _safeCancel(_remoteIftarNotificationId);
  }

  Future<bool> scheduleTestInOneMinute() async {
    _lastTestTapAt = DateTime.now();
    final hasPermissions = await _ensureAndroidPermissions();
    if (!hasPermissions) {
      return false;
    }

    await _safeCancel(_testNotificationId);
    final when = tz.TZDateTime.from(
      DateTime.now().add(const Duration(minutes: 1, seconds: 10)),
      tz.local,
    );

    await _scheduleWithSoundFallback(
      _testNotificationId,
      'Test Maghrib Notification',
      'This is a background notification test with Azan sound.',
      when,
      AndroidScheduleMode.alarmClock,
    );

    final pending = await _plugin.pendingNotificationRequests();
    final scheduled = pending.any((request) => request.id == _testNotificationId);
    if (scheduled) {
      _lastScheduledFor = when;
    }
    return scheduled;
  }

  Future<bool> scheduleTestInFifteenSeconds() async {
    _lastTestTapAt = DateTime.now();
    final hasPermissions = await _ensureAndroidPermissions();
    if (!hasPermissions) {
      return false;
    }

    await _safeCancel(_quickTestNotificationId);
    final when = tz.TZDateTime.from(
      DateTime.now().add(const Duration(seconds: 15)),
      tz.local,
    );

    await _scheduleWithSoundFallback(
      _quickTestNotificationId,
      'Quick Test Notification',
      'This should appear in about 15 seconds.',
      when,
      AndroidScheduleMode.alarmClock,
    );

    final pending = await _plugin.pendingNotificationRequests();
    final scheduled = pending.any((request) => request.id == _quickTestNotificationId);
    if (scheduled) {
      _lastScheduledFor = when;
    }
    return scheduled;
  }

  Future<bool> showTestNow() async {
    final hasPermissions = await _ensureAndroidPermissions();
    if (!hasPermissions) {
      return false;
    }

    await _showWithSoundFallback(
      _instantTestNotificationId,
      'Test Notification (Now)',
      'If you can see this and hear Azan, channel is working.',
    );
    return true;
  }

  Future<void> showPushAlert({
    required String title,
    required String body,
  }) async {
    await _showWithSoundFallback(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
    );
  }

  Future<void> scheduleRemoteIftarAlert({
    required DateTime when,
    required String title,
    required String body,
  }) async {
    final target = tz.TZDateTime.from(when, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (!target.isAfter(now.add(const Duration(seconds: 2)))) {
      await showPushAlert(title: title, body: body);
      return;
    }

    final scheduleMode = await _resolveScheduleMode();
    await _safeCancel(_remoteIftarNotificationId);
    await _scheduleWithSoundFallback(
      _remoteIftarNotificationId,
      title,
      body,
      target,
      scheduleMode,
    );
  }

  Future<void> _safeCancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (error, stackTrace) {
      debugPrint('Cancel failed for id=$id: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _onNotificationResponse(NotificationResponse response) async {
    if (response.actionId == stopAftariActionId) {
      await stopAllNotifications();
    }
  }

  Future<NotificationDebugStatus> getDebugStatus() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final pending = await _plugin.pendingNotificationRequests();

    if (android == null) {
      return NotificationDebugStatus(
        notificationsEnabled: true,
        exactAlarmEnabled: null,
        pendingScheduledCount: pending.length,
      );
    }

    final notificationsEnabled = await android.areNotificationsEnabled() ?? true;
    final exactAlarmEnabled = await android.canScheduleExactNotifications();

    return NotificationDebugStatus(
      notificationsEnabled: notificationsEnabled,
      exactAlarmEnabled: exactAlarmEnabled,
      pendingScheduledCount: pending.length,
    );
  }

  NotificationTestDebugInfo getTestDebugInfo() {
    return NotificationTestDebugInfo(
      lastTestTapAt: _lastTestTapAt,
      lastScheduledFor: _lastScheduledFor,
    );
  }

  Future<bool> _ensureAndroidPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return true;
    }

    final notificationGranted = await android.requestNotificationsPermission();
    if (notificationGranted == false) {
      return false;
    }

    final canScheduleExact = await android.canScheduleExactNotifications();
    // On Android versions where exact alarm access is not applicable, plugins can return null.
    if (canScheduleExact == false) {
      // Best effort only. We'll fallback to inexact scheduling if denied.
      await android.requestExactAlarmsPermission();
    }

    return true;
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    final canScheduleExact = await android.canScheduleExactNotifications();
    if (canScheduleExact == false) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  NotificationDetails _notificationDetails({required bool useAzanSound}) {
    if (useAzanSound) {
      return const NotificationDetails(
        android: AndroidNotificationDetails(
          maghribChannelId,
          'Maghrib Azan',
          channelDescription: 'Azan alert at Maghrib time',
          importance: Importance.max,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(
            'It is time for Azan. May your iftar be blessed.',
          ),
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: RawResourceAndroidNotificationSound('azan'),
          playSound: true,
          color: Color(0xFFE7B15A),
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction(
              stopAftariActionId,
              'Stop',
              cancelNotification: true,
            ),
          ],
        ),
      );
    }
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _fallbackChannelId,
        'Maghrib Alerts',
        channelDescription: 'Maghrib alert without custom sound fallback',
        importance: Importance.max,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(
          'It is time for Azan. May your iftar be blessed.',
        ),
        category: AndroidNotificationCategory.alarm,
        color: Color(0xFFE7B15A),
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            stopAftariActionId,
            'Stop',
            cancelNotification: true,
          ),
        ],
      ),
    );
  }

  Future<void> _scheduleWithSoundFallback(
    int id,
    String title,
    String body,
    tz.TZDateTime when,
    AndroidScheduleMode scheduleMode,
  ) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _notificationDetails(useAzanSound: true),
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } on PlatformException catch (error, stackTrace) {
      if (error.code != 'invalid_sound') {
        rethrow;
      }
      debugPrint('Custom sound resource not found. Falling back to default sound.');
      debugPrintStack(stackTrace: stackTrace);
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _notificationDetails(useAzanSound: false),
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> _showWithSoundFallback(
    int id,
    String title,
    String body,
  ) async {
    try {
      await _plugin.show(
        id,
        title,
        body,
        _notificationDetails(useAzanSound: true),
      );
    } on PlatformException catch (error, stackTrace) {
      if (error.code != 'invalid_sound') {
        rethrow;
      }
      debugPrint('Custom sound resource not found. Falling back to default sound.');
      debugPrintStack(stackTrace: stackTrace);
      await _plugin.show(
        id,
        title,
        body,
        _notificationDetails(useAzanSound: false),
      );
    }
  }
}
