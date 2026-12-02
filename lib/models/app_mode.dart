/// Modo de operação do app: [mock] usa dados simulados (sem hardware),
/// [real] usa a conexão BLE real com o ESP32.
enum AppMode { mock, real }

extension AppModeLabels on AppMode {
  String get label => switch (this) {
        AppMode.mock => 'Simulado',
        AppMode.real => 'BLE real (ESP32)',
      };

  String get description => switch (this) {
        AppMode.mock =>
          'Gera leituras de teste automaticamente, sem precisar de um '
              'ESP32 físico. Ideal para desenvolvimento e demonstração.',
        AppMode.real =>
          'Escaneia e conecta a um ESP32 real via Bluetooth Low Energy, '
              'lendo os dados do sensor BME280 pelo perfil GATT.',
      };
}
