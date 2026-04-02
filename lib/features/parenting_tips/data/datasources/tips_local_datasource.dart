import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';

abstract class TipsLocalDataSource {
  Future<List<ParentingTip>> fetchTips();
}

class TipsLocalDataSourceImpl implements TipsLocalDataSource {
  @override
  Future<List<ParentingTip>> fetchTips() async {
    return const [
      ParentingTip(
        id: 'tip_1',
        title: 'Check Basic Needs First',
        content: 'Start with hunger, diaper, sleep, and room temperature before trying other soothing methods.',
      ),
      ParentingTip(
        id: 'tip_2',
        title: 'Use Skin-to-Skin Contact',
        content: 'Hold your baby against your chest to provide warmth, comfort, and a steady heartbeat rhythm.',
      ),
      ParentingTip(
        id: 'tip_3',
        title: 'Try Gentle Motion',
        content: 'Rocking, slow walking, or a stroller ride can calm babies who cry from restlessness.',
      ),
      ParentingTip(
        id: 'tip_4',
        title: 'Swaddle Safely',
        content: 'For young infants, swaddling can reduce startle reflex and help with self-soothing.',
      ),
      ParentingTip(
        id: 'tip_5',
        title: 'Add White Noise',
        content: 'Soft white noise or humming can recreate a womb-like environment and reduce fussiness.',
      ),
      ParentingTip(
        id: 'tip_6',
        title: 'Burp During and After Feeds',
        content: 'Frequent burping can lower gas discomfort that often triggers crying episodes.',
      ),
      ParentingTip(
        id: 'tip_7',
        title: 'Keep Sleep Routines Consistent',
        content: 'A predictable nap and bedtime routine helps prevent overtired crying.',
      ),
      ParentingTip(
        id: 'tip_8',
        title: 'Reduce Stimulation',
        content: 'Dim lights, reduce noise, and keep handling gentle when your baby seems overwhelmed.',
      ),
      ParentingTip(
        id: 'tip_9',
        title: 'Track Crying Patterns',
        content: 'Log feed, sleep, and crying times to identify triggers and improve daily care decisions.',
      ),
      ParentingTip(
        id: 'tip_10',
        title: 'Stay Calm and Take Short Breaks',
        content: 'If overwhelmed, place baby safely in the crib and pause briefly before returning.',
      ),
    ];
  }
}
