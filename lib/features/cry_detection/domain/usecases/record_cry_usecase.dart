import 'package:cry_sense/core/services/audio_service.dart';

class RecordCryUseCase {
  const RecordCryUseCase(this._audioService);

  final AudioService _audioService;

  Future<String> start() {
    return _audioService.startRecording();
  }

  Future<String?> stop() {
    return _audioService.stopRecording();
  }

  Stream<double> decibelStream() {
    return _audioService.decibelStream();
  }
}
