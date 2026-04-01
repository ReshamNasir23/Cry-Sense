import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';

abstract class TipsLocalDataSource {
  Future<List<ParentingTip>> fetchTips();
}

class TipsLocalDataSourceImpl implements TipsLocalDataSource {
  @override
  Future<List<ParentingTip>> fetchTips() async {
    return const [
      ParentingTip(id: '1', title: 'Hunger cues', content: 'Watch for rooting, hand sucking, and short fussing sounds.'),
      ParentingTip(id: '2', title: 'Sleep routine', content: 'Keep lights low and maintain a repetitive bedtime rhythm.'),
      ParentingTip(id: '3', title: 'Pain checks', content: 'Inspect diaper rash, gas signs, and unusual body temperature.'),
      ParentingTip(id: '4', title: 'Discomfort relief', content: 'Adjust room temperature, clothing layers, and diaper dryness.'),
    ];
  }
}
