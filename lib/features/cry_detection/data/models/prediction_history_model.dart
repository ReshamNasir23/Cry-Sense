import 'dart:convert';

import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:hive/hive.dart';

class PredictionHistoryModel extends CryRecord {
  const PredictionHistoryModel({
    required super.id,
    required super.category,
    required super.confidence,
    required super.date,
    required super.audioPath,
    required super.probabilities,
  });

  factory PredictionHistoryModel.fromEntity(CryRecord record) {
    return PredictionHistoryModel(
      id: record.id,
      category: record.category,
      confidence: record.confidence,
      date: record.date,
      audioPath: record.audioPath,
      probabilities: record.probabilities,
    );
  }
}

class PredictionHistoryModelAdapter extends TypeAdapter<PredictionHistoryModel> {
  @override
  int get typeId => 1;

  @override
  PredictionHistoryModel read(BinaryReader reader) {
    final id = reader.readString();
    final category = reader.readString();
    final confidence = reader.readDouble();
    final date = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final audioPath = reader.readString();
    final probabilities = (jsonDecode(reader.readString()) as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, (value as num).toDouble()));

    return PredictionHistoryModel(
      id: id,
      category: category,
      confidence: confidence,
      date: date,
      audioPath: audioPath,
      probabilities: probabilities,
    );
  }

  @override
  void write(BinaryWriter writer, PredictionHistoryModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.category)
      ..writeDouble(obj.confidence)
      ..writeInt(obj.date.millisecondsSinceEpoch)
      ..writeString(obj.audioPath)
      ..writeString(jsonEncode(obj.probabilities));
  }
}
