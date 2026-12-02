import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/reading_repository.dart';
import '../models/sensor_reading.dart';
import '../services/notification_service.dart';
import '../services/sensor_data_source.dart';
import 'data_source_provider.dart';
import 'repository_providers.dart';
import 'thresholds_provider.dart';

/// Mantém a última leitura recebida do sensor e, a cada nova leitura:
/// (1) persiste no histórico local e (2) verifica os limiares configurados,
/// disparando uma notificação de alerta quando necessário (com um intervalo
/// mínimo entre notificações para evitar spam).
class LiveReadingController extends StateNotifier<SensorReading?> {
  LiveReadingController({
    required Ref ref,
    required SensorDataSource dataSource,
    required ReadingRepository readingRepository,
    required NotificationService notificationService,
  })  : _ref = ref,
        _dataSource = dataSource,
        _readingRepository = readingRepository,
        _notificationService = notificationService,
        super(null) {
    _sub = _dataSource.readings.listen(_onReading);
  }

  final Ref _ref;
  final SensorDataSource _dataSource;
  final ReadingRepository _readingRepository;
  final NotificationService _notificationService;
  late final StreamSubscription<SensorReading> _sub;
  DateTime? _lastAlertAt;

  void _onReading(SensorReading reading) {
    state = reading;
    unawaited(_readingRepository.insert(reading));

    final thresholds = _ref.read(thresholdsProvider);
    final violations = thresholds.violationsFor(reading);
    if (violations.isEmpty) return;

    final now = DateTime.now();
    final shouldNotify = _lastAlertAt == null ||
        now.difference(_lastAlertAt!) > AppConstants.alertCooldown;
    if (shouldNotify) {
      _lastAlertAt = now;
      unawaited(_notificationService.showAlert(violations));
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final liveReadingProvider =
    StateNotifierProvider<LiveReadingController, SensorReading?>((ref) {
  return LiveReadingController(
    ref: ref,
    dataSource: ref.watch(dataSourceProvider),
    readingRepository: ref.watch(readingRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});
