import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/entities/parent_profile.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_baby_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_dark_mode_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_notifications_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_onboarding_status_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_parent_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_baby_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_baby_profile_with_onboarding_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_parent_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/update_dark_mode_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/update_notifications_usecase.dart';
import 'package:flutter/foundation.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(
    this._getParentProfileUseCase,
    this._getBabyProfileUseCase,
    this._saveParentProfileUseCase,
    this._saveBabyProfileUseCase,
    this._saveBabyProfileWithOnboardingUseCase,
    this._updateNotificationsUseCase,
    this._getNotificationsUseCase,
    this._updateDarkModeUseCase,
    this._getDarkModeUseCase,
    this._getOnboardingStatusUseCase,
  );

  final GetParentProfileUseCase _getParentProfileUseCase;
  final GetBabyProfileUseCase _getBabyProfileUseCase;
  final SaveParentProfileUseCase _saveParentProfileUseCase;
  final SaveBabyProfileUseCase _saveBabyProfileUseCase;
  final SaveBabyProfileWithOnboardingUseCase _saveBabyProfileWithOnboardingUseCase;
  final UpdateNotificationsUseCase _updateNotificationsUseCase;
  final GetNotificationsUseCase _getNotificationsUseCase;
  final UpdateDarkModeUseCase _updateDarkModeUseCase;
  final GetDarkModeUseCase _getDarkModeUseCase;
  final GetOnboardingStatusUseCase _getOnboardingStatusUseCase;

  ParentProfile _parentProfile = const ParentProfile(name: 'Parent', email: 'parent@crysense.app');
  BabyProfile _babyProfile = const BabyProfile(name: 'Baby', ageMonths: 6);
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _onboardingCompleted = false;

  ParentProfile get parentProfile => _parentProfile;
  BabyProfile get babyProfile => _babyProfile;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkModeEnabled => _darkModeEnabled;
  bool get onboardingCompleted => _onboardingCompleted;

  Future<void> load() async {
    _parentProfile = await _getParentProfileUseCase();
    _babyProfile = await _getBabyProfileUseCase();
    _notificationsEnabled = await _getNotificationsUseCase();
    _darkModeEnabled = await _getDarkModeUseCase();
    _onboardingCompleted = await _getOnboardingStatusUseCase();
    notifyListeners();
  }

  Future<void> saveParent(String name, String email) async {
    final profile = ParentProfile(name: name, email: email);
    await _saveParentProfileUseCase(profile);
    _parentProfile = profile;
    notifyListeners();
  }

  Future<void> saveBaby(String name, int ageMonths, double? weightKg, [String? imagePath]) async {
    final profile = BabyProfile(name: name, ageMonths: ageMonths, weightKg: weightKg, imagePath: imagePath);
    await _saveBabyProfileUseCase(profile);
    _babyProfile = profile;
    notifyListeners();
  }

  Future<void> saveBabyWithOnboarding(String name, int ageMonths, double? weightKg, [String? imagePath]) async {
    final profile = BabyProfile(name: name, ageMonths: ageMonths, weightKg: weightKg, imagePath: imagePath);
    await _saveBabyProfileWithOnboardingUseCase(profile);
    _babyProfile = profile;
    notifyListeners();
  }

  Future<void> setNotifications(bool enabled) async {
    await _updateNotificationsUseCase(enabled);
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    await _updateDarkModeUseCase(enabled);
    _darkModeEnabled = enabled;
    notifyListeners();
  }
}
