import 'package:cry_sense/core/constants/app_spacing.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/history/presentation/controllers/history_provider.dart';
import 'package:cry_sense/shared/widgets/app_button.dart';
import 'package:cry_sense/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CryDetectionProvider>();
    final prediction = provider.prediction;

    if (prediction == null) {
      return const Scaffold(body: Center(child: Text('No prediction found.')));
    }

    final probabilities = prediction.probabilities;
    final top = probabilities.isEmpty
        ? MapEntry<String, double>(prediction.category, prediction.confidence)
        : probabilities.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final topKey = _canonicalCategory(top.key);
    final topLabel = _displayLabel(topKey);
    final topScore = top.value;
    final topIcon = _iconForCategory(topKey);

    return Scaffold(
      appBar: AppBar(title: const Text('Cry Translation')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              children: [
                Text(
                  'PRIMARY NEED IDENTIFIED',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                ),
                const SizedBox(height: 10),
                Icon(topIcon, size: 40),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 350),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  child: Text(topLabel),
                ),
                const SizedBox(height: 8),
                Text('$topLabel - Confidence ${(topScore * 100).toStringAsFixed(0)}%'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI suggestion', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(prediction.suggestion),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Save result',
            onPressed: () async {
              final saved = await provider.saveCurrentPrediction();
              if (saved && context.mounted) {
                await context.read<HistoryProvider>().load();
              }
              if (!context.mounted) {
                return;
              }
              final message = saved
                  ? 'Saved to history'
                  : (provider.error ?? 'Could not save result. Please try again.');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
            },
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              provider.resetFlow();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                ModalRoute.withName(AppRoutes.home),
              );
            },
            child: const Text('Record again'),
          ),
        ],
      ),
    );
  }
}

String _canonicalCategory(String raw) {
  final clean = raw.toLowerCase().trim().replaceAll('_', ' ');
  if (clean == 'hungary') {
    return 'hungry';
  }
  return clean;
}

IconData _iconForCategory(String category) {
  switch (category) {
    case 'hungry':
      return Icons.restaurant_rounded;
    case 'belly pain':
      return Icons.sick_outlined;
    case 'tired':
      return Icons.bedtime_rounded;
    case 'discomfort':
      return Icons.child_friendly_rounded;
    default:
      return Icons.child_care_rounded;
  }
}

String _displayLabel(String raw) {
  final clean = _canonicalCategory(raw).replaceAll('_', ' ').trim();
  if (clean.isEmpty) {
    return raw;
  }
  if (clean == 'hungry') {
    return 'Hunger';
  }
  return clean
      .split(' ')
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
