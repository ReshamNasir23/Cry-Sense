import 'package:cry_sense/features/profile/domain/entities/parent_profile.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class GetParentProfileUseCase {
  const GetParentProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<ParentProfile> call() => _repository.getParentProfile();
}
