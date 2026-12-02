import 'sensor_reading.dart';

enum SensorVariable { temperature, humidity, pressure }

extension SensorVariableLabels on SensorVariable {
  String get label => switch (this) {
        SensorVariable.temperature => 'Temperatura',
        SensorVariable.humidity => 'Umidade',
        SensorVariable.pressure => 'Pressão',
      };

  String get unit => switch (this) {
        SensorVariable.temperature => '°C',
        SensorVariable.humidity => '%',
        SensorVariable.pressure => 'hPa',
      };
}

/// Representa um valor medido fora da faixa configurada para a variável,
/// usado tanto para colorir os cards de monitoramento quanto para compor a
/// mensagem da notificação de alerta (seção 4.4, item 7 do TCC).
class ThresholdViolation {
  const ThresholdViolation({
    required this.variable,
    required this.value,
    required this.min,
    required this.max,
  });

  final SensorVariable variable;
  final double value;
  final double min;
  final double max;

  String get description =>
      '${variable.label} em ${value.toStringAsFixed(1)}${variable.unit} '
      '(faixa ideal: ${min.toStringAsFixed(1)}–${max.toStringAsFixed(1)}${variable.unit})';
}

/// Limiares de alerta configuráveis pelo produtor rural, conforme requisito
/// "indicação visual de alertas para valores fora das faixas configuradas"
/// (seção 3.6 do TCC).
///
/// Os valores padrão abaixo seguem faixas típicas de conforto para
/// hortaliças em estufa e servem apenas como ponto de partida — o produtor
/// pode ajustá-los na tela de Configurações para a cultura específica.
class AlertThresholds {
  const AlertThresholds({
    required this.minTemperature,
    required this.maxTemperature,
    required this.minHumidity,
    required this.maxHumidity,
    required this.minPressure,
    required this.maxPressure,
  });

  static const AlertThresholds defaults = AlertThresholds(
    minTemperature: 15,
    maxTemperature: 35,
    minHumidity: 40,
    maxHumidity: 80,
    minPressure: 980,
    maxPressure: 1040,
  );

  final double minTemperature;
  final double maxTemperature;
  final double minHumidity;
  final double maxHumidity;
  final double minPressure;
  final double maxPressure;

  bool isTemperatureAlert(double value) =>
      value < minTemperature || value > maxTemperature;

  bool isHumidityAlert(double value) =>
      value < minHumidity || value > maxHumidity;

  bool isPressureAlert(double value) =>
      value < minPressure || value > maxPressure;

  /// Retorna a lista de variáveis que estão fora da faixa configurada para a
  /// leitura informada.
  List<ThresholdViolation> violationsFor(SensorReading reading) {
    final violations = <ThresholdViolation>[];
    if (isTemperatureAlert(reading.temperature)) {
      violations.add(ThresholdViolation(
        variable: SensorVariable.temperature,
        value: reading.temperature,
        min: minTemperature,
        max: maxTemperature,
      ));
    }
    if (isHumidityAlert(reading.humidity)) {
      violations.add(ThresholdViolation(
        variable: SensorVariable.humidity,
        value: reading.humidity,
        min: minHumidity,
        max: maxHumidity,
      ));
    }
    if (isPressureAlert(reading.pressure)) {
      violations.add(ThresholdViolation(
        variable: SensorVariable.pressure,
        value: reading.pressure,
        min: minPressure,
        max: maxPressure,
      ));
    }
    return violations;
  }

  AlertThresholds copyWith({
    double? minTemperature,
    double? maxTemperature,
    double? minHumidity,
    double? maxHumidity,
    double? minPressure,
    double? maxPressure,
  }) {
    return AlertThresholds(
      minTemperature: minTemperature ?? this.minTemperature,
      maxTemperature: maxTemperature ?? this.maxTemperature,
      minHumidity: minHumidity ?? this.minHumidity,
      maxHumidity: maxHumidity ?? this.maxHumidity,
      minPressure: minPressure ?? this.minPressure,
      maxPressure: maxPressure ?? this.maxPressure,
    );
  }

  Map<String, double> toMap() => {
        'minTemperature': minTemperature,
        'maxTemperature': maxTemperature,
        'minHumidity': minHumidity,
        'maxHumidity': maxHumidity,
        'minPressure': minPressure,
        'maxPressure': maxPressure,
      };

  factory AlertThresholds.fromMap(Map<String, double> map) => AlertThresholds(
        minTemperature: map['minTemperature'] ?? defaults.minTemperature,
        maxTemperature: map['maxTemperature'] ?? defaults.maxTemperature,
        minHumidity: map['minHumidity'] ?? defaults.minHumidity,
        maxHumidity: map['maxHumidity'] ?? defaults.maxHumidity,
        minPressure: map['minPressure'] ?? defaults.minPressure,
        maxPressure: map['maxPressure'] ?? defaults.maxPressure,
      );
}
