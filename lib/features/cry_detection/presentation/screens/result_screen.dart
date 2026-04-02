import 'package:cry_sense/core/constants/app_spacing.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/cry_detection/presentation/widgets/glass_result_card.dart';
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

    final categories = <_CategoryMeta>[
      const _CategoryMeta('belly pain', Icons.medical_services_outlined),
      const _CategoryMeta('burping', Icons.air_rounded),
      const _CategoryMeta('cold_hot', Icons.thermostat_rounded),
      const _CategoryMeta('discomfort', Icons.child_friendly_rounded),
      const _CategoryMeta('hungry', Icons.baby_changing_station_rounded),
      const _CategoryMeta('lonely', Icons.favorite_border_rounded),
      const _CategoryMeta('scared', Icons.shield_outlined),
      const _CategoryMeta('tired', Icons.bedtime_rounded),
    ];

    final activeKey = prediction.category.toLowerCase().replaceAll(' ', '_');

    return Scaffold(
      appBar: AppBar(title: const Text('Cry Translation')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 350),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  child: Text(_displayLabel(prediction.category)),
                ),
                const SizedBox(height: 8),
                Text('Primary confidence ${(prediction.confidence * 100).toStringAsFixed(0)}%'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.06,
            ),
            itemBuilder: (context, index) {
              final c = categories[index];
              final score = prediction.probabilities[c.key] ?? 0;
              return GlassResultCard(
                label: _displayLabel(c.key),
                icon: c.icon,
                score: score,
                isActive: c.key == activeKey,
              );
            },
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

class _CategoryMeta {
  const _CategoryMeta(this.key, this.icon);

  final String key;
  final IconData icon;
}

String _displayLabel(String raw) {
  final clean = raw.replaceAll('_', ' ').trim();
  if (clean.isEmpty) {
    return raw;
  }
  return clean
      .split(' ')
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
