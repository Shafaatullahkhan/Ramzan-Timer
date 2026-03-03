import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/settings_repository.dart';

class LocationCubit extends Cubit<String> {
  LocationCubit(this._settings) : super(_settings.locationName);

  final SettingsRepository _settings;

  Future<void> setLocation(String value) async {
    final next = value.trim().isEmpty ? 'Swabi' : value.trim();
    emit(next);
    await _settings.setLocationName(next);
  }
}
