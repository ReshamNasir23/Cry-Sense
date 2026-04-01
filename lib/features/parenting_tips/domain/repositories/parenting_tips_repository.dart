import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';

abstract class ParentingTipsRepository {
  Future<List<ParentingTip>> fetchTips();
}
