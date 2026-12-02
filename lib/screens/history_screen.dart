import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/alert_thresholds.dart';
import '../models/sensor_reading.dart';
import '../providers/history_provider.dart';
import '../providers/thresholds_provider.dart';

/// Tela de histórico (seção 4.3.1 do TCC): gráfico de linha por variável e
/// lista das últimas leituras, com persistência local entre sessões.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _variables = [
    SensorVariable.temperature,
    SensorVariable.humidity,
    SensorVariable.pressure,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _variables.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar histórico'),
        content: const Text(
          'Todas as leituras armazenadas localmente serão apagadas. Essa '
          'ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(historyProvider.notifier).clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final readings = ref.watch(historyProvider);
    final thresholds = ref.watch(thresholdsProvider);

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: _variables.map((v) => Tab(text: v.label)).toList(),
        ),
        Expanded(
          child: readings.isEmpty
              ? const _EmptyHistory()
              : TabBarView(
                  controller: _tabController,
                  children: _variables
                      .map((v) => _VariableHistory(
                            variable: v,
                            readings: readings,
                            thresholds: thresholds,
                          ))
                      .toList(),
                ),
        ),
        if (readings.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextButton.icon(
              onPressed: _confirmClear,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Limpar histórico'),
            ),
          ),
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.show_chart,
                size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              'Ainda não há leituras registradas.\nConecte-se ao sensor '
              'para começar a coletar o histórico.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _VariableHistory extends StatelessWidget {
  const _VariableHistory({
    required this.variable,
    required this.readings,
    required this.thresholds,
  });

  final SensorVariable variable;
  final List<SensorReading> readings;
  final AlertThresholds thresholds;

  double _valueOf(SensorReading r) => switch (variable) {
        SensorVariable.temperature => r.temperature,
        SensorVariable.humidity => r.humidity,
        SensorVariable.pressure => r.pressure,
      };

  (double, double) _rangeOf() => switch (variable) {
        SensorVariable.temperature => (
            thresholds.minTemperature,
            thresholds.maxTemperature
          ),
        SensorVariable.humidity => (
            thresholds.minHumidity,
            thresholds.maxHumidity
          ),
        SensorVariable.pressure => (
            thresholds.minPressure,
            thresholds.maxPressure
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (min, max) = _rangeOf();
    final color = Theme.of(context).colorScheme.primary;
    final timeFormat = DateFormat.Hm();

    final spots = <FlSpot>[
      for (var i = 0; i < readings.length; i++)
        FlSpot(i.toDouble(), _valueOf(readings[i])),
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 260,
            child: LineChart(
              LineChartData(
                minY: min - (max - min) * 0.15,
                maxY: max + (max - min) * 0.15,
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  topTitles:
                      const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: (readings.length / 4).clamp(1, double.infinity),
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= readings.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            timeFormat.format(readings[index].timestamp),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(horizontalLines: [
                  HorizontalLine(
                    y: min,
                    color: Colors.orange,
                    strokeWidth: 1,
                    dashArray: [6, 4],
                  ),
                  HorizontalLine(
                    y: max,
                    color: Colors.orange,
                    strokeWidth: 1,
                    dashArray: [6, 4],
                  ),
                ]),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Últimas leituras',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: readings.length,
              itemBuilder: (context, index) {
                final reading = readings[index];
                final value = _valueOf(reading);
                final isAlert = value < min || value > max;
                return ListTile(
                  dense: true,
                  title: Text(
                    '${value.toStringAsFixed(1)} ${variable.unit}',
                    style: TextStyle(
                      color: isAlert
                          ? Theme.of(context).colorScheme.error
                          : null,
                      fontWeight: isAlert ? FontWeight.bold : null,
                    ),
                  ),
                  trailing: Text(
                    DateFormat('dd/MM HH:mm:ss').format(reading.timestamp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
