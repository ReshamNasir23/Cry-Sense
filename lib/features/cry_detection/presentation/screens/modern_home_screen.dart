import 'dart:async';
import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/core/services/quick_tips_service.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/cry_detection/presentation/widgets/live_waveform.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ModernHomeScreen extends StatefulWidget {
  const ModernHomeScreen({super.key});

  @override
  State<ModernHomeScreen> createState() => _ModernHomeScreenState();
}

class _ModernHomeScreenState extends State<ModernHomeScreen> {
  Timer? _pulseTimer;
  Timer? _tipsTimer;
  bool _pulse = false;
  late String _currentTip;

  @override
  void initState() {
    super.initState();
    _currentTip = QuickTipsService.getRandomTip();
    Future<void>.microtask(() {
      if (!mounted) {
        return;
      }
      context.read<CryDetectionProvider>().initialize();
    });
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _pulse = !_pulse;
      });
    });
    // Change quick tip every 2 minutes
    _tipsTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _currentTip = QuickTipsService.getRandomTip();
      });
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _tipsTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleRecording(CryDetectionProvider provider) async {
    if (!provider.isRecording) {
      await provider.startRecording();
      return;
    }

    await provider.stopRecording();
    if (!mounted) {
      return;
    }
    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
      return;
    }

    Navigator.pushNamed(context, AppRoutes.processing);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<CryDetectionProvider>(
      builder: (context, provider, child) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                  child: _TopGreeting(provider: provider),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 320),
                padding: EdgeInsets.fromLTRB(18, provider.isRecording ? 10 : 18, 18, 14),
                child: _ListeningCard(
                  isRecording: provider.isRecording,
                  pulse: _pulse,
                  waveform: provider.waveformLevels,
                  seconds: provider.seconds,
                  onTap: () => _toggleRecording(provider),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Need Compass', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'These 4 cards are the only cry categories the AI predicts.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              sliver: SliverGrid(
                delegate: SliverChildListDelegate.fixed(const [
                  _NeedChip(icon: Icons.restaurant_rounded, title: 'Hunger'),
                  _NeedChip(icon: Icons.sick_outlined, title: 'Belly Pain'),
                  _NeedChip(icon: Icons.bedtime_rounded, title: 'Tired'),
                  _NeedChip(icon: Icons.child_friendly_rounded, title: 'Discomfort'),
                ]),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.1,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: Text('Recent Translations', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 160,
                child: provider.recent.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: _EmptyRecentCard(onAnalyzeNow: () => _toggleRecording(provider)),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          final item = provider.recent[index];
                          return TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.9, end: 1),
                            duration: Duration(milliseconds: 260 + (index * 70)),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Transform.scale(scale: value, child: child);
                            },
                            child: Container(
                              width: 218,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Theme.of(context).dividerColor),
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? const [Color(0xFF1A2737), Color(0xFF172334)]
                                      : const [Color(0xFFFFFFFF), Color(0xFFF5FAFF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x112C3E50),
                                    blurRadius: 14,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.category, style: Theme.of(context).textTheme.titleMedium),
                                  const Spacer(),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: item.confidence.clamp(0, 1).toDouble(),
                                      minHeight: 8,
                                      color: AppColors.primary,
                                      backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Confidence ${(item.confidence * 100).toStringAsFixed(0)}%'),
                                ],
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemCount: provider.recent.length > 5 ? 5 : provider.recent.length,
                      ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [Color(0xFF2A2E43), Color(0xFF403242)]
                          : const [Color(0xFFFFD6E5), Color(0xFFFFE2C6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.tips_and_updates_rounded, color: Theme.of(context).colorScheme.onSurface),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Quick Tip: $_currentTip',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopGreeting extends StatelessWidget {
  const _TopGreeting({required this.provider});

  final CryDetectionProvider provider;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1A2737), Color(0xFF172334)]
              : const [Color(0xFFFFFFFF), Color(0xFFF2F8FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 23,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.child_care_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.isRecording ? 'Listening in progress...' : 'Good to see you',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  provider.isRecording
                      ? 'Recording ${provider.seconds}s. Tap mic to translate.'
                      : 'Your calm AI assistant is ready to decode cry cues.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListeningCard extends StatelessWidget {
  const _ListeningCard({
    required this.isRecording,
    required this.pulse,
    required this.waveform,
    required this.seconds,
    required this.onTap,
  });

  final bool isRecording;
  final bool pulse;
  final List<double> waveform;
  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1A2737), Color(0xFF172334)]
              : const [Color(0xFFFFFFFF), Color(0xFFF7FBFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: const [
          BoxShadow(color: Color(0x142C3E50), blurRadius: 18, offset: Offset(0, 9)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        children: [
          _ListeningHub(
            isRecording: isRecording,
            pulse: pulse,
            waveform: waveform,
            onTap: onTap,
          ),
          const SizedBox(height: 14),
          Text(
            isRecording ? 'Listening to your baby cry...' : 'Tap to start gentle AI listening',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            isRecording
                ? 'Session ${_formatSeconds(seconds)}. Tap again to translate now.'
                : 'Soft-play mode keeps interactions gentle, smooth, and reassuring.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  String _formatSeconds(int value) {
    final mm = (value ~/ 60).toString().padLeft(2, '0');
    final ss = (value % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}

class _NeedChip extends StatelessWidget {
  const _NeedChip({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurface),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecentCard extends StatelessWidget {
  const _EmptyRecentCard({required this.onAnalyzeNow});

  final VoidCallback onAnalyzeNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('No recent analysis yet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('Run your first cry translation to start seeing trends here.'),
          const Spacer(),
          FilledButton.icon(
            onPressed: onAnalyzeNow,
            icon: const Icon(Icons.mic_rounded),
            label: const Text('Analyze Now'),
          ),
        ],
      ),
    );
  }
}

class _ListeningHub extends StatelessWidget {
  const _ListeningHub({
    required this.isRecording,
    required this.pulse,
    required this.waveform,
    required this.onTap,
  });

  final bool isRecording;
  final bool pulse;
  final List<double> waveform;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (isRecording) {
      return Column(
        children: [
          Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: LiveWaveform(samples: waveform),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.stop_circle_rounded),
            label: const Text('Stop & Translate'),
          ),
        ],
      );
    }

    return SizedBox(
      height: 230,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            _pulseCircle(size: pulse ? 210 : 180, opacity: pulse ? 0.16 : 0.08),
            _pulseCircle(size: pulse ? 175 : 150, opacity: pulse ? 0.22 : 0.13),
            _pulseCircle(size: pulse ? 145 : 126, opacity: pulse ? 0.32 : 0.2),
            GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                width: pulse ? 116 : 108,
                height: pulse ? 116 : 108,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: const [
                    BoxShadow(color: Color(0x33FFFFFF), blurRadius: 16, offset: Offset(-6, -6)),
                    BoxShadow(color: Color(0x22000000), blurRadius: 20, offset: Offset(8, 8)),
                  ],
                ),
                child: const Icon(Icons.mic_rounded, size: 42, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pulseCircle({required double size, required double opacity}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 750),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: opacity),
      ),
    );
  }
}
