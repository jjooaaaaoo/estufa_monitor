import 'package:permission_handler/permission_handler.dart';

/// Centraliza a solicitação das permissões necessárias para escanear e
/// conectar via BLE no Android.
///
/// No Android 12+ (API 31+), o escaneamento BLE exige as permissões
/// `BLUETOOTH_SCAN` e `BLUETOOTH_CONNECT` em tempo de execução. Como o app
/// não usa o resultado do escaneamento para inferir localização do usuário,
/// a permissão é declarada no manifest com `neverForLocation`, dispensando
/// `ACCESS_FINE_LOCATION` nesses dispositivos. Em versões anteriores ao
/// Android 12, a localização ainda é exigida pelo sistema para o
/// escaneamento BLE, por isso é solicitada como fallback.
class PermissionService {
  Future<bool> requestBlePermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final scanGranted = statuses[Permission.bluetoothScan]?.isGranted ?? true;
    final connectGranted =
        statuses[Permission.bluetoothConnect]?.isGranted ?? true;

    return scanGranted && connectGranted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> openSettings() => openAppSettings();
}
