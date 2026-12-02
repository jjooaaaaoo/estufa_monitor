import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../models/alert_thresholds.dart';
import 'repository_providers.dart';

class ThresholdsController extends StateNotifier<AlertThresholds> {
  ThresholdsController(this._repository) : super(AlertThresholds.defaults) {
    _load();
  }

  final SettingsRepository _repository;

  Future<void> _load() async {
    state = await _repository.loadThresholds();
  }

  Future<void> update(AlertThresholds thresholds) async {
    state = thresholds;
    await _repository.saveThresholds(thresholds);
  }

  Future<void> restoreDefaults() => update(AlertThresholds.defaults);
}

final thresholdsProvider =
    StateNotifierProvider<ThresholdsController, AlertThresholds>((ref) {
  return ThresholdsController(ref.watch(settingsRepositoryProvider));
});
