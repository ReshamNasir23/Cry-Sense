import 'package:cry_sense/features/cry_detection/data/datasources/cry_history_local_datasource.dart';
import 'package:cry_sense/features/cry_detection/data/datasources/local_ai_datasource.dart';
import 'package:cry_sense/features/cry_detection/data/models/prediction_history_model.dart';
import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';
import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:cry_sense/features/cry_detection/domain/repositories/cry_detection_repository.dart';

class CryDetectionRepositoryImpl implements CryDetectionRepository {
  const CryDetectionRepositoryImpl(this._aiDataSource, this._historyDataSource);

  final LocalAiDataSource _aiDataSource;
  final CryHistoryLocalDataSource _historyDataSource;

  @override
  Future<List<CryRecord>> fetchHistory() {
    return _historyDataSource.fetchHistory();
  }

  @override
  Future<CryPrediction> predictCry(
    String audioPath, {
    int? ageMonths,
    double? weightKg,
  }) {
    return _aiDataSource.predictFromAudio(
      audioPath,
      ageMonths: ageMonths,
      weightKg: weightKg,
    );
  }

  @override
  Future<void> saveHistory(CryRecord record) {
    return _historyDataSource.saveHistory(PredictionHistoryModel.fromEntity(record));
  }
}
