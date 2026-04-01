import 'package:cry_sense/core/services/local_storage_service.dart';
import 'package:cry_sense/features/cry_detection/data/models/prediction_history_model.dart';

abstract class CryHistoryLocalDataSource {
  Future<void> saveHistory(PredictionHistoryModel model);
  Future<List<PredictionHistoryModel>> fetchHistory();
}

class CryHistoryLocalDataSourceImpl implements CryHistoryLocalDataSource {
  const CryHistoryLocalDataSourceImpl(this._storageService);

  final LocalStorageService _storageService;

  @override
  Future<List<PredictionHistoryModel>> fetchHistory() async {
    final items = _storageService.historyBox.values.toList(growable: false);
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  @override
  Future<void> saveHistory(PredictionHistoryModel model) async {
    await _storageService.historyBox.put(model.id, model);
  }
}
