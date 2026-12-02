import 'package:flutter/material.dart';

/// Indicador visual (barras) da intensidade de sinal BLE (RSSI, em dBm),
/// exibido na tela de escaneamento (seção 4.3.1 do TCC: "listagem dos
/// dispositivos encontrados e indicação de intensidade de sinal").
class RssiIndicator extends StatelessWidget {
  const RssiIndicator({super.key, required this.rssi});

  final int rssi;

  /// Converte RSSI (dBm) em um número de barras de 1 a 4.
  int get _bars {
    if (rssi >= -60) return 4;
    if (rssi >= -70) return 3;
    if (rssi >= -80) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = Theme.of(context).colorScheme.primary;
    final inactiveColor = Theme.of(context).colorScheme.outlineVariant;
    final bars = _bars;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(4, (i) {
            final height = 6.0 + (i * 4);
            return Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Container(
                width: 4,
                height: height,
                decoration: BoxDecoration(
                  color: i < bars ? activeColor : inactiveColor,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 2),
        Text('$rssi dBm', style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
