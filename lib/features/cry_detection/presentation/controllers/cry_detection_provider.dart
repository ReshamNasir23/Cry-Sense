import 'dart:async';

import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';
import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/fetch_history_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/predict_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/record_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/save_history_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class CryDetectionProvider extends ChangeNotifier {
  CryDetectionProvider(
    this._recordCryUseCase,
    this._predictCryUseCase,
    this._saveHistoryUseCase,
    this._fetchHistoryUseCase,
  );

  final RecordCryUseCase _recordCryUseCase;
  final PredictCryUseCase _predictCryUseCase;
  final SaveHistoryUseCase _saveHistoryUseCase;
  final FetchHistoryUseCase _fetchHistoryUseCase;

  bool _isRecording = false;
  bool _isProcessing = false;
  int _seconds = 0;
  String? _audioPath;
  String? _error;
  CryPrediction? _prediction;
  List<CryRecord> _recent = const [];
  List<double> _waveformLevels = const [];
  Timer? _timer;
  StreamSubscription<double>? _decibelSubscription;

  bool get isRecording => _isRecording;
  bool get isProcessing => _isProcessing;
  int get seconds => _seconds;
  String? get audioPath => _audioPath;
  String? get error => _error;
  CryPrediction? get prediction => _prediction;
  List<CryRecord> get recent => _recent;
  List<double> get waveformLevels => _waveformLevels;

  Future<void> initialize() async {
    try {
      _recent = await _fetchHistoryUseCase();
      notifyListeners();
    } catch (_) {
      _error = 'Unable to load history.';
      notifyListeners();
    }
  }

  Future<void> startRecording() async {
    _error = null;
    try {
      _audioPath = await _recordCryUseCase.start();
      _isRecording = true;
      _seconds = 0;
      _waveformLevels = const [];
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _seconds += 1;
        notifyListeners();
      });
      _decibelSubscription?.cancel();
      _decibelSubscription = _recordCryUseCase.decibelStream().listen((db) {
        final normalized = ((db + 60) / 60).clamp(0, 1).toDouble();
        final next = List<double>.from(_waveformLevels)..add(normalized);
        if (next.length > 48) {
          next.removeAt(0);
        }
        _waveformLevels = next;
        notifyListeners();
      });
      notifyListeners();
    } catch (_) {
      _error = 'Recording could not start. Check microphone permission.';
      notifyListeners();
    }
  }

  Future<void> stopRecording() async {
    try {
      _audioPath = await _recordCryUseCase.stop();
    } catch (_) {
      _error = 'Recording could not be stopped safely.';
    } finally {
      _timer?.cancel();
      _decibelSubscription?.cancel();
      _isRecording = false;
      notifyListeners();
    }
  }

  Future<void> predict() async {
    if (_audioPath == null) {
      _error = 'Audio path is missing.';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      _prediction = await _predictCryUseCase(_audioPath!);
    } catch (_) {
      _error = 'Prediction failed. Please retry.';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> saveCurrentPrediction() async {
    if (_prediction == null || _audioPath == null) {
      return;
    }

    final record = CryRecord(
      id: const Uuid().v4(),
      category: _prediction!.category,
      confidence: _prediction!.confidence,
      date: DateTime.now(),
      audioPath: _audioPath!,
      probabilities: _prediction!.probabilities,
    );

    try {
      await _saveHistoryUseCase(record);
      _recent = await _fetchHistoryUseCase();
      notifyListeners();
    } catch (_) {
      _error = 'Failed to save result.';
      notifyListeners();
    }
  }

  void resetFlow() {
    _seconds = 0;
    _audioPath = null;
    _prediction = null;
    _error = null;
    _timer?.cancel();
    _decibelSubscription?.cancel();
    _isRecording = false;
    _isProcessing = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _decibelSubscription?.cancel();
    super.dispose();
  }
}
