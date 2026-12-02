import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_thresholds.dart';
import '../models/app_mode.dart';

/// Persiste as preferências locais do app: os limiares de alerta
/// configurados pelo produtor e o modo de operação (simulado ou BLE real).
class SettingsRepository {
  static const _modeKey = 'app_mode';
  static const _minTempKey = 'min_temperature';
  static const _maxTempKey = 'max_temperature';
  static const _minHumidityKey = 'min_humidity';
  static const _maxHumidityKey = 'max_humidity';
  static const _minPressureKey = 'min_pressure';
  static const _maxPressureKey = 'max_pressure';

  Future<AlertThresholds> loadThresholds() async {
    final prefs = await SharedPreferences.getInstance();
    return AlertThresholds(
      minTemperature: prefs.getDouble(_minTempKey) ??
          AlertThresholds.defaults.minTemperature,
      maxTemperature: prefs.getDouble(_maxTempKey) ??
          AlertThresholds.defaults.maxTemperature,
      minHumidity: prefs.getDouble(_minHumidityKey) ??
          AlertThresholds.defaults.minHumidity,
      maxHumidity: prefs.getDouble(_maxHumidityKey) ??
          AlertThresholds.defaults.maxHumidity,
      minPressure: prefs.getDouble(_minPressureKey) ??
          AlertThresholds.defaults.minPressure,
      maxPressure: prefs.getDouble(_maxPressureKey) ??
          AlertThresholds.defaults.maxPressure,
    );
  }

  Future<void> saveThresholds(AlertThresholds thresholds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_minTempKey, thresholds.minTemperature);
    await prefs.setDouble(_maxTempKey, thresholds.maxTemperature);
    await prefs.setDouble(_minHumidityKey, thresholds.minHumidity);
    await prefs.setDouble(_maxHumidityKey, thresholds.maxHumidity);
    await prefs.setDouble(_minPressureKey, thresholds.minPressure);
    await prefs.setDouble(_maxPressureKey, thresholds.maxPressure);
  }

  Future<AppMode> loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_modeKey);
    return raw == 'real' ? AppMode.real : AppMode.mock;
  }

  Future<void> saveMode(AppMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode == AppMode.real ? 'real' : 'mock');
  }
}
