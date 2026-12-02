import 'package:flutter/material.dart';

/// Constantes gerais do aplicativo.
class AppConstants {
  AppConstants._();

  static const String appName = 'EstufaMonitor';

  /// Espelha o intervalo padrão de aquisição definido no firmware (seção 4.2
  /// do TCC): 10 segundos entre leituras do BME280.
  static const Duration defaultAcquisitionInterval = Duration(seconds: 10);

  /// Tempo mínimo entre duas notificações de alerta consecutivas, para
  /// evitar spam de notificações quando um valor permanece fora da faixa
  /// por vários ciclos seguidos.
  static const Duration alertCooldown = Duration(minutes: 5);

  static const Duration scanTimeout = Duration(seconds: 15);
}

/// Ícones e cores associados a cada variável monitorada, reutilizados nos
/// cards de monitoramento, no histórico e nos campos de configuração.
class SensorVisuals {
  SensorVisuals._();

  static const IconData temperature = Icons.thermostat_outlined;
  static const IconData humidity = Icons.water_drop_outlined;
  static const IconData pressure = Icons.speed_outlined;
}
