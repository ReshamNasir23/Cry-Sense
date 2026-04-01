import 'package:cry_sense/features/profile/domain/entities/parent_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class SaveParentProfileUseCase {
  const SaveParentProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(ParentProfile profile) => _repository.saveParentProfile(profile);
}
