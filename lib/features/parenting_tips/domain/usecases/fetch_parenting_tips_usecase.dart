import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/domain/repositories/parenting_tips_repository.dart';

class FetchParentingTipsUseCase {
  const FetchParentingTipsUseCase(this._repository);

  final ParentingTipsRepository _repository;

  Future<List<ParentingTip>> call() => _repository.fetchTips();
}
