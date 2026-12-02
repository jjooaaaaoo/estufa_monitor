import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/alert_thresholds.dart';

/// Dispara a notificação sonora e visual descrita no fluxo de operação do
/// sistema (seção 4.4, item 7 do TCC): "Caso um limiar seja ultrapassado, o
/// aplicativo dispara uma notificação sonora e visual para o produtor."
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _channel = AndroidNotificationChannel(
    'estufa_alerts',
    'Alertas de microclima',
    description:
        'Notificações disparadas quando temperatura, umidade ou pressão '
        'saem da faixa configurada para a estufa.',
    importance: Importance.high,
    playSound: true,
  );

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> showAlert(List<ThresholdViolation> violations) async {
    if (violations.isEmpty) return;

    final title = violations.length == 1
        ? 'Alerta na estufa: ${violations.first.variable.label}'
        : 'Alerta na estufa: ${violations.length} variáveis fora da faixa';
    final body = violations.map((v) => v.description).join('\n');

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }
}
