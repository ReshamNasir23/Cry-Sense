import 'package:cry_sense/features/auth/domain/entities/auth_user.dart';
import 'package:cry_sense/features/auth/domain/repositories/auth_repository.dart';

class SignupUseCase {
  const SignupUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call({required String name, required String email, required String password}) {
    return _repository.signup(name: name, email: email, password: password);
  }
}
