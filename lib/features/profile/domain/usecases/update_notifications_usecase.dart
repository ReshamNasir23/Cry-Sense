import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class UpdateNotificationsUseCase {
  const UpdateNotificationsUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(bool enabled) => _repository.setNotificationsEnabled(enabled);
}
