import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reading_repository.dart';
import '../models/sensor_reading.dart';
import '../services/sensor_data_source.dart';
import 'data_source_provider.dart';
import 'repository_providers.dart';

/// Mantém em memória a lista de leituras recentes para exibição no gráfico
/// de histórico (seção 4.3.1 do TCC), carregando o histórico persistido ao
/// iniciar e acompanhando novas leituras em tempo real enquanto conectado.
///
/// O histórico persiste entre sessões porque é lido do banco local
/// ([ReadingRepository]) — a lista em memória aqui é apenas uma otimização
/// para não reconsultar o banco a cada leitura.
class HistoryController extends StateNotifier<List<SensorReading>> {
  HistoryController({
    required ReadingRepository readingRepository,
    required SensorDataSource dataSource,
    this.maxPoints = 200,
  })  : _readingRepository = readingRepository,
        _dataSource = dataSource,
        super(const []) {
    _loadInitial();
    _sub = _dataSource.readings.listen((reading) {
      final updated = [...state, reading];
      state = updated.length > maxPoints
          ? updated.sublist(updated.length - maxPoints)
          : updated;
    });
  }

  final ReadingRepository _readingRepository;
  final SensorDataSource _dataSource;
  final int maxPoints;
  late final StreamSubscription<SensorReading> _sub;

  Future<void> _loadInitial() async {
    state = await _readingRepository.getRecent(limit: maxPoints);
  }

  Future<void> clearHistory() async {
    await _readingRepository.clearAll();
    state = const [];
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final historyProvider =
    StateNotifierProvider<HistoryController, List<SensorReading>>((ref) {
  return HistoryController(
    readingRepository: ref.watch(readingRepositoryProvider),
    dataSource: ref.watch(dataSourceProvider),
  );
});
