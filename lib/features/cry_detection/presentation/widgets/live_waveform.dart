import 'package:flutter/material.dart';

class LiveWaveform extends StatelessWidget {
  const LiveWaveform({required this.samples, super.key});

  final List<double> samples;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LiveWaveformPainter(samples),
      size: const Size(double.infinity, 120),
    );
  }
}

class _LiveWaveformPainter extends CustomPainter {
  _LiveWaveformPainter(this.samples);

  final List<double> samples;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final paint = Paint()
      ..color = const Color(0xFF7CA8D1)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const barWidth = 6.0;
    const gap = 4.0;
    final totalBars = (size.width / (barWidth + gap)).floor();
    final values = samples.length > totalBars
        ? samples.sublist(samples.length - totalBars)
        : samples;

    for (var i = 0; i < totalBars; i++) {
      final x = i * (barWidth + gap) + barWidth / 2;
      final value = i < values.length ? values[i] : 0.08;
      final height = 12 + (value * (size.height * 0.42));
      canvas.drawLine(
        Offset(x, centerY - height / 2),
        Offset(x, centerY + height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiveWaveformPainter oldDelegate) {
    return oldDelegate.samples != samples;
  }
}
