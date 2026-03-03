import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/fcm_service.dart';
import 'services/notification_service.dart';
import 'services/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final settingsRepository = SettingsRepository();
  await settingsRepository.init();

  final notificationService = NotificationService();
  await notificationService.init();
  final fcmService = FcmService(notificationService);
  await fcmService.init(
    subscribeToMaghribTopic: settingsRepository.backgroundAzanEnabled,
  );
  runApp(
    RamadanTimingApp(
      notificationService: notificationService,
      settingsRepository: settingsRepository,
      fcmService: fcmService,
    ),
  );
}
