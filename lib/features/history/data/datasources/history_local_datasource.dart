import 'package:cry_sense/core/services/local_storage_service.dart';
import 'package:cry_sense/features/cry_detection/data/models/prediction_history_model.dart';

abstract class HistoryLocalDataSource {
  Future<List<PredictionHistoryModel>> fetch();
  Future<void> delete(String id);
}

class HistoryLocalDataSourceImpl implements HistoryLocalDataSource {
  const HistoryLocalDataSourceImpl(this._storageService);

  final LocalStorageService _storageService;

  @override
  Future<void> delete(String id) async {
    await _storageService.historyBox.delete(id);
  }

  @override
  Future<List<PredictionHistoryModel>> fetch() async {
    final all = _storageService.historyBox.values.toList(growable: false);
    all.sort((a, b) => b.date.compareTo(a.date));
    return all;
  }
}
