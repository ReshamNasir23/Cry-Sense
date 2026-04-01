import 'package:cry_sense/features/parenting_tips/data/datasources/tips_local_datasource.dart';
import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/domain/repositories/parenting_tips_repository.dart';

class ParentingTipsRepositoryImpl implements ParentingTipsRepository {
  const ParentingTipsRepositoryImpl(this._localDataSource);

  final TipsLocalDataSource _localDataSource;

  @override
  Future<List<ParentingTip>> fetchTips() => _localDataSource.fetchTips();
}
