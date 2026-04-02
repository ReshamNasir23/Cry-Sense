import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/presentation/controllers/tips_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ParentingTipsListScreen extends StatefulWidget {
  const ParentingTipsListScreen({super.key});

  @override
  State<ParentingTipsListScreen> createState() => _ParentingTipsListScreenState();
}

class _ParentingTipsListScreenState extends State<ParentingTipsListScreen> {
  static const List<ParentingTip> _faqItems = <ParentingTip>[
    ParentingTip(
      id: 'faq_1',
      title: 'Why is my baby crying even after feeding?',
      content:
          'Your baby may still need burping, sleep, diaper change, temperature adjustment, or comfort through holding.',
    ),
    ParentingTip(
      id: 'faq_2',
      title: 'How much crying is normal each day?',
      content:
          'Many babies cry 1-3 hours daily, with a peak around 6-8 weeks, then gradually improve over time.',
    ),
    ParentingTip(
      id: 'faq_3',
      title: 'When should I worry about crying?',
      content:
          'Seek medical advice if crying is persistent, unusually high-pitched, with fever, vomiting, poor feeding, or breathing difficulty.',
    ),
    ParentingTip(
      id: 'faq_4',
      title: 'Will colic go away on its own?',
      content:
          'In many infants, colic improves by 3-4 months. If symptoms are severe, discuss with your pediatrician.',
    ),
    ParentingTip(
      id: 'faq_5',
      title: 'Is it okay to let my baby cry for a while?',
      content:
          'A short pause is okay while you prepare, but prolonged unattended crying is not recommended for young infants.',
    ),
    ParentingTip(
      id: 'faq_6',
      title: 'Does white noise help?',
      content:
          'For many babies, yes. Keep it low volume and place the source at a safe distance from the crib.',
    ),
    ParentingTip(
      id: 'faq_7',
      title: 'How can I tell hunger cry from sleep cry?',
      content:
          'Hunger cries often include rooting and sucking cues, while sleep cries are linked to yawning and eye rubbing.',
    ),
    ParentingTip(
      id: 'faq_8',
      title: 'Should I wake my baby for feeds?',
      content:
          'Some newborns need scheduled feeds early on. Follow your pediatrician guidance based on age and weight gain.',
    ),
    ParentingTip(
      id: 'faq_9',
      title: 'Can reflux cause frequent crying?',
      content:
          'Yes. Reflux may cause discomfort during or after feeds. Track symptoms and consult your pediatrician if needed.',
    ),
    ParentingTip(
      id: 'faq_10',
      title: 'What should I do if I feel overwhelmed?',
      content:
          'Place your baby in a safe crib, take a brief pause, breathe deeply, and ask for support if needed.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) {
        return;
      }
      context.read<TipsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Consumer<TipsProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Theme.of(context).dividerColor),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F2C3E50),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF2A2E43), Color(0xFF223247)]
                            : const [AppColors.primary, AppColors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    labelColor: scheme.onSurface,
                    unselectedLabelColor: Theme.of(context).textTheme.bodySmall?.color,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: const [
                      Tab(text: 'Tips'),
                      Tab(text: 'FAQs'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _TipsList(items: provider.tips),
                    ),
                    const _TipsList(items: _faqItems),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TipsList extends StatelessWidget {
  const _TipsList({required this.items});

  final List<ParentingTip> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (items.isEmpty) {
      return const Center(child: Text('No items available yet.'));
    }

    return ListView.builder(
      key: ValueKey<String>('tips_${items.length}'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final tip = items[index];

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 260 + (index * 70)),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, (1 - value) * 18),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.tipDetail,
                arguments: tip,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF1A2737), Color(0xFF182536)]
                        : const [Color(0xFFFFFFFF), Color(0xFFF7FBFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: Theme.of(context).dividerColor),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D2C3E50),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Hero(
                            tag: 'tip_icon_${tip.id}',
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.auto_awesome_rounded, size: 20),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tip.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tip.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
