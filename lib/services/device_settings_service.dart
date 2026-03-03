import 'package:flutter/services.dart';

class DeviceSettingsService {
  DeviceSettingsService();

  static const MethodChannel _channel = MethodChannel('app.settings');

  Future<bool> openNotificationSettings() async {
    final result = await _channel.invokeMethod<bool>('open_notification_settings');
    return result ?? false;
  }

  Future<bool> openExactAlarmSettings() async {
    final result = await _channel.invokeMethod<bool>('open_exact_alarm_settings');
    return result ?? false;
  }

  Future<bool> openBatteryOptimizationSettings() async {
    final result =
        await _channel.invokeMethod<bool>('open_battery_optimization_settings');
    return result ?? false;
  }
}
