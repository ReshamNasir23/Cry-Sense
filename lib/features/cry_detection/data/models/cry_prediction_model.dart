import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';

class CryPredictionModel extends CryPrediction {
  const CryPredictionModel({
    required super.category,
    required super.confidence,
    required super.probabilities,
    required super.suggestion,
  });

  factory CryPredictionModel.fromJson(Map<String, dynamic> json) {
    return CryPredictionModel(
      category: json['category'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      probabilities: (json['probabilities'] as Map<String, dynamic>)
          .map((key, value) => MapEntry(key, (value as num).toDouble())),
      suggestion: json['suggestion'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'category': category,
      'confidence': confidence,
      'probabilities': probabilities,
      'suggestion': suggestion,
    };
  }
}
