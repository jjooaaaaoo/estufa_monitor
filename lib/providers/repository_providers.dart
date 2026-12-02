import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database_helper.dart';
import '../data/reading_repository.dart';
import '../data/settings_repository.dart';
import '../services/notification_service.dart';
import '../services/permission_service.dart';

/// Providers de infraestrutura (banco de dados, repositórios e serviços)
/// compartilhados entre os demais providers de estado.

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final readingRepositoryProvider = Provider<ReadingRepository>((ref) {
  return ReadingRepository(ref.watch(databaseHelperProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

/// A instância de [NotificationService] é criada e inicializada uma única
/// vez em `main.dart` e injetada aqui via `overrideWithValue`.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(
    'notificationServiceProvider deve ser sobrescrito em main.dart após '
    'NotificationService.init()',
  );
});
