import 'package:cry_sense/features/history/domain/repositories/history_repository.dart';

class DeleteHistoryItemUseCase {
  const DeleteHistoryItemUseCase(this._repository);

  final HistoryRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}
