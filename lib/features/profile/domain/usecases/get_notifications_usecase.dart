import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';

class GetNotificationsUseCase {
  const GetNotificationsUseCase(this._repository);

  final ProfileRepository _repository;

  Future<bool> call() => _repository.getNotificationsEnabled();
}
