import 'dart:ui';

import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class GlassResultCard extends StatelessWidget {
  const GlassResultCard({
    required this.label,
    required this.icon,
    required this.score,
    required this.isActive,
    super.key,
  });

  final String label;
  final IconData icon;
  final double score;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (isActive)
            const BoxShadow(
              color: AppColors.glowBlue,
              blurRadius: 24,
              spreadRadius: 2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark
                      ? const Color(0xFF1F2E43).withValues(alpha: 0.82)
                      : Colors.white.withValues(alpha: 0.75),
                  isDark
                      ? const Color(0xFF2A2E43).withValues(alpha: 0.82)
                      : AppColors.primary.withValues(alpha: 0.17),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isActive ? AppColors.primary : AppColors.glassStroke,
                width: isActive ? 1.8 : 1,
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.onSurface),
                const Spacer(),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text('${(score * 100).toStringAsFixed(0)}%'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
