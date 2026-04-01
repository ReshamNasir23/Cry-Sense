import 'package:cry_sense/features/history/data/datasources/history_local_datasource.dart';
import 'package:cry_sense/features/history/domain/entities/history_item.dart';
import 'package:cry_sense/features/history/domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._localDataSource);

  final HistoryLocalDataSource _localDataSource;

  @override
  Future<void> delete(String id) => _localDataSource.delete(id);

  @override
  Future<List<HistoryItem>> fetch() async {
    final models = await _localDataSource.fetch();
    return models
        .map(
          (e) => HistoryItem(
            id: e.id,
            category: e.category,
            confidence: e.confidence,
            date: e.date,
            audioPath: e.audioPath,
          ),
        )
        .toList(growable: false);
  }
}
