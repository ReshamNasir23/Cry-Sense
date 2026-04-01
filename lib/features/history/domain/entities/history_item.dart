import 'package:equatable/equatable.dart';

class HistoryItem extends Equatable {
  const HistoryItem({
    required this.id,
    required this.category,
    required this.confidence,
    required this.date,
    required this.audioPath,
  });

  final String id;
  final String category;
  final double confidence;
  final DateTime date;
  final String audioPath;

  @override
  List<Object?> get props => [id, category, confidence, date, audioPath];
}
