import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/fcm_service.dart';
import '../services/settings_repository.dart';
import '../services/notification_service.dart';

class BackgroundSettingsCubit extends Cubit<bool> {
  BackgroundSettingsCubit(this._settings, this._notificationService, this._fcmService)
      : super(_settings.backgroundAzanEnabled);

  final SettingsRepository _settings;
  final NotificationService _notificationService;
  final FcmService _fcmService;

  Future<void> toggle(DateTime maghribTime) async {
    final next = !state;
    emit(next);
    await _settings.setBackgroundAzanEnabled(next);
    if (next) {
      await _fcmService.subscribeMaghribTopic();
      await _notificationService.scheduleUpcomingMaghrib(maghribTime);
    } else {
      await _fcmService.unsubscribeMaghribTopic();
      await _notificationService.cancelMaghrib();
    }
  }

  Future<bool> scheduleTestNotification() async {
    return _notificationService.scheduleTestInOneMinute();
  }

  Future<bool> scheduleQuickTestNotification() async {
    return _notificationService.scheduleTestInFifteenSeconds();
  }

  Future<bool> showTestNow() async {
    return _notificationService.showTestNow();
  }

  Future<void> stopAllNotifications() async {
    await _notificationService.stopAllNotifications();
  }

  Future<NotificationDebugStatus> fetchNotificationStatus() async {
    return _notificationService.getDebugStatus();
  }

  NotificationTestDebugInfo fetchTestDebugInfo() {
    return _notificationService.getTestDebugInfo();
  }
}
