import 'package:cry_sense/core/constants/app_spacing.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/cry_detection/presentation/widgets/need_card.dart';
import 'package:cry_sense/shared/widgets/app_card.dart';
import 'package:cry_sense/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => context.read<CryDetectionProvider>().initialize());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CryDetectionProvider>(
      builder: (_, provider, __) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello Parent', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    Text('Let us understand your baby today.'),
                  ],
                ),
                CircleAvatar(child: Icon(Icons.person_rounded)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              onTap: () => Navigator.pushNamed(context, AppRoutes.recording),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Analyze baby cry', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  SizedBox(height: AppSpacing.sm),
                  Text('Tap to record and get AI-powered insight in seconds.'),
                  SizedBox(height: AppSpacing.md),
                  Row(children: [Icon(Icons.mic_rounded), SizedBox(width: 8), Text('Start analysis')]),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionTitle('Need categories'),
            const SizedBox(height: AppSpacing.sm),
            GridView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.4,
              ),
              children: [
                NeedCard(title: 'Hunger', icon: Icons.restaurant_rounded),
                NeedCard(title: 'Pain', icon: Icons.healing_rounded),
                NeedCard(title: 'Sleepiness', icon: Icons.nightlight_round),
                NeedCard(title: 'Discomfort', icon: Icons.child_care_rounded),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionTitle('Recent analyses'),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.recent.take(5).length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, index) {
                  final record = provider.recent[index];
                  return SizedBox(
                    width: 220,
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.category, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text('Confidence ${(record.confidence * 100).toStringAsFixed(0)}%'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
