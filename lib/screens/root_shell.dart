import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/connection_provider.dart';
import '../widgets/connection_status_badge.dart';
import 'history_screen.dart';
import 'monitor_screen.dart';
import 'settings_screen.dart';

/// Shell exibido após a conexão ser estabelecida, com navegação por abas
/// entre Monitoramento, Histórico e Configurações (seção 4.3.2 do TCC).
class RootShell extends ConsumerStatefulWidget {
  const RootShell({super.key});

  @override
  ConsumerState<RootShell> createState() => _RootShellState();
}

class _RootShellState extends ConsumerState<RootShell> {
  int _index = 0;

  static const _titles = ['Monitoramento', 'Histórico', 'Configurações'];

  Future<void> _disconnect() async {
    await ref.read(connectionProvider.notifier).disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(connectionState.connectedDeviceName ?? _titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: ConnectionStatusBadge(status: connectionState.status),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.link_off),
            tooltip: 'Desconectar',
            onPressed: _disconnect,
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < 3; i++)
            ExcludeSemantics(
              excluding: i != _index,
              child: switch (i) {
                0 => const MonitorScreen(),
                1 => const HistoryScreen(),
                _ => const SettingsScreen(),
              },
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.thermostat_outlined),
            label: 'Monitor',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Histórico',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
