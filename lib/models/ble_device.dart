/// Representa um dispositivo BLE encontrado durante o escaneamento, exibido
/// na tela de escaneamento (seção 4.3.1 do TCC).
class BleDeviceInfo {
  const BleDeviceInfo({
    required this.id,
    required this.name,
    required this.rssi,
    this.isCompatible = false,
  });

  /// Identificador único do dispositivo (endereço MAC no Android).
  final String id;

  final String name;

  /// Intensidade de sinal recebido, em dBm (valores mais próximos de 0 = mais
  /// forte). Usado para o indicador visual de intensidade de sinal.
  final int rssi;

  /// Indica se o dispositivo anuncia o serviço Environmental Sensing
  /// (0x181A), ou seja, se é compatível com o perfil GATT esperado pelo app.
  final bool isCompatible;
}
