import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => context.read<CryDetectionProvider>().startRecording());
  }

  Future<void> _stop() async {
    final provider = context.read<CryDetectionProvider>();
    await provider.stopRecording();
    if (!mounted) {
      return;
    }

    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
      return;
    }

    Navigator.pushReplacementNamed(context, AppRoutes.processing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recording')),
      body: Center(
        child: Consumer<CryDetectionProvider>(
          builder: (_, provider, __) {
            final minutes = (provider.seconds ~/ 60).toString().padLeft(2, '0');
            final seconds = (provider.seconds % 60).toString().padLeft(2, '0');
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(radius: 72, child: Icon(Icons.mic_rounded, size: 56)),
                const SizedBox(height: 24),
                Text('$minutes:$seconds', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
                const SizedBox(height: 20),
                Container(
                  width: 240,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  child: const Text('Waveform preview'),
                ),
                const SizedBox(height: 30),
                FilledButton.icon(
                  onPressed: _stop,
                  icon: const Icon(Icons.stop_circle_rounded),
                  label: const Text('Stop'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
