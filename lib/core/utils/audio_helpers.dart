import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AudioHelpers {
  const AudioHelpers._();

  static Future<String> generateRecordingPath() async {
    final appDir = await getApplicationDocumentsDirectory();
    final recordingsDir = Directory('${appDir.path}/recordings');
    if (!recordingsDir.existsSync()) {
      recordingsDir.createSync(recursive: true);
    }
    final id = const Uuid().v4();
    return '${recordingsDir.path}/cry_$id.wav';
  }
}
