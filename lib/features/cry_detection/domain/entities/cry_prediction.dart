import 'package:equatable/equatable.dart';

class CryPrediction extends Equatable {
  const CryPrediction({
    required this.category,
    required this.confidence,
    required this.probabilities,
    required this.suggestion,
  });

  final String category;
  final double confidence;
  final Map<String, double> probabilities;
  final String suggestion;

  @override
  List<Object?> get props => [category, confidence, probabilities, suggestion];
}
