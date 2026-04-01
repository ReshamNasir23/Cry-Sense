import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class SaveBabyProfileUseCase {
  const SaveBabyProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(BabyProfile profile) => _repository.saveBabyProfile(profile);
}
