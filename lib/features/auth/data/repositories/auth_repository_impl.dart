import 'package:cry_sense/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:cry_sense/features/auth/domain/entities/auth_user.dart';
import 'package:cry_sense/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    return _localDataSource.login(email: email, password: password);
  }

  @override
  Future<AuthUser> signup({required String name, required String email, required String password}) {
    return _localDataSource.signup(name: name, email: email, password: password);
  }

  @override
  Future<void> logout() {
    return _localDataSource.logout();
  }
}
