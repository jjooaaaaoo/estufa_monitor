import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ble_device.dart';
import '../models/connection_status.dart';
import '../services/sensor_data_source.dart';
import 'data_source_provider.dart';

/// Estado agregado da conexão BLE: status atual, dispositivos encontrados no
/// escaneamento, dispositivo conectado e eventual mensagem de erro.
class BleConnectionState {
  const BleConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.scanResults = const [],
    this.connectedDeviceName,
    this.errorMessage,
  });

  final ConnectionStatus status;
  final List<BleDeviceInfo> scanResults;
  final String? connectedDeviceName;
  final String? errorMessage;

  BleConnectionState copyWith({
    ConnectionStatus? status,
    List<BleDeviceInfo>? scanResults,
    String? connectedDeviceName,
    bool clearConnectedDeviceName = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return BleConnectionState(
      status: status ?? this.status,
      scanResults: scanResults ?? this.scanResults,
      connectedDeviceName: clearConnectedDeviceName
          ? null
          : (connectedDeviceName ?? this.connectedDeviceName),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ConnectionController extends StateNotifier<BleConnectionState> {
  ConnectionController(this._dataSource) : super(const BleConnectionState()) {
    _statusSub = _dataSource.connectionStatus.listen((status) {
      state = state.copyWith(
        status: status,
        connectedDeviceName: status == ConnectionStatus.connected
            ? _dataSource.connectedDeviceName
            : null,
        clearConnectedDeviceName: status != ConnectionStatus.connected,
        clearErrorMessage: status != ConnectionStatus.error,
      );
    });
    _scanSub = _dataSource.scanResults.listen((devices) {
      state = state.copyWith(scanResults: devices);
    });
  }

  final SensorDataSource _dataSource;
  late final StreamSubscription<ConnectionStatus> _statusSub;
  late final StreamSubscription<List<BleDeviceInfo>> _scanSub;

  Future<void> startScan() => _dataSource.startScan();

  Future<void> stopScan() => _dataSource.stopScan();

  Future<void> connect(String deviceId) async {
    try {
      await _dataSource.connect(deviceId);
    } catch (e) {
      state = state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> disconnect() => _dataSource.disconnect();

  @override
  void dispose() {
    _statusSub.cancel();
    _scanSub.cancel();
    super.dispose();
  }
}

final connectionProvider =
    StateNotifierProvider<ConnectionController, BleConnectionState>((ref) {
  final dataSource = ref.watch(dataSourceProvider);
  return ConnectionController(dataSource);
});
