import 'dart:math';

/// Service to manage and provide quick parenting tips
class QuickTipsService {
  static const List<String> _tips = [
    'Hold your baby upright for 5-10 minutes after feeding to reduce discomfort cries.',
    'Gently rock your baby side-to-side or front-to-back to soothe crying episodes.',
    'Check if your baby\'s diaper is wet or soiled - sometimes that\'s all they need.',
    'Offer a pacifier if your baby is not hungry. It can have a calming effect.',
    'Keep your baby at a comfortable room temperature. Overheating can cause discomfort.',
    'Try swaddling your baby - it provides a sense of security and comfort.',
    'White noise can help calm a crying baby by mimicking the womb environment.',
    'Make sure your baby is getting enough sleep. Overtired babies cry more frequently.',
    'Check your baby\'s temperature to rule out fever if they seem unwell.',
    'Try infant massage - gentle strokes can help soothe digestive discomfort.',
    'Skin-to-skin contact is one of the most effective ways to calm your baby.',
    'Burp your baby during and after feeding to release trapped air bubbles.',
    'Use a warm compress on your baby\'s tummy if they have gas pain.',
    'Play soft lullabies or gentle music to create a calming atmosphere.',
    'Try the 5 S\'s: Swaddle, Side-lying, Shush, Swing, Suck - classic soothing techniques.',
  ];

  static final Random _random = Random();

  /// Get a random quick tip
  /// Returns a different tip each time it\'s called
  static String getRandomTip() {
    return _tips[_random.nextInt(_tips.length)];
  }

  /// Get all available tips
  static List<String> getAllTips() {
    return List.unmodifiable(_tips);
  }

  /// Get a tip by index (useful for testing or specific requirements)
  static String getTipByIndex(int index) {
    return _tips[index % _tips.length];
  }
}
