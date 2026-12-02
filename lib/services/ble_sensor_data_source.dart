import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../core/ble/ble_uuids.dart';
import '../models/ble_device.dart';
import '../models/connection_status.dart';
import '../models/sensor_reading.dart';
import 'sensor_data_source.dart';

/// Implementação real do cliente GATT BLE, usando o pacote flutter_blue_plus.
///
/// Segue o fluxo descrito na seção 4.4 do TCC: escaneamento -> conexão ->
/// descoberta de serviços -> inscrição em notificações das características
/// de temperatura, umidade e pressão do Environmental Sensing Service.
class BleSensorDataSource implements SensorDataSource {
  final _connectionStatusController =
      StreamController<ConnectionStatus>.broadcast();
  final _scanResultsController =
      StreamController<List<BleDeviceInfo>>.broadcast();
  final _readingsController = StreamController<SensorReading>.broadcast();

  BluetoothDevice? _device;
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<BluetoothConnectionState>? _connectionSub;
  final List<StreamSubscription<List<int>>> _notifySubs = [];

  double? _lastTemperature;
  double? _lastHumidity;
  double? _lastPressure;

  String? _connectedDeviceName;

  @override
  String? get connectedDeviceName => _connectedDeviceName;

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
    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();

    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      final devices = results.map((r) {
        final advertisedName = r.advertisementData.advName;
        final platformName = r.device.platformName;
        final name = advertisedName.isNotEmpty
            ? advertisedName
            : (platformName.isNotEmpty
                ? platformName
                : 'Dispositivo desconhecido');
        final isCompatible = r.advertisementData.serviceUuids.any(
          (g) => g.str.toLowerCase() ==
              BleUuids.environmentalSensingService.toLowerCase(),
        );
        return BleDeviceInfo(
          id: r.device.remoteId.str,
          name: name,
          rssi: r.rssi,
          isCompatible: isCompatible,
        );
      }).toList()
        ..sort((a, b) {
          if (a.isCompatible != b.isCompatible) {
            return a.isCompatible ? -1 : 1;
          }
          return b.rssi.compareTo(a.rssi);
        });
      _scanResultsController.add(devices);
    }, onError: (Object e) {
      _connectionStatusController.add(ConnectionStatus.error);
    });

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 15),
    );
  }

  @override
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();
    _scanSub = null;
    if (_device == null) {
      _connectionStatusController.add(ConnectionStatus.disconnected);
    }
  }

  @override
  Future<void> connect(String deviceId) async {
    await stopScan();
    _connectionStatusController.add(ConnectionStatus.connecting);
    try {
      final device = BluetoothDevice.fromId(deviceId);
      _device = device;

      _connectionSub = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _connectionStatusController.add(ConnectionStatus.disconnected);
          _cleanupAfterDisconnect();
        }
      });

      await device.connect(timeout: const Duration(seconds: 15));
      _connectedDeviceName =
          device.platformName.isNotEmpty ? device.platformName : deviceId;

      final services = await device.discoverServices();

      BluetoothService? essService;
      for (final service in services) {
        if (service.uuid.str.toLowerCase() ==
            BleUuids.environmentalSensingService) {
          essService = service;
          break;
        }
      }

      if (essService == null) {
        throw StateError(
          'O dispositivo conectado não expõe o serviço Environmental '
          'Sensing (0x181A). Verifique o firmware do ESP32.',
        );
      }

      for (final characteristic in essService.characteristics) {
        final uuid = characteristic.uuid.str.toLowerCase();
        final isRelevant = uuid == BleUuids.temperatureCharacteristic ||
            uuid == BleUuids.humidityCharacteristic ||
            uuid == BleUuids.pressureCharacteristic;
        if (!isRelevant) continue;

        await characteristic.setNotifyValue(true);
        final sub = characteristic.lastValueStream.listen(
          (value) => _handleCharacteristicValue(uuid, value),
        );
        _notifySubs.add(sub);
      }

      _connectionStatusController.add(ConnectionStatus.connected);
    } catch (e) {
      _connectionStatusController.add(ConnectionStatus.error);
      await disconnect();
      rethrow;
    }
  }

  void _handleCharacteristicValue(String uuid, List<int> value) {
    if (value.isEmpty) return;
    if (uuid == BleUuids.temperatureCharacteristic) {
      _lastTemperature = EssCodec.decodeTemperature(value);
    } else if (uuid == BleUuids.humidityCharacteristic) {
      _lastHumidity = EssCodec.decodeHumidity(value);
    } else if (uuid == BleUuids.pressureCharacteristic) {
      _lastPressure = EssCodec.decodePressure(value);
    }

    final temperature = _lastTemperature;
    final humidity = _lastHumidity;
    final pressure = _lastPressure;
    if (temperature != null && humidity != null && pressure != null) {
      _readingsController.add(SensorReading(
        temperature: temperature,
        humidity: humidity,
        pressure: pressure,
        timestamp: DateTime.now(),
      ));
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _device?.disconnect();
    } catch (_) {
      // Dispositivo já pode estar desconectado; seguimos com a limpeza.
    }
    _cleanupAfterDisconnect();
    _connectionStatusController.add(ConnectionStatus.disconnected);
  }

  void _cleanupAfterDisconnect() {
    for (final sub in _notifySubs) {
      sub.cancel();
    }
    _notifySubs.clear();
    _connectionSub?.cancel();
    _connectionSub = null;
    _device = null;
    _connectedDeviceName = null;
    _lastTemperature = null;
    _lastHumidity = null;
    _lastPressure = null;
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _cleanupAfterDisconnect();
    _connectionStatusController.close();
    _scanResultsController.close();
    _readingsController.close();
  }
}
