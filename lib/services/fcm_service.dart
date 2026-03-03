import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';

const String maghribTopic = 'maghrib_swabi';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  final notificationService = NotificationService();
  await notificationService.initForBackground();
  await _handleRemoteIftarMessage(notificationService, message);
}

class FcmService {
  FcmService(this._notificationService);

  final NotificationService _notificationService;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init({required bool subscribeToMaghribTopic}) async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (subscribeToMaghribTopic) {
      await subscribeMaghribTopic();
    } else {
      await unsubscribeMaghribTopic();
    }

    final token = await _messaging.getToken();
    debugPrint('FCM token: $token');

    FirebaseMessaging.onMessage.listen((message) async {
      await _handleRemoteIftarMessage(_notificationService, message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Push opened app: ${message.messageId}');
    });
  }

  Future<void> subscribeMaghribTopic() async {
    await _messaging.subscribeToTopic(maghribTopic);
  }

  Future<void> unsubscribeMaghribTopic() async {
    await _messaging.unsubscribeFromTopic(maghribTopic);
  }
}

Future<void> _handleRemoteIftarMessage(
  NotificationService notificationService,
  RemoteMessage message,
) async {
  final title = _extractTitle(message);
  final body = _extractBody(message);
  final eventTime = _extractEventTime(message.data);

  if (eventTime == null) {
    await notificationService.showPushAlert(title: title, body: body);
    return;
  }

  await notificationService.scheduleRemoteIftarAlert(
    when: eventTime,
    title: title,
    body: body,
  );
}

String _extractTitle(RemoteMessage message) {
  final dataTitle = message.data['title'];
  if (dataTitle is String && dataTitle.trim().isNotEmpty) {
    return dataTitle;
  }
  final notificationTitle = message.notification?.title;
  if (notificationTitle != null && notificationTitle.trim().isNotEmpty) {
    return notificationTitle;
  }
  return 'Maghrib Time';
}

String _extractBody(RemoteMessage message) {
  final dataBody = message.data['body'];
  if (dataBody is String && dataBody.trim().isNotEmpty) {
    return dataBody;
  }
  final notificationBody = message.notification?.body;
  if (notificationBody != null && notificationBody.trim().isNotEmpty) {
    return notificationBody;
  }
  return 'It is time for Azan';
}

DateTime? _extractEventTime(Map<String, dynamic> data) {
  final epochValue = data['event_epoch_ms'];
  if (epochValue != null) {
    final raw = epochValue.toString();
    final epochMs = int.tryParse(raw);
    if (epochMs != null && epochMs > 0) {
      return DateTime.fromMillisecondsSinceEpoch(epochMs);
    }
  }

  final isoValue = data['event_time_iso'];
  if (isoValue != null) {
    final parsed = DateTime.tryParse(isoValue.toString());
    if (parsed != null) {
      return parsed;
    }
  }

  return null;
}
