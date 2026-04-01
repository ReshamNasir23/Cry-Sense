import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_runPrediction);
  }

  Future<void> _runPrediction() async {
    final provider = context.read<CryDetectionProvider>();
    await provider.predict();
    if (!mounted) {
      return;
    }

    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
      Navigator.pop(context);
      return;
    }

    Navigator.pushReplacementNamed(context, AppRoutes.result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 350),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 210,
                height: 210,
                child: Lottie.network(
                  'https://lottie.host/5f798eb0-65c0-49b7-a6b2-2789cbddbf4d/9XxPKv5v9a.json',
                  fit: BoxFit.contain,
                  repeat: true,
                ),
              ),
              const SizedBox(height: 24),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: Theme.of(context).textTheme.headlineSmall ?? const TextStyle(fontSize: 24),
                child: const Text('Calm Mode'),
              ),
              const SizedBox(height: 8),
              Text(
                'Listening deeply to understand your baby\'s needs...',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
