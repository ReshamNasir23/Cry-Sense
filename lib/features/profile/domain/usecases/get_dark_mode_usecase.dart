import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class GetDarkModeUseCase {
  const GetDarkModeUseCase(this._repository);

  final ProfileRepository _repository;

  Future<bool> call() => _repository.getDarkModeEnabled();
}
