import 'dart:io';

import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/profile/presentation/controllers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) {
        return;
      }
      context.read<ProfileProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // SliverToBoxAdapter(
            //   child: Container(
            //     margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            //     padding: const EdgeInsets.all(18),
            //     decoration: BoxDecoration(
            //       gradient: LinearGradient(
            //         colors: isDark
            //             ? const [Color(0xFF223247), Color(0xFF3D3343)]
            //             : const [AppColors.primary, AppColors.secondary],
            //         begin: Alignment.topLeft,
            //         end: Alignment.bottomRight,
            //       ),
            //       borderRadius: BorderRadius.circular(28),
            //       boxShadow: const [
            //         BoxShadow(
            //           color: Color(0x1A2C3E50),
            //           blurRadius: 18,
            //           offset: Offset(0, 10),
            //         ),
            //       ],
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Row(
            //           children: [
            //             CircleAvatar(
            //               radius: 24,
            //               backgroundColor: isDark
            //                   ? Colors.white.withValues(alpha: 0.16)
            //                   : Colors.white.withValues(alpha: 0.45),
            //               child: Icon(Icons.person_rounded, color: scheme.onSurface),
            //             ),
            //             const SizedBox(width: 12),
            //             Expanded(
            //               child: AnimatedDefaultTextStyle(
            //                 duration: const Duration(milliseconds: 260),
            //                 style: Theme.of(context).textTheme.titleLarge!.copyWith(
            //                       color: scheme.onSurface,
            //                       fontWeight: FontWeight.w700,
            //                     ),
            //                 child: Text(provider.parentProfile.name),
            //               ),
            //             ),
            //           ],
            //         ),
            //         const SizedBox(height: 12),
            //         Text(
            //           provider.parentProfile.email,
            //           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            //                 color: scheme.onSurface.withValues(alpha: 0.8),
            //               ),
            //         ),
            //         const SizedBox(height: 6),
            //         Text(
            //           'Manage parent, baby, and app comfort preferences from one place.',
            //           style: Theme.of(context).textTheme.bodySmall?.copyWith(
            //                 color: scheme.onSurface.withValues(alpha: 0.76),
            //               ),
            //         ),
            //       ],
            //     ),
            //   ),
            // ),
            
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate.fixed([
                  // Baby Profile Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x122C3E50),
                          blurRadius: 14,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Baby Image or Icon
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.15),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                          ),
                          child: provider.babyProfile.imagePath != null && File(provider.babyProfile.imagePath!).existsSync()
                              ? ClipOval(child: Image.file(File(provider.babyProfile.imagePath!), fit: BoxFit.cover))
                              : Icon(Icons.child_care_rounded, size: 60, color: AppColors.primary),
                        ),
                        const SizedBox(height: 16),
                        // Baby Name
                        Text(
                          provider.babyProfile.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        // Baby Info
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${provider.babyProfile.ageMonths} months',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(width: 16),
                            if (provider.babyProfile.weightKg != null)
                              Text(
                                '${provider.babyProfile.weightKg} kg',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Edit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.babyProfile),
                            child: const Text('Edit Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Settings Card
                  _ProfileNavCard(
                    title: 'Settings',
                    subtitle: 'Customize app light/dark mode',
                    icon: Icons.tune_rounded,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileNavCard extends StatelessWidget {
  const _ProfileNavCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 280),
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Theme.of(context).dividerColor),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x122C3E50),
                blurRadius: 14,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
