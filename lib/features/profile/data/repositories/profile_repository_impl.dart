import 'package:cry_sense/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:cry_sense/features/profile/data/models/profile_data_model.dart';
import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/entities/parent_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._localDataSource);

  final ProfileLocalDataSource _localDataSource;

  @override
  Future<BabyProfile> getBabyProfile() async {
    final data = await _localDataSource.getProfileData();
    if (data == null) {
      return const BabyProfile(name: 'Baby', ageMonths: 6);
    }
    return BabyProfile(
      name: data.babyName,
      ageMonths: data.babyAgeMonths,
      weightKg: data.babyWeightKg,
      imagePath: data.babyImagePath,
    );
  }

  @override
  Future<bool> getNotificationsEnabled() => _localDataSource.notificationsEnabled();

  @override
  Future<bool> getDarkModeEnabled() => _localDataSource.darkModeEnabled();

  @override
  Future<ParentProfile> getParentProfile() async {
    final data = await _localDataSource.getProfileData();
    if (data == null) {
      return const ParentProfile(name: 'Parent', email: 'parent@crysense.app');
    }
    return ParentProfile(name: data.parentName, email: data.parentEmail);
  }

  @override
  Future<void> saveBabyProfile(BabyProfile profile) async {
    final parent = await getParentProfile();
    final current = await _localDataSource.getProfileData();
    await _localDataSource.saveProfileData(
      ProfileDataModel(
        parentName: parent.name,
        parentEmail: parent.email,
        babyName: profile.name,
        babyAgeMonths: profile.ageMonths,
        babyWeightKg: profile.weightKg,
        babyImagePath: profile.imagePath,
        onboardingCompleted: current?.onboardingCompleted ?? false,
      ),
    );
  }

  @override
  Future<void> saveBabyProfileWithOnboarding(BabyProfile profile) async {
    final parent = await getParentProfile();
    await _localDataSource.saveProfileData(
      ProfileDataModel(
        parentName: parent.name,
        parentEmail: parent.email,
        babyName: profile.name,
        babyAgeMonths: profile.ageMonths,
        babyWeightKg: profile.weightKg,
        babyImagePath: profile.imagePath,
        onboardingCompleted: true,
      ),
    );
  }

  @override
  Future<void> saveParentProfile(ParentProfile profile) async {
    final baby = await getBabyProfile();
    await _localDataSource.saveProfileData(
      ProfileDataModel(
        parentName: profile.name,
        parentEmail: profile.email,
        babyName: baby.name,
        babyAgeMonths: baby.ageMonths,
        babyWeightKg: baby.weightKg,
      ),
    );
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) {
    return _localDataSource.setNotificationsEnabled(enabled);
  }

  @override
  Future<void> setDarkModeEnabled(bool enabled) {
    return _localDataSource.setDarkModeEnabled(enabled);
  }

  @override
  Future<bool> isOnboardingCompleted() {
    return _localDataSource.isOnboardingCompleted();
  }
}
