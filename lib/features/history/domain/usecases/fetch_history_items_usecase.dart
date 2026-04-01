import 'package:cry_sense/features/history/domain/entities/history_item.dart';
import 'package:cry_sense/features/history/domain/repositories/history_repository.dart';

class FetchHistoryItemsUseCase {
  const FetchHistoryItemsUseCase(this._repository);

  final HistoryRepository _repository;

  Future<List<HistoryItem>> call() => _repository.fetch();
}
