import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class SaveBabyProfileWithOnboardingUseCase {
  const SaveBabyProfileWithOnboardingUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(BabyProfile profile) => _repository.saveBabyProfileWithOnboarding(profile);
}
