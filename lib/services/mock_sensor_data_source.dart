import 'dart:async';
import 'dart:math';

import '../models/ble_device.dart';
import '../models/connection_status.dart';
import '../models/sensor_reading.dart';
import 'sensor_data_source.dart';

/// Fonte de dados simulada, usada quando ainda não há um ESP32 físico
/// disponível para testes. Gera leituras plausíveis de temperatura, umidade
/// e pressão a cada 10 segundos (mesmo intervalo padrão do firmware descrito
/// na seção 4.2 do TCC), com um passeio aleatório suave e picos ocasionais
/// fora da faixa configurada para demonstrar o sistema de alertas.
class MockSensorDataSource implements SensorDataSource {
  final _connectionStatusController =
      StreamController<ConnectionStatus>.broadcast();
  final _scanResultsController =
      StreamController<List<BleDeviceInfo>>.broadcast();
  final _readingsController = StreamController<SensorReading>.broadcast();

  Timer? _scanTimer;
  Timer? _readingTimer;
  final Random _random = Random();

  double _temperature = 26.0;
  double _humidity = 65.0;
  double _pressure = 1013.0;
  int _tick = 0;

  static const _mockDevice = BleDeviceInfo(
    id: 'MOCK-ESP32-01',
    name: 'Estufa-Sensor-01 (Simulado)',
    rssi: -52,
    isCompatible: true,
  );

  @override
  String? get connectedDeviceName => 'Estufa-Sensor-01 (Simulado)';

  @override
  Stream<ConnectionStatus> get connectionStatus =>
      _connectionStatusController.stream;

  @override
  Stream<List<BleDeviceInfo>> get scanResults => _scanResultsController.stream;

  @override
  Stream<SensorReading> get readings => _readingsController.stream;

  @override
  Future<void> startScan() async {
    _connectionStatusController.add(ConnectionStatus.scanning);
    _scanResultsController.add(const []);
    _scanTimer?.cancel();
    _scanTimer = Timer(const Duration(milliseconds: 900), () {
      _scanResultsController.add(const [_mockDevice]);
    });
  }

  @override
  Future<void> stopScan() async {
    _scanTimer?.cancel();
    _connectionStatusController.add(ConnectionStatus.disconnected);
  }

  @override
  Future<void> connect(String deviceId) async {
    _scanTimer?.cancel();
    _connectionStatusController.add(ConnectionStatus.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _connectionStatusController.add(ConnectionStatus.connected);

    _tick = 0;
    _readingTimer?.cancel();
    _emitReading();
    _readingTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _emitReading(),
    );
  }

  void _emitReading() {
    _tick++;
    _temperature += (_random.nextDouble() - 0.5) * 0.8;
    _humidity += (_random.nextDouble() - 0.5) * 2.0;
    _pressure += (_random.nextDouble() - 0.5) * 0.6;

    // A cada ~9 ciclos, força uma variação brusca de temperatura para
    // demonstrar o disparo do sistema de alertas (evento simulado de queda
    // ou pico térmico, conforme cenário descrito na seção 2.2 do TCC).
    if (_tick % 9 == 0) {
      _temperature += _random.nextBool() ? 9.0 : -9.0;
    }

    _temperature = _temperature.clamp(5.0, 45.0);
    _humidity = _humidity.clamp(20.0, 100.0);
    _pressure = _pressure.clamp(970.0, 1050.0);

    _readingsController.add(SensorReading(
      temperature: double.parse(_temperature.toStringAsFixed(2)),
      humidity: double.parse(_humidity.toStringAsFixed(2)),
      pressure: double.parse(_pressure.toStringAsFixed(2)),
      timestamp: DateTime.now(),
    ));
  }

  @override
  Future<void> disconnect() async {
    _readingTimer?.cancel();
    _connectionStatusController.add(ConnectionStatus.disconnected);
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _readingTimer?.cancel();
    _connectionStatusController.close();
    _scanResultsController.close();
    _readingsController.close();
  }
}
