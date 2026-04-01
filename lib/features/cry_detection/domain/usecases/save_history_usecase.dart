import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:cry_sense/features/cry_detection/domain/repositories/cry_detection_repository.dart';

class SaveHistoryUseCase {
  const SaveHistoryUseCase(this._repository);

  final CryDetectionRepository _repository;

  Future<void> call(CryRecord record) {
    return _repository.saveHistory(record);
  }
}
