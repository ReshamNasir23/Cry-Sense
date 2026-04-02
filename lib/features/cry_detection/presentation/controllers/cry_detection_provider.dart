import 'dart:async';

import 'package:cry_sense/features/cry_detection/domain/entities/cry_prediction.dart';
import 'package:cry_sense/features/cry_detection/domain/entities/cry_record.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/fetch_history_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/predict_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/record_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/save_history_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_baby_profile_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class CryDetectionProvider extends ChangeNotifier {
  CryDetectionProvider(
    this._recordCryUseCase,
    this._predictCryUseCase,
    this._saveHistoryUseCase,
    this._fetchHistoryUseCase,
    this._getBabyProfileUseCase,
  );

  final RecordCryUseCase _recordCryUseCase;
  final PredictCryUseCase _predictCryUseCase;
  final SaveHistoryUseCase _saveHistoryUseCase;
  final FetchHistoryUseCase _fetchHistoryUseCase;
  final GetBabyProfileUseCase _getBabyProfileUseCase;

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
      final babyProfile = await _getBabyProfileUseCase();
      _prediction = await _predictCryUseCase(
        audioPath: _audioPath!,
        ageMonths: babyProfile.ageMonths,
        weightKg: babyProfile.weightKg,
      );
    } catch (_) {
      _error = 'Prediction failed. Please retry.';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<bool> saveCurrentPrediction() async {
    if (_prediction == null || _audioPath == null) {
      return false;
    }

    final safeConfidence = _safeUnitDouble(_prediction!.confidence, fallback: 0.0);
    final safeProbabilities = _sanitizeProbabilities(_prediction!.probabilities);

    final record = CryRecord(
      id: const Uuid().v4(),
      category: _prediction!.category,
      confidence: safeConfidence,
      date: DateTime.now(),
      audioPath: _audioPath!,
      probabilities: safeProbabilities,
    );

    try {
      await _saveHistoryUseCase(record);
      _recent = await _fetchHistoryUseCase();
      notifyListeners();
      return true;
    } catch (_) {
      _error = 'Failed to save result.';
      notifyListeners();
      return false;
    }
  }

  double _safeUnitDouble(double value, {required double fallback}) {
    if (!value.isFinite || value.isNaN) {
      return fallback;
    }
    return value.clamp(0, 1).toDouble();
  }

  Map<String, double> _sanitizeProbabilities(Map<String, double> values) {
    if (values.isEmpty) {
      return const <String, double>{};
    }

    final sanitized = <String, double>{};
    for (final entry in values.entries) {
      sanitized[entry.key] = _safeUnitDouble(entry.value, fallback: 0.0);
    }

    final sum = sanitized.values.fold<double>(0, (prev, next) => prev + next);
    if (sum <= 0) {
      final uniform = 1.0 / sanitized.length;
      return {
        for (final key in sanitized.keys) key: uniform,
      };
    }

    return {
      for (final entry in sanitized.entries) entry.key: entry.value / sum,
    };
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
