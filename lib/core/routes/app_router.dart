import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/auth/presentation/screens/onboarding_pageview_screen.dart';
import 'package:cry_sense/features/auth/presentation/screens/splash_screen.dart';
import 'package:cry_sense/features/cry_detection/presentation/screens/bottom_nav_bar_screen.dart';
import 'package:cry_sense/features/cry_detection/presentation/screens/processing_screen.dart';
import 'package:cry_sense/features/cry_detection/presentation/screens/recording_screen.dart';
import 'package:cry_sense/features/cry_detection/presentation/screens/result_screen.dart';
import 'package:cry_sense/features/history/domain/entities/history_item.dart';
import 'package:cry_sense/features/history/presentation/screens/history_detail_screen.dart';
import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/presentation/screens/tip_detail_screen.dart';
import 'package:cry_sense/features/profile/presentation/screens/baby_profile_screen.dart';
import 'package:cry_sense/features/profile/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(builder: (_) => const OnboardingPageViewScreen());
      case AppRoutes.home:
        return MaterialPageRoute<void>(builder: (_) => const BottomNavBarScreen());
      case AppRoutes.recording:
        return MaterialPageRoute<void>(builder: (_) => const RecordingScreen());
      case AppRoutes.processing:
        return MaterialPageRoute<void>(builder: (_) => const ProcessingScreen());
      case AppRoutes.result:
        return MaterialPageRoute<void>(builder: (_) => const ResultScreen());
      case AppRoutes.historyDetail:
        final item = settings.arguments as HistoryItem;
        return MaterialPageRoute<void>(builder: (_) => HistoryDetailScreen(item: item));
      case AppRoutes.tipDetail:
        final args = settings.arguments;
        if (args is ParentingTip) {
          // Legacy support for direct ParentingTip
          return MaterialPageRoute<void>(
            builder: (_) => TipDetailScreen(tip: args, isFaq: false),
          );
        } else {
          // New support for _TipDetailArgs
          final tipArgs = args as dynamic;
          return MaterialPageRoute<void>(
            builder: (_) => TipDetailScreen(
              tip: tipArgs.tip,
              isFaq: tipArgs.isFaq,
            ),
          );
        }
      case AppRoutes.babyProfile:
        return MaterialPageRoute<void>(builder: (_) => const BabyProfileScreen(mode: BabyProfileMode.edit));
      case AppRoutes.babyProfileCreation:
        return MaterialPageRoute<void>(builder: (_) => const BabyProfileScreen(mode: BabyProfileMode.creation));
      case AppRoutes.settings:
        return MaterialPageRoute<void>(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
