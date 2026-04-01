import 'package:cry_sense/app.dart';
import 'package:cry_sense/core/services/injection_container.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(const CrySenseApp());
}
