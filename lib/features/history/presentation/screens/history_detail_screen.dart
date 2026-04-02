import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/utils/date_formatter.dart';
import 'package:cry_sense/features/history/domain/entities/history_item.dart';
import 'package:flutter/material.dart';

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({super.key, required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final confidence = (item.confidence * 100).toStringAsFixed(0);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF223247), Color(0xFF3D3343)]
                        : const [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.14)
                                : Colors.white.withValues(alpha: 0.38),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(Icons.auto_graph_rounded, color: scheme.onSurface),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _titleCase(item.category),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.18)
                                : Colors.white.withValues(alpha: 0.44),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('Confidence $confidence%'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
              child: Column(
                children: [
                  _DetailTile(
                    title: 'Recorded At',
                    icon: Icons.schedule_rounded,
                    child: Text(DateFormatter.short(item.date)),
                  ),
                  const SizedBox(height: 12),
                  _DetailTile(
                    title: 'AI Confidence',
                    icon: Icons.verified_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$confidence% certainty for this translation'),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: item.confidence.clamp(0, 1).toDouble(),
                            minHeight: 10,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailTile(
                    title: 'Audio Reference',
                    icon: Icons.audiotrack_rounded,
                    child: SelectableText(item.audioPath),
                  ),
                  const SizedBox(height: 12),
                  _DetailTile(
                    title: 'Care Suggestion',
                    icon: Icons.favorite_rounded,
                    child: Text(
                      'Use this result as guidance, then confirm with real-time baby cues like temperature, feeding response, and body comfort.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x112C3E50),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

String _titleCase(String input) {
  final clean = input.replaceAll('_', ' ').trim();
  if (clean.isEmpty) {
    return input;
  }
  return clean
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
