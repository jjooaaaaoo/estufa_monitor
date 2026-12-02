import '../models/sensor_reading.dart';
import 'database_helper.dart';

/// Acesso ao histórico de leituras persistido em SQLite.
class ReadingRepository {
  ReadingRepository(this._databaseHelper);

  final DatabaseHelper _databaseHelper;

  Future<void> insert(SensorReading reading) async {
    final db = await _databaseHelper.database;
    await db.insert('readings', reading.toMap());
  }

  /// Retorna as [limit] leituras mais recentes, em ordem cronológica
  /// crescente (mais antiga primeiro), pronta para uso em gráficos.
  Future<List<SensorReading>> getRecent({int limit = 200}) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'readings',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.reversed.map(SensorReading.fromMap).toList();
  }

  Future<void> clearAll() async {
    final db = await _databaseHelper.database;
    await db.delete('readings');
  }
}
