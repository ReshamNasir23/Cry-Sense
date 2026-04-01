import 'package:equatable/equatable.dart';

class CryRecord extends Equatable {
  const CryRecord({
    required this.id,
    required this.category,
    required this.confidence,
    required this.date,
    required this.audioPath,
    required this.probabilities,
  });

  final String id;
  final String category;
  final double confidence;
  final DateTime date;
  final String audioPath;
  final Map<String, double> probabilities;

  @override
  List<Object?> get props => [id, category, confidence, date, audioPath, probabilities];
}
