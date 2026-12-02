import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Card de leitura em tempo real de uma variável (temperatura, umidade ou
/// pressão), com destaque visual quando o valor está fora da faixa
/// configurada — atende ao requisito "indicação visual de alertas para
/// valores fora das faixas configuradas" (seção 3.6 do TCC).
class SensorCard extends StatelessWidget {
  const SensorCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.isAlert,
    this.rangeLabel,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final bool isAlert;
  final String? rangeLabel;

  @override
  Widget build(BuildContext context) {
    final color = isAlert ? AppTheme.alertColor : AppTheme.okColor;

    return Card(
      color: isAlert ? color.withOpacity(0.08) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isAlert ? color : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Text(unit, style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                  if (rangeLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      rangeLabel!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            if (isAlert)
              Icon(Icons.warning_amber_rounded, color: color, size: 28),
          ],
        ),
      ),
    );
  }
}
