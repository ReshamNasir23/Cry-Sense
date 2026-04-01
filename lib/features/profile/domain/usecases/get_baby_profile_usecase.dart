import 'package:cry_sense/features/profile/domain/entities/baby_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class GetBabyProfileUseCase {
  const GetBabyProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<BabyProfile> call() => _repository.getBabyProfile();
}
