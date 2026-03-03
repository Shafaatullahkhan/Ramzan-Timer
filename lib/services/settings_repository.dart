import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  static const _bgAzanKey = 'background_azan_enabled';
  static const _locationKey = 'location_name';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get backgroundAzanEnabled => _prefs.getBool(_bgAzanKey) ?? true;

  Future<void> setBackgroundAzanEnabled(bool value) async {
    await _prefs.setBool(_bgAzanKey, value);
  }

  String get locationName => _prefs.getString(_locationKey) ?? 'Swabi';

  Future<void> setLocationName(String value) async {
    await _prefs.setString(_locationKey, value);
  }
}
