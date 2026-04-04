import 'package:cry_sense/core/services/local_storage_service.dart';
import 'package:cry_sense/features/profile/data/models/profile_data_model.dart';
import 'package:cry_sense/features/profile/data/models/settings_model.dart';

abstract class ProfileLocalDataSource {
  Future<ProfileDataModel?> getProfileData();
  Future<void> saveProfileData(ProfileDataModel model);
  Future<bool> notificationsEnabled();
  Future<void> setNotificationsEnabled(bool value);
  Future<bool> darkModeEnabled();
  Future<void> setDarkModeEnabled(bool value);
  Future<bool> isOnboardingCompleted();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  const ProfileLocalDataSourceImpl(this._storageService);

  final LocalStorageService _storageService;

  static const String _profileKey = 'profile_main';
  static const String _settingsKey = 'settings_main';

  @override
  Future<ProfileDataModel?> getProfileData() async {
    return _storageService.profileBox.get(_profileKey);
  }

  @override
  Future<bool> notificationsEnabled() async {
    return _storageService.settingsBox.get(_settingsKey)?.notificationsEnabled ?? true;
  }

  @override
  Future<bool> darkModeEnabled() async {
    return _storageService.settingsBox.get(_settingsKey)?.darkModeEnabled ?? false;
  }

  @override
  Future<void> saveProfileData(ProfileDataModel model) async {
    await _storageService.profileBox.put(_profileKey, model);
  }

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    final current = _storageService.settingsBox.get(_settingsKey);
    await _storageService.settingsBox.put(
      _settingsKey,
      SettingsModel(
        notificationsEnabled: value,
        darkModeEnabled: current?.darkModeEnabled ?? false,
      ),
    );
  }

  @override
  Future<void> setDarkModeEnabled(bool value) async {
    final current = _storageService.settingsBox.get(_settingsKey);
    await _storageService.settingsBox.put(
      _settingsKey,
      SettingsModel(
        notificationsEnabled: current?.notificationsEnabled ?? true,
        darkModeEnabled: value,
      ),
    );
  }

  @override
  Future<bool> isOnboardingCompleted() async {
    final data = await getProfileData();
    return data?.onboardingCompleted ?? false;
  }
}