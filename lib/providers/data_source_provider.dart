import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ble_sensor_data_source.dart';
import '../services/mock_sensor_data_source.dart';
import '../services/sensor_data_source.dart';
import 'settings_provider.dart';

/// Fornece a implementação ativa de [SensorDataSource], alternando entre
/// simulada e BLE real conforme o [appModeProvider]. Sempre que o modo muda,
/// a instância anterior é descartada (`dispose`) e uma nova é criada.
final dataSourceProvider = Provider<SensorDataSource>((ref) {
  final mode = ref.watch(appModeProvider);
  final dataSource =
      mode == AppMode.mock ? MockSensorDataSource() : BleSensorDataSource();
  ref.onDispose(dataSource.dispose);
  return dataSource;
});
