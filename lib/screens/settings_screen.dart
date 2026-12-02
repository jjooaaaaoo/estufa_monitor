import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_thresholds.dart';
import '../models/app_mode.dart';
import '../models/connection_status.dart';
import '../providers/connection_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/thresholds_provider.dart';
import '../widgets/threshold_field.dart';

/// Página completa de configurações (com Scaffold/AppBar próprios), usada
/// quando acessada antes da conexão, a partir da tela de escaneamento.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: const SettingsScreen(),
    );
  }
}

/// Conteúdo de configurações: modo de operação (simulado / BLE real) e
/// limiares de alerta editáveis pelo produtor (seção 3.6 do TCC). Não possui
/// Scaffold/AppBar próprios pois também é usado como aba dentro do
/// [RootShell] — quando acessado isoladamente, use [SettingsPage].
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _minTemp;
  late TextEditingController _maxTemp;
  late TextEditingController _minHumidity;
  late TextEditingController _maxHumidity;
  late TextEditingController _minPressure;
  late TextEditingController _maxPressure;

  @override
  void initState() {
    super.initState();
    final thresholds = ref.read(thresholdsProvider);
    _minTemp = TextEditingController(text: _fmt(thresholds.minTemperature));
    _maxTemp = TextEditingController(text: _fmt(thresholds.maxTemperature));
    _minHumidity = TextEditingController(text: _fmt(thresholds.minHumidity));
    _maxHumidity = TextEditingController(text: _fmt(thresholds.maxHumidity));
    _minPressure = TextEditingController(text: _fmt(thresholds.minPressure));
    _maxPressure = TextEditingController(text: _fmt(thresholds.maxPressure));
  }

  String _fmt(double v) => v.toStringAsFixed(1);

  double _parse(TextEditingController c) =>
      double.parse(c.text.replaceAll(',', '.'));

  @override
  void dispose() {
    _minTemp.dispose();
    _maxTemp.dispose();
    _minHumidity.dispose();
    _maxHumidity.dispose();
    _minPressure.dispose();
    _maxPressure.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final thresholds = AlertThresholds(
      minTemperature: _parse(_minTemp),
      maxTemperature: _parse(_maxTemp),
      minHumidity: _parse(_minHumidity),
      maxHumidity: _parse(_maxHumidity),
      minPressure: _parse(_minPressure),
      maxPressure: _parse(_maxPressure),
    );
    await ref.read(thresholdsProvider.notifier).update(thresholds);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Limiares de alerta salvos.')),
    );
  }

  Future<void> _restoreDefaults() async {
    await ref.read(thresholdsProvider.notifier).restoreDefaults();
    final thresholds = AlertThresholds.defaults;
    setState(() {
      _minTemp.text = _fmt(thresholds.minTemperature);
      _maxTemp.text = _fmt(thresholds.maxTemperature);
      _minHumidity.text = _fmt(thresholds.minHumidity);
      _maxHumidity.text = _fmt(thresholds.maxHumidity);
      _minPressure.text = _fmt(thresholds.minPressure);
      _maxPressure.text = _fmt(thresholds.maxPressure);
    });
  }

  Future<void> _changeMode(AppMode mode) async {
    final connectionStatus = ref.read(connectionProvider).status;
    if (connectionStatus == ConnectionStatus.connected) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Trocar modo de operação'),
          content: const Text(
            'Você está conectado a um dispositivo. Trocar o modo vai '
            'desconectar a sessão atual. Deseja continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Trocar'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await ref.read(connectionProvider.notifier).disconnect();
    }
    await ref.read(appModeProvider.notifier).setMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appModeProvider);

    return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Modo de operação', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...AppMode.values.map(
            (m) => RadioListTile<AppMode>(
              value: m,
              groupValue: mode,
              onChanged: (v) => v == null ? null : _changeMode(v),
              title: Text(m.label),
              subtitle: Text(m.description),
            ),
          ),
          const Divider(height: 32),
          Text('Limiares de alerta',
              style: Theme.of(context).textTheme.titleMedium),
          Text(
            'Valores fora dessas faixas disparam destaque visual nos cards '
            'e uma notificação para o produtor.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Form(
            key: _formKey,
            child: Column(
              children: [
                ThresholdField(
                  label: 'Temperatura',
                  unit: '°C',
                  minController: _minTemp,
                  maxController: _maxTemp,
                ),
                ThresholdField(
                  label: 'Umidade relativa',
                  unit: '%',
                  minController: _minHumidity,
                  maxController: _maxHumidity,
                ),
                ThresholdField(
                  label: 'Pressão atmosférica',
                  unit: 'hPa',
                  minController: _minPressure,
                  maxController: _maxPressure,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _restoreDefaults,
                  child: const Text('Restaurar padrões'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('Sobre', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'EstufaMonitor é o aplicativo cliente do TCC "Sistema de '
            'Monitoramento de Microclima em Estufas Agrícolas via Bluetooth '
            'Low Energy com Integração ESP32 e Dispositivos Móveis". Ele '
            'atua como central BLE, conectando-se a um nó sensor ESP32 + '
            'BME280 via perfil GATT (Environmental Sensing Service), sem '
            'depender de Wi-Fi, redes 4G ou gateways externos.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
  }
}
