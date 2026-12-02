import 'package:flutter/material.dart';

import '../models/connection_status.dart';

class ConnectionStatusBadge extends StatelessWidget {
  const ConnectionStatusBadge({super.key, required this.status});

  final ConnectionStatus status;

  (Color, String) _visuals() {
    switch (status) {
      case ConnectionStatus.connected:
        return (Colors.green, 'Conectado');
      case ConnectionStatus.connecting:
        return (Colors.amber, 'Conectando…');
      case ConnectionStatus.scanning:
        return (Colors.blue, 'Escaneando…');
      case ConnectionStatus.error:
        return (Colors.red, 'Erro de conexão');
      case ConnectionStatus.disconnected:
        return (Colors.grey, 'Desconectado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (color, label) = _visuals();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
