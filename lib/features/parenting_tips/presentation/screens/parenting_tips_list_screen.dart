import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/constants/app_images.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/presentation/controllers/tips_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _TipDetailArgs {
  final ParentingTip tip;
  final bool isFaq;

  _TipDetailArgs({required this.tip, required this.isFaq});
}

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
          return NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                pinned: true,
                floating: false,
                snap: false,
                backgroundColor: scheme.surface,
                elevation: 3,
                shadowColor: scheme.shadow.withValues(alpha: 0.2),
                toolbarHeight: 70,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(0),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: TabBar(
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: scheme.primary,
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: scheme.onSurface.withValues(alpha: 0.6),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(text: 'Tips'),
                        Tab(text: 'FAQs'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            body: TabBarView(
              physics: const BouncingScrollPhysics(),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _TipsList(items: provider.tips, isFaq: false),
                ),
                _TipsList(items: _faqItems, isFaq: true),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TipsList extends StatelessWidget {
  const _TipsList({required this.items, required this.isFaq});

  final List<ParentingTip> items;
  final bool isFaq;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tipImage = isFaq ? AppImages.faqImage : AppImages.tipsImage;

    if (items.isEmpty) {
      return const Center(child: Text('No items available yet.'));
    }

    return ListView.builder(
      key: ValueKey<String>('tips_${items.length}_$isFaq'),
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
                arguments: _TipDetailArgs(tip: tip, isFaq: isFaq),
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
                            tag: 'tip_image_${tip.id}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Image.asset(
                                  tipImage,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tip.title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tip.content,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        ],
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
