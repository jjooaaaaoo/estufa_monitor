import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants.dart';
import 'core/theme/app_theme.dart';
import 'models/connection_status.dart';
import 'providers/connection_provider.dart';
import 'screens/root_shell.dart';
import 'screens/scan_screen.dart';

class EstufaMonitorApp extends StatelessWidget {
  const EstufaMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const _AppRoot(),
    );
  }
}

/// Alterna entre a tela de escaneamento e o shell principal (Monitor /
/// Histórico / Configurações) conforme o status da conexão BLE.
class _AppRoot extends ConsumerWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      connectionProvider.select((s) => s.status),
    );
    return status == ConnectionStatus.connected
        ? const RootShell()
        : const ScanScreen();
  }
}
