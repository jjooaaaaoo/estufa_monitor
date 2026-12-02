import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_mode.dart';
import '../models/ble_device.dart';
import '../models/connection_status.dart';
import '../providers/connection_provider.dart';
import '../providers/repository_providers.dart';
import '../providers/settings_provider.dart';
import '../widgets/rssi_indicator.dart';
import 'settings_screen.dart' show SettingsPage;

/// Tela inicial: escaneamento e seleção do nó sensor BLE (seção 4.3.1 do
/// TCC — "Escaneamento e Conexão BLE").
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  bool _requestedPermissions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startFlow());
  }

  Future<void> _startFlow() async {
    final mode = ref.read(appModeProvider);
    if (mode == AppMode.real && !_requestedPermissions) {
      _requestedPermissions = true;
      final permissionService = ref.read(permissionServiceProvider);
      final granted = await permissionService.requestBlePermissions();
      if (!mounted) return;
      if (!granted) {
        _showPermissionDeniedDialog();
        return;
      }
    }
    if (!mounted) return;
    ref.read(connectionProvider.notifier).startScan();
  }

  void _showPermissionDeniedDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissões necessárias'),
        content: const Text(
          'Para escanear dispositivos Bluetooth, o app precisa das '
          'permissões de Bluetooth (e de localização em versões mais '
          'antigas do Android). Conceda as permissões nas configurações do '
          'sistema para continuar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(permissionServiceProvider).openSettings();
            },
            child: const Text('Abrir configurações'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);
    final mode = ref.watch(appModeProvider);

    ref.listen(connectionProvider, (previous, next) {
      if (next.status == ConnectionStatus.error &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao conectar: ${next.errorMessage}')),
        );
      }
    });

    final isScanning = connectionState.status == ConnectionStatus.scanning;
    final isConnecting = connectionState.status == ConnectionStatus.connecting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispositivos próximos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configurações',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _ModeBanner(mode: mode),
          if (isScanning) const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: connectionState.scanResults.isEmpty
                ? _EmptyScanState(isScanning: isScanning)
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: connectionState.scanResults.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final device = connectionState.scanResults[index];
                      return _DeviceTile(
                        device: device,
                        enabled: !isConnecting,
                        onTap: () => ref
                            .read(connectionProvider.notifier)
                            .connect(device.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isConnecting
            ? null
            : () => isScanning
                ? ref.read(connectionProvider.notifier).stopScan()
                : ref.read(connectionProvider.notifier).startScan(),
        icon: Icon(isScanning ? Icons.stop : Icons.search),
        label: Text(isScanning ? 'Parar' : 'Escanear'),
      ),
    );
  }
}

class _ModeBanner extends ConsumerWidget {
  const _ModeBanner({required this.mode});

  final AppMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = mode == AppMode.mock
        ? Theme.of(context).colorScheme.tertiaryContainer
        : Theme.of(context).colorScheme.secondaryContainer;
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            mode == AppMode.mock ? Icons.science_outlined : Icons.bluetooth,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              mode == AppMode.mock
                  ? 'Modo simulado ativo — as leituras são geradas pelo app.'
                  : 'Modo BLE real ativo — buscando o ESP32 da estufa.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyScanState extends StatelessWidget {
  const _EmptyScanState({required this.isScanning});

  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bluetooth_searching,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              isScanning
                  ? 'Procurando dispositivos…'
                  : 'Nenhum dispositivo encontrado ainda.\nToque em '
                      '"Escanear" para procurar o sensor da estufa.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.enabled,
    required this.onTap,
  });

  final BleDeviceInfo device;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        enabled: enabled,
        leading: CircleAvatar(
          backgroundColor: device.isCompatible
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Icon(Icons.sensors),
        ),
        title: Text(device.name),
        subtitle: Text(
          device.isCompatible
              ? 'Compatível • ${device.id}'
              : device.id,
        ),
        trailing: RssiIndicator(rssi: device.rssi),
        onTap: onTap,
      ),
    );
  }
}
