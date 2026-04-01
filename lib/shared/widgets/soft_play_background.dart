import 'package:flutter/material.dart';

class SoftPlayBackground extends StatelessWidget {
  const SoftPlayBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          top: -120,
          right: -80,
          child: _BackgroundBlob(size: 280, color: Color(0x3DA7C7E7)),
        ),
        const Positioned(
          top: 140,
          left: -100,
          child: _BackgroundBlob(size: 220, color: Color(0x33FFDAB9)),
        ),
        const Positioned(
          bottom: 90,
          right: -70,
          child: _BackgroundBlob(size: 180, color: Color(0x30E7DCFF)),
        ),
        child,
      ],
    );
  }
}

class _BackgroundBlob extends StatelessWidget {
  const _BackgroundBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}
