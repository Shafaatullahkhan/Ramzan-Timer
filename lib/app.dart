import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/app_bloc.dart';
import 'bloc/app_event.dart';
import 'bloc/audio_cubit.dart';
import 'bloc/background_settings_cubit.dart';
import 'bloc/location_cubit.dart';
import 'services/fcm_service.dart';
import 'services/notification_service.dart';
import 'services/settings_repository.dart';
import 'ui/splash_screen.dart';

class RamadanTimingApp extends StatelessWidget {
  const RamadanTimingApp({
    super.key,
    required this.notificationService,
    required this.settingsRepository,
    required this.fcmService,
  });

  final NotificationService notificationService;
  final SettingsRepository settingsRepository;
  final FcmService fcmService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AppBloc(notificationService, settingsRepository)..add(const AppStarted()),
        ),
        BlocProvider(create: (_) => AudioCubit()),
        BlocProvider(
          create: (_) => BackgroundSettingsCubit(
            settingsRepository,
            notificationService,
            fcmService,
          ),
        ),
        BlocProvider(create: (_) => LocationCubit(settingsRepository)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Ramadan Timer',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
