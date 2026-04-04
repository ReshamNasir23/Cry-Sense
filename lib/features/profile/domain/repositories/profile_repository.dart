import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/entities/parent_profile.dart';

abstract class ProfileRepository {
  Future<ParentProfile> getParentProfile();
  Future<BabyProfile> getBabyProfile();
  Future<void> saveParentProfile(ParentProfile profile);
  Future<void> saveBabyProfile(BabyProfile profile);
  Future<void> saveBabyProfileWithOnboarding(BabyProfile profile);
  Future<bool> getNotificationsEnabled();
  Future<void> setNotificationsEnabled(bool enabled);
  Future<bool> getDarkModeEnabled();
  Future<void> setDarkModeEnabled(bool enabled);
  Future<bool> isOnboardingCompleted();
}
