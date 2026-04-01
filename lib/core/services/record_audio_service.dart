import 'package:cry_sense/core/errors/exceptions.dart';
import 'package:cry_sense/core/services/audio_service.dart';
import 'package:cry_sense/core/services/permission_service.dart';
import 'package:cry_sense/core/utils/audio_helpers.dart';
import 'package:record/record.dart';

class RecordAudioService implements AudioService {
  RecordAudioService(this._audioRecorder, this._permissionService);

  final AudioRecorder _audioRecorder;
  final PermissionService _permissionService;

  String? _currentPath;

  @override
  Future<String> startRecording() async {
    final hasPermission = await _permissionService.requestMicrophonePermission();
    if (!hasPermission) {
      throw const PermissionException('Microphone permission denied.');
    }

    _currentPath = await AudioHelpers.generateRecordingPath();
    await _audioRecorder.start(
      const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000),
      path: _currentPath!,
    );

    return _currentPath!;
  }

  @override
  Future<String?> stopRecording() async {
    if (!await _audioRecorder.isRecording()) {
      return _currentPath;
    }
    final path = await _audioRecorder.stop();
    return path ?? _currentPath;
  }

  @override
  Stream<double> decibelStream() {
    return _audioRecorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .map((a) => a.current);
  }

  @override
  Future<void> dispose() async {
    await _audioRecorder.dispose();
  }
}
