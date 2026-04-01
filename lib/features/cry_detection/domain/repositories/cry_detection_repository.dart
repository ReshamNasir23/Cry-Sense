import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';
import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';

abstract class CryDetectionRepository {
  Future<CryPrediction> predictCry(String audioPath);
  Future<void> saveHistory(CryRecord record);
  Future<List<CryRecord>> fetchHistory();
}
