/// Uma leitura completa (temperatura, umidade e pressão) recebida do nó
/// sensor em um único ciclo de aquisição.
class SensorReading {
  const SensorReading({
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.timestamp,
  });

  /// Temperatura do ar, em °C.
  final double temperature;

  /// Umidade relativa do ar, em %UR.
  final double humidity;

  /// Pressão barométrica, em hPa.
  final double pressure;

  final DateTime timestamp;

  Map<String, Object?> toMap() => {
        'temperature': temperature,
        'humidity': humidity,
        'pressure': pressure,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  factory SensorReading.fromMap(Map<String, Object?> map) => SensorReading(
        temperature: (map['temperature'] as num).toDouble(),
        humidity: (map['humidity'] as num).toDouble(),
        pressure: (map['pressure'] as num).toDouble(),
        timestamp:
            DateTime.fromMillisecondsSinceEpoch(map['timestamp']! as int),
      );
}
