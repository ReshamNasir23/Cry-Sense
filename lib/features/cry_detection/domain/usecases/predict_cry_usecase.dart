import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';
import 'package:cry_sense/features/cry_detection/domain/repositories/cry_detection_repository.dart';

class PredictCryUseCase {
  const PredictCryUseCase(this._repository);

  final CryDetectionRepository _repository;

  Future<CryPrediction> call({
    required String audioPath,
    int? ageMonths,
    double? weightKg,
  }) {
    return _repository.predictCry(
      audioPath,
      ageMonths: ageMonths,
      weightKg: weightKg,
    );
  }
}
