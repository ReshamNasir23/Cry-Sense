import 'package:cry_sense/core/routes/app_router.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/core/services/injection_container.dart';
import 'package:cry_sense/core/theme/app_theme.dart';
import 'package:cry_sense/features/auth/presentation/controllers/auth_provider.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/history/presentation/controllers/history_provider.dart';
import 'package:cry_sense/features/parenting_tips/presentation/controllers/tips_provider.dart';
import 'package:cry_sense/features/profile/presentation/controllers/profile_provider.dart';
import 'package:cry_sense/shared/widgets/soft_play_background.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CrySenseApp extends StatelessWidget {
  const CrySenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => serviceLocator<AuthProvider>()),
        ChangeNotifierProvider<CryDetectionProvider>(
          create: (_) => serviceLocator<CryDetectionProvider>(),
        ),
        ChangeNotifierProvider<HistoryProvider>(create: (_) => serviceLocator<HistoryProvider>()),
        ChangeNotifierProvider<TipsProvider>(create: (_) => serviceLocator<TipsProvider>()),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => serviceLocator<ProfileProvider>()..load(),
        ),
      ],
      child: Consumer<ProfileProvider>(
        builder: (context, profileProvider, _) {
          return MaterialApp(
            title: 'CrySense',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: profileProvider.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) {
              final baseTheme = Theme.of(context);
              final transparentScaffoldTheme = baseTheme.copyWith(
                scaffoldBackgroundColor: Colors.transparent,
                canvasColor: Colors.transparent,
              );

              return Container(
                color: baseTheme.colorScheme.surface,
                child: SoftPlayBackground(
                  child: Theme(
                    data: transparentScaffoldTheme,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
