import 'package:cry_sense/features/history/domain/entities/history_item.dart';

abstract class HistoryRepository {
  Future<List<HistoryItem>> fetch();
  Future<void> delete(String id);
}
