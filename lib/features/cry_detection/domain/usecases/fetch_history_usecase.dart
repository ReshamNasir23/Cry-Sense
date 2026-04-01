import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:cry_sense/features/cry_detection/domain/repositories/cry_detection_repository.dart';

class FetchHistoryUseCase {
  const FetchHistoryUseCase(this._repository);

  final CryDetectionRepository _repository;

  Future<List<CryRecord>> call() {
    return _repository.fetchHistory();
  }
}
