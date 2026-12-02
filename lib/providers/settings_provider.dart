import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../models/app_mode.dart';
import 'repository_providers.dart';

export '../models/app_mode.dart';

class AppModeController extends StateNotifier<AppMode> {
  AppModeController(this._repository) : super(AppMode.mock) {
    _load();
  }

  final SettingsRepository _repository;

  Future<void> _load() async {
    state = await _repository.loadMode();
  }

  Future<void> setMode(AppMode mode) async {
    if (state == mode) return;
    state = mode;
    await _repository.saveMode(mode);
  }
}

final appModeProvider = StateNotifierProvider<AppModeController, AppMode>(
  (ref) => AppModeController(ref.watch(settingsRepositoryProvider)),
);
