import 'package:cry_sense/features/cry_detection/data/models/prediction_history_model.dart';
import 'package:cry_sense/features/profile/data/models/profile_data_model.dart';
import 'package:cry_sense/features/profile/data/models/settings_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveBoxes {
  const HiveBoxes._();

  static const String predictionHistory = 'prediction_history';
  static const String profileData = 'profile_data';
  static const String settings = 'settings';
}

class LocalStorageService {
  Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await Future.wait([
      Hive.openBox<PredictionHistoryModel>(HiveBoxes.predictionHistory),
      Hive.openBox<ProfileDataModel>(HiveBoxes.profileData),
      Hive.openBox<SettingsModel>(HiveBoxes.settings),
    ]);
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PredictionHistoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ProfileDataModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(SettingsModelAdapter());
    }
  }

  Box<PredictionHistoryModel> get historyBox =>
      Hive.box<PredictionHistoryModel>(HiveBoxes.predictionHistory);

  Box<ProfileDataModel> get profileBox =>
      Hive.box<ProfileDataModel>(HiveBoxes.profileData);

  Box<SettingsModel> get settingsBox =>
      Hive.box<SettingsModel>(HiveBoxes.settings);
}
