import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/alert_thresholds.dart';
import '../providers/live_reading_provider.dart';
import '../providers/thresholds_provider.dart';
import '../widgets/sensor_card.dart';

/// Tela de monitoramento em tempo real (seção 4.3.1 do TCC): exibe os
/// valores atuais de temperatura, umidade e pressão em cards, atualizados a
/// cada notificação recebida via BLE, com indicação visual de alerta.
class MonitorScreen extends ConsumerWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(liveReadingProvider);
    final thresholds = ref.watch(thresholdsProvider);

    if (reading == null) {
      return const _WaitingForFirstReading();
    }

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Atualizado em ${_formatTime(reading.timestamp)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          SensorCard(
            icon: SensorVisuals.temperature,
            label: 'Temperatura',
            value: reading.temperature.toStringAsFixed(1),
            unit: '°C',
            isAlert: thresholds.isTemperatureAlert(reading.temperature),
            rangeLabel: 'Faixa ideal: '
                '${thresholds.minTemperature.toStringAsFixed(0)}–'
                '${thresholds.maxTemperature.toStringAsFixed(0)} °C',
          ),
          SensorCard(
            icon: SensorVisuals.humidity,
            label: 'Umidade relativa',
            value: reading.humidity.toStringAsFixed(1),
            unit: '%',
            isAlert: thresholds.isHumidityAlert(reading.humidity),
            rangeLabel: 'Faixa ideal: '
                '${thresholds.minHumidity.toStringAsFixed(0)}–'
                '${thresholds.maxHumidity.toStringAsFixed(0)} %',
          ),
          SensorCard(
            icon: SensorVisuals.pressure,
            label: 'Pressão atmosférica',
            value: reading.pressure.toStringAsFixed(1),
            unit: 'hPa',
            isAlert: thresholds.isPressureAlert(reading.pressure),
            rangeLabel: 'Faixa ideal: '
                '${thresholds.minPressure.toStringAsFixed(0)}–'
                '${thresholds.maxPressure.toStringAsFixed(0)} hPa',
          ),
          const SizedBox(height: 8),
          _AlertSummary(violations: thresholds.violationsFor(reading)),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final s = time.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _WaitingForFirstReading extends StatelessWidget {
  const _WaitingForFirstReading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Aguardando a primeira leitura do sensor…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AlertSummary extends StatelessWidget {
  const _AlertSummary({required this.violations});

  final List<ThresholdViolation> violations;

  @override
  Widget build(BuildContext context) {
    if (violations.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.notifications_active_outlined,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                violations.map((v) => v.description).join('\n'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
