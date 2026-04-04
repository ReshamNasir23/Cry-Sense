import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/profile/presentation/controllers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VideoPlayerController _videoController;
  bool _isInitialized = false;
  bool _didNavigate = false;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(
      'assets/animations/logo_animation.mp4',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    )..addListener(_onVideoTick);
    _prepareAndPlay();
  }

  Future<void> _prepareAndPlay() async {
    try {
      await _videoController.initialize();
      await _videoController.setLooping(false);
      await _videoController.setVolume(0);
      if (!mounted) {
        return;
      }
      setState(() {
        _isInitialized = true;
      });
      await _videoController.play();
    } catch (_) {
      _navigateNext();
    }
  }

  void _onVideoTick() {
    if (!_videoController.value.isInitialized) {
      return;
    }

    final duration = _videoController.value.duration;
    final position = _videoController.value.position;
    if (duration == Duration.zero) {
      return;
    }

    final isAtEnd = position >= duration - const Duration(milliseconds: 40);
    if (isAtEnd || _videoController.value.hasError) {
      _navigateNext();
    }
  }

  void _navigateNext() async {
    if (!mounted || _didNavigate) {
      return;
    }
    _didNavigate = true;
    
    final profileProvider = context.read<ProfileProvider>();
    await profileProvider.load();
    
    if (!mounted) {
      return;
    }
    
    // Use the actual onboardingCompleted flag from stored data
    // onboardingCompleted = true means onboarding was already done, go to home
    // onboardingCompleted = false means first time, show onboarding
    final nextRoute = profileProvider.onboardingCompleted ? AppRoutes.home : AppRoutes.onboarding;
    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  void dispose() {
    _videoController
      ..removeListener(_onVideoTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: AppColors.whiteBg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.whiteBg,
      body: Center(
        child:  RepaintBoundary(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _videoController.value.size.width,
                    height: _videoController.value.size.height + 50,
                    child: VideoPlayer(_videoController),
                  ),
                ),
              ),
      ),
    );
  }
}
