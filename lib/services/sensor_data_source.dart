import '../models/ble_device.dart';
import '../models/connection_status.dart';
import '../models/sensor_reading.dart';

/// Abstração da fonte de dados do sensor. Existem duas implementações:
///
/// - [BleSensorDataSource]: papel de cliente GATT BLE real, conectando ao
///   ESP32 (seção 4.2/4.3 do TCC).
/// - [MockSensorDataSource]: gera leituras simuladas localmente, permitindo
///   desenvolver e demonstrar o app sem o hardware físico.
///
/// Ao depender apenas desta interface, toda a camada de UI e de providers
/// funciona de forma idêntica nos dois modos.
abstract class SensorDataSource {
  Stream<ConnectionStatus> get connectionStatus;
  Stream<List<BleDeviceInfo>> get scanResults;
  Stream<SensorReading> get readings;

  String? get connectedDeviceName;

  Future<void> startScan();
  Future<void> stopScan();
  Future<void> connect(String deviceId);
  Future<void> disconnect();

  void dispose();
}
