import 'dart:io';
import 'dart:math' as math;

import 'package:cry_sense/features/cry_detection/data/models/cry_prediction_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

abstract class LocalAiDataSource {
  Future<CryPredictionModel> predictFromAudio(
    String audioPath, {
    int? ageMonths,
    double? weightKg,
  });
}

class LocalAiDataSourceImpl implements LocalAiDataSource {
  Interpreter? _interpreter;
  List<String>? _labels;
  static const List<String> _defaultLabels = <String>[
    'belly pain',
    'burping',
    'cold_hot',
    'discomfort',
    'hungry',
    'lonely',
    'scared',
    'tired',
  ];

  @override
  Future<CryPredictionModel> predictFromAudio(
    String audioPath, {
    int? ageMonths,
    double? weightKg,
  }) async {
    final samples = await _safeReadWavSamples(audioPath);

    try {
      await _ensureLoaded();

      final interpreter = _interpreter;
      final labels = (_labels == null || _labels!.isEmpty) ? _defaultLabels : _labels!;
      if (interpreter == null) {
        return _fallbackPrediction(
          samples,
          labels,
          ageMonths: ageMonths,
          weightKg: weightKg,
        );
      }

      final inputTensor = interpreter.getInputTensor(0);
      final outputTensor = interpreter.getOutputTensor(0);

      final inputLength = _inputElementCount(inputTensor.shape);
      final resized = _resizeAudio(samples, inputLength);

      final modelInput = _buildInput(inputTensor.shape, resized);
      final modelOutput = _buildOutput(outputTensor.shape, labels.length);

      interpreter.run(modelInput, modelOutput);

      final scores = _flattenOutput(modelOutput);
      if (scores.isEmpty) {
        return _fallbackPrediction(
          samples,
          labels,
          ageMonths: ageMonths,
          weightKg: weightKg,
        );
      }

      final softmaxScores = _softmax(scores);
      final ranked = <String, double>{};
      for (var i = 0; i < labels.length && i < softmaxScores.length; i++) {
        ranked[labels[i]] = softmaxScores[i];
      }

      if (ranked.isEmpty) {
        return _fallbackPrediction(
          samples,
          labels,
          ageMonths: ageMonths,
          weightKg: weightKg,
        );
      }

      final personalized = _applyProfileAdjustments(
        ranked,
        ageMonths: ageMonths,
        weightKg: weightKg,
      );
      final normalizedProbabilities = _normalizeProbabilities(personalized, labels);
      final top = normalizedProbabilities.entries.reduce((a, b) => a.value >= b.value ? a : b);

      return CryPredictionModel(
        category: top.key,
        confidence: top.value,
        probabilities: normalizedProbabilities,
        suggestion: _personalizedSuggestionFor(
          top.key,
          ageMonths: ageMonths,
          weightKg: weightKg,
        ),
      );
    } catch (e, st) {
      debugPrint('Cry inference fallback: $e\n$st');
      return _fallbackPrediction(
        samples,
        _labels ?? _defaultLabels,
        ageMonths: ageMonths,
        weightKg: weightKg,
      );
    }
  }

