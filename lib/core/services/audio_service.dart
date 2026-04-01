abstract class AudioService {
  Future<String> startRecording();
  Future<String?> stopRecording();
  Stream<double> decibelStream();
  Future<void> dispose();
}
