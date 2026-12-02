import 'package:flutter_test/flutter_test.dart';

import 'package:estufa_monitor/models/alert_thresholds.dart';
import 'package:estufa_monitor/models/sensor_reading.dart';

void main() {
  const t = AlertThresholds.defaults;

  test('leitura dentro da faixa não gera alertas', () {
    final r = SensorReading(
      temperature: 25,
      humidity: 60,
      pressure: 1013,
      timestamp: DateTime(2026),
    );
    expect(t.violationsFor(r), isEmpty);
  });

  test('leitura fora da faixa gera alerta só para a variável violada', () {
    final r = SensorReading(
      temperature: 40,
      humidity: 60,
      pressure: 1013,
      timestamp: DateTime(2026),
    );
    final v = t.violationsFor(r);
    expect(v, hasLength(1));
    expect(v.single.variable, SensorVariable.temperature);
  });
}