  Future<void> _ensureLoaded() async {
    if (_interpreter != null && _labels != null) {
      return;
    }

    _interpreter ??= await Interpreter.fromAsset('assets/models/baby_cry_model.tflite');

    final raw = await rootBundle.loadString('assets/models/labels.txt');
    _labels = raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<double>> _readWavAsFloatSamples(String audioPath) async {
    final bytes = await File(audioPath).readAsBytes();
    if (bytes.length < 44) {
      throw StateError('Audio file is too short to be a valid WAV file.');
    }

    final dataOffset = _findDataChunkOffset(bytes);
    if (dataOffset < 0 || dataOffset >= bytes.length) {
      throw StateError('WAV data chunk not found.');
    }

    final pcmBytes = bytes.sublist(dataOffset);
    final sampleCount = pcmBytes.length ~/ 2;
    final samples = List<double>.filled(sampleCount, 0);

    var offset = 0;
    for (var i = 0; i < sampleCount; i++) {
      final low = pcmBytes[offset];
      final high = pcmBytes[offset + 1];
      var value = (high << 8) | low;
      if (value & 0x8000 != 0) {
        value = value - 0x10000;
      }
      samples[i] = value / 32768.0;
      offset += 2;
    }

    return samples;
  }

  Future<List<double>> _safeReadWavSamples(String audioPath) async {
    try {
      return await _readWavAsFloatSamples(audioPath);
    } catch (e, st) {
      debugPrint('WAV read fallback: $e\n$st');
      return const <double>[];
    }
  }

  int _findDataChunkOffset(Uint8List bytes) {
    if (bytes.length < 44) {
      return -1;
    }

    for (var i = 12; i <= bytes.length - 8; i++) {
      if (bytes[i] == 0x64 &&
          bytes[i + 1] == 0x61 &&
          bytes[i + 2] == 0x74 &&
          bytes[i + 3] == 0x61) {
        return i + 8;
      }
    }

    return 44;
  }

  int _inputElementCount(List<int> shape) {
    final valid = shape.where((d) => d > 0).toList(growable: false);
    if (valid.isEmpty) {
      return 16000;
    }

    if (valid.length == 1) {
      return valid.first;
    }

    if (valid.first == 1) {
      return valid.skip(1).fold<int>(1, (p, d) => p * d);
    }

    return valid.fold<int>(1, (p, d) => p * d);
  }

  List<double> _resizeAudio(List<double> samples, int targetLength) {
    if (samples.length == targetLength) {
      return samples;
    }

    if (samples.length > targetLength) {
      return samples.sublist(0, targetLength);
    }

    final padded = List<double>.filled(targetLength, 0);
    for (var i = 0; i < samples.length; i++) {
      padded[i] = samples[i];
    }
    return padded;
  }

  Object _buildInput(List<int> shape, List<double> samples) {
    final normalizedShape = _normalizeShape(shape, fallbackLastDim: samples.length);
    var index = 0;

    double nextValue() {
      if (index >= samples.length) {
        return 0;
      }
      return samples[index++];
    }

    if (normalizedShape.length == 2 && normalizedShape[0] == 1) {
      return <List<double>>[
        List<double>.generate(normalizedShape[1], (_) => nextValue(), growable: false),
      ];
    }

    if (normalizedShape.length == 3 && normalizedShape[0] == 1 && normalizedShape[2] == 1) {
      return <List<List<double>>>[
        List<List<double>>.generate(
          normalizedShape[1],
          (_) => <double>[nextValue()],
          growable: false,
        ),
      ];
    }

    if (normalizedShape.length == 4) {
      final b = normalizedShape[0];
      final h = normalizedShape[1];
      final w = normalizedShape[2];
      final c = normalizedShape[3];

      return List<List<List<List<double>>>>.generate(
        b,
        (_) => List<List<List<double>>>.generate(
          h,
          (_) => List<List<double>>.generate(
            w,
            (_) => List<double>.generate(c, (_) => nextValue(), growable: false),
            growable: false,
          ),
          growable: false,
        ),
        growable: false,
      );
    }

    return <List<double>>[samples];
  }

  Object _buildOutput(List<int> shape, int labelsCount) {
    final normalizedShape = _normalizeShape(shape, fallbackLastDim: labelsCount);

    if (normalizedShape.length == 1) {
      return List<double>.filled(normalizedShape[0], 0);
    }

    if (normalizedShape.length == 2) {
      return List<List<double>>.generate(
        normalizedShape[0],
        (_) => List<double>.filled(normalizedShape[1], 0, growable: false),
        growable: false,
      );
    }

    if (normalizedShape.length == 3) {
      return List<List<List<double>>>.generate(
        normalizedShape[0],
        (_) => List<List<double>>.generate(
          normalizedShape[1],
          (_) => List<double>.filled(normalizedShape[2], 0, growable: false),
          growable: false,
        ),
        growable: false,
      );
    }

    if (normalizedShape.length == 4) {
      return List<List<List<List<double>>>>.generate(
        normalizedShape[0],
        (_) => List<List<List<double>>>.generate(
          normalizedShape[1],
          (_) => List<List<double>>.generate(
            normalizedShape[2],
            (_) => List<double>.filled(normalizedShape[3], 0, growable: false),
            growable: false,
          ),
          growable: false,
        ),
        growable: false,
      );
    }

    return List<List<double>>.generate(1, (_) => List<double>.filled(labelsCount, 0));
  }

  List<int> _normalizeShape(List<int> shape, {required int fallbackLastDim}) {
    if (shape.isEmpty) {
      return <int>[1, fallbackLastDim];
    }

    final normalized = <int>[];
    for (var i = 0; i < shape.length; i++) {
      final dim = shape[i];
      if (dim > 0) {
        normalized.add(dim);
        continue;
      }

      if (i == 0) {
        normalized.add(1);
      } else if (i == shape.length - 1) {
        normalized.add(fallbackLastDim);
      } else {
        normalized.add(1);
      }
    }

    return normalized;
  }

  List<double> _flattenOutput(Object output) {
    if (output is List<double>) {
      return output;
    }

    if (output is List) {
      final flat = <double>[];
      for (final element in output) {
        flat.addAll(_flattenOutput(element));
      }
      return flat;
    }

    if (output is num) {
      return <double>[output.toDouble()];
    }

    if (output is Float32List) {
      return output.toList(growable: false);
    }

    return const <double>[];
  }

  List<double> _softmax(List<double> logits) {
    final max = logits.reduce((a, b) => a > b ? a : b);
    final exps = logits.map((v) => math.exp(v - max)).toList(growable: false);
    final sum = exps.fold<double>(0, (p, v) => p + v);
    if (sum == 0) {
      return List<double>.filled(logits.length, 0);
    }
    return exps.map((v) => v / sum).toList(growable: false);
  }

  CryPredictionModel _fallbackPrediction(
    List<double> samples,
    List<String> labels, {
    int? ageMonths,
    double? weightKg,
  }) {
    final normalizedLabels = labels.isEmpty ? _defaultLabels : labels;
    final weights = _computeFallbackWeights(samples, normalizedLabels);
    final baseRanked = <String, double>{
      for (var i = 0; i < normalizedLabels.length; i++) normalizedLabels[i]: weights[i],
    };
    final ranked = _applyProfileAdjustments(
      baseRanked,
      ageMonths: ageMonths,
      weightKg: weightKg,
    );
    final normalized = _normalizeProbabilities(ranked, normalizedLabels);
    final top = normalized.entries.reduce((a, b) => a.value >= b.value ? a : b);

    return CryPredictionModel(
      category: top.key,
      confidence: top.value,
      probabilities: normalized,
      suggestion: _personalizedSuggestionFor(
        top.key,
        ageMonths: ageMonths,
        weightKg: weightKg,
      ),
    );
  }

  Map<String, double> _applyProfileAdjustments(
    Map<String, double> probabilities, {
    int? ageMonths,
    double? weightKg,
  }) {
    if (probabilities.isEmpty) {
      return probabilities;
    }

    final adjusted = <String, double>{for (final e in probabilities.entries) e.key: e.value};
    final months = ageMonths ?? 6;

    void boost(String label, double amount) {
      if (!adjusted.containsKey(label)) {
        return;
      }
      adjusted[label] = (adjusted[label]! + amount).clamp(0.0001, 1.0);
    }

    if (months <= 3) {
      boost('hungry', 0.08);
      boost('burping', 0.07);
      boost('belly pain', 0.05);
      boost('discomfort', 0.03);
    } else if (months <= 8) {
      boost('tired', 0.06);
      boost('discomfort', 0.05);
      boost('scared', 0.03);
    } else {
      boost('lonely', 0.07);
      boost('scared', 0.05);
      boost('tired', 0.04);
    }

    if (weightKg != null && weightKg > 0) {
      if (weightKg < 4.0) {
        boost('hungry', 0.04);
      } else if (weightKg > 10.0) {
        boost('discomfort', 0.03);
      }
    }

    final labels = adjusted.keys.toList(growable: false);
    return _normalizeProbabilities(adjusted, labels);
  }

  List<double> _computeFallbackWeights(List<double> samples, List<String> labels) {
    final base = List<double>.filled(labels.length, 0.12);
    if (samples.isEmpty) {
      return _normalizeList(base);
    }

    final absSamples = samples.map((s) => s.abs()).toList(growable: false);
    final energy = absSamples.fold<double>(0, (p, v) => p + v) / absSamples.length;
    final peak = absSamples.reduce((a, b) => a > b ? a : b);
    final variation = _stdDev(absSamples, energy);

    final tiredBoost = (0.34 - energy).clamp(0.02, 0.26).toDouble();
    final discomfortBoost = (energy * 0.36 + variation * 0.24).clamp(0.04, 0.34).toDouble();
    final painBoost = (peak * 0.46 + variation * 0.3).clamp(0.04, 0.4).toDouble();
    final hungryBoost = (energy * 0.22).clamp(0.03, 0.24).toDouble();
    final burpingBoost = (variation * 0.26).clamp(0.02, 0.2).toDouble();
    final coldHotBoost = ((0.22 + variation) * 0.18).clamp(0.02, 0.2).toDouble();
    final lonelyBoost = ((0.18 + (0.3 - variation).abs()) * 0.16).clamp(0.02, 0.18).toDouble();
    final scaredBoost = ((peak + variation) * 0.2).clamp(0.02, 0.22).toDouble();

    for (var i = 0; i < labels.length; i++) {
      final key = labels[i].toLowerCase();
      if (key == 'tired') {
        base[i] += tiredBoost;
      } else if (key == 'discomfort') {
        base[i] += discomfortBoost;
      } else if (key == 'belly pain') {
        base[i] += painBoost;
      } else if (key == 'hungry') {
        base[i] += hungryBoost;
      } else if (key == 'burping') {
        base[i] += burpingBoost;
      } else if (key == 'cold_hot') {
        base[i] += coldHotBoost;
      } else if (key == 'lonely') {
        base[i] += lonelyBoost;
      } else if (key == 'scared') {
        base[i] += scaredBoost;
      }
    }

    return _normalizeList(base);
  }

  double _stdDev(List<double> values, double mean) {
    if (values.isEmpty) {
      return 0;
    }

    final variance = values
            .map((v) => (v - mean) * (v - mean))
            .fold<double>(0, (p, v) => p + v) /
        values.length;
    return math.sqrt(variance);
  }

  List<double> _normalizeList(List<double> values) {
    final safe = values.map((v) => v < 0 ? 0.0001 : v).toList(growable: false);
    final sum = safe.fold<double>(0, (p, v) => p + v);
    if (sum <= 0) {
      return List<double>.filled(values.length, 1 / values.length);
    }
    return safe.map((v) => v / sum).toList(growable: false);
  }

  Map<String, double> _normalizeProbabilities(Map<String, double> values, List<String> labels) {
    final result = <String, double>{};
    for (final label in labels) {
      result[label] = (values[label] ?? 0).clamp(0, 1).toDouble();
    }

    final sum = result.values.fold<double>(0, (p, v) => p + v);
    if (sum <= 0) {
      return {for (final label in labels) label: 1 / labels.length};
    }

    return {
      for (final entry in result.entries) entry.key: entry.value / sum,
    };
  }

  String _suggestionFor(String category) {
    switch (category.toLowerCase()) {
      case 'hungry':
        return 'Offer feeding, then burp gently and observe for calmness.';
      case 'belly pain':
        return 'Try gentle tummy massage and bicycling legs to release gas.';
      case 'burping':
        return 'Hold upright and burp for several minutes after feeding.';
      case 'cold_hot':
        return 'Check room and clothing layers to maintain comfort.';
      case 'discomfort':
        return 'Check diaper, clothing fit, and sleeping position.';
      case 'lonely':
        return 'Use skin-to-skin contact and soothing voice for reassurance.';
      case 'scared':
        return 'Reduce noise/stimulation and provide close comforting contact.';
      case 'tired':
        return 'Dim lights and begin a predictable sleep routine.';
      default:
        return 'Stay calm, check basic needs, and monitor symptoms closely.';
    }
  }

  String _personalizedSuggestionFor(
    String category, {
    int? ageMonths,
    double? weightKg,
  }) {
    final base = _suggestionFor(category);
    final months = ageMonths ?? 6;

    String ageHint;
    if (months <= 3) {
      ageHint = ' For newborn stages, use shorter soothe-feed-burp cycles and re-check cues often.';
    } else if (months <= 8) {
      ageHint = ' At this age, keep wake windows and nap timing consistent to reduce overtired crying.';
    } else {
      ageHint = ' For older infants, try brief calming interaction before sleep and watch for separation cues.';
    }

    if (weightKg != null && weightKg > 0 && weightKg < 4.0) {
      ageHint += ' Since baby weight is on the lighter side, monitor feeding response closely and consult your pediatrician for concerns.';
    }

    return '$base$ageHint';
  }
}
