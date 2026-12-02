/// UUIDs do perfil GATT utilizado pelo nó sensor (ESP32 + BME280).
///
/// O TCC especifica o uso do Environmental Sensing Profile (ESP) do
/// Bluetooth SIG (ver seção 2.5.1), por isso este app usa os UUIDs padrão de
/// 16 bits (expandidos para a base UUID de 128 bits do Bluetooth), em vez de
/// UUIDs customizados. Isso garante compatibilidade com qualquer firmware
/// ESP32 que implemente o Environmental Sensing Service corretamente.
///
/// Referência: Bluetooth SIG - Environmental Sensing Service (0x181A),
/// características Temperature (0x2A6E), Humidity (0x2A6F) e
/// Pressure (0x2A6D).
class BleUuids {
  BleUuids._();

  static const String environmentalSensingService =
      '0000181a-0000-1000-8000-00805f9b34fb';

  static const String temperatureCharacteristic =
      '00002a6e-0000-1000-8000-00805f9b34fb';

  static const String humidityCharacteristic =
      '00002a6f-0000-1000-8000-00805f9b34fb';

  static const String pressureCharacteristic =
      '00002a6d-0000-1000-8000-00805f9b34fb';
}

/// Codec de decodificação dos valores binários recebidos via notificação
/// GATT, seguindo o formato de ponto fixo definido pelo Bluetooth SIG para
/// cada característica do Environmental Sensing Service (little-endian).
class EssCodec {
  EssCodec._();

  /// Temperature (0x2A6E): sint16, resolução de 0,01 °C.
  static double decodeTemperature(List<int> bytes) {
    final raw = _toInt16(bytes);
    return raw / 100.0;
  }

  /// Humidity (0x2A6F): uint16, resolução de 0,01 %.
  static double decodeHumidity(List<int> bytes) {
    final raw = _toUint16(bytes);
    return raw / 100.0;
  }

  /// Pressure (0x2A6D): uint32, resolução de 0,1 Pa. Convertido para hPa.
  static double decodePressure(List<int> bytes) {
    final raw = _toUint32(bytes);
    return raw / 1000.0;
  }

  static int _toInt16(List<int> b) {
    final v = _toUint16(b);
    return v >= 0x8000 ? v - 0x10000 : v;
  }

  static int _toUint16(List<int> b) {
    if (b.length < 2) return 0;
    return b[0] | (b[1] << 8);
  }

  static int _toUint32(List<int> b) {
    if (b.length < 4) return 0;
    return b[0] | (b[1] << 8) | (b[2] << 16) | (b[3] << 24);
  }
}
