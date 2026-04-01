import 'dart:async';

import 'package:cry_sense/features/auth/data/models/auth_user_model.dart';
import 'package:uuid/uuid.dart';

abstract class AuthLocalDataSource {
  Future<AuthUserModel> login({required String email, required String password});
  Future<AuthUserModel> signup({required String name, required String email, required String password});
  Future<void> logout();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<AuthUserModel> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return AuthUserModel(id: const Uuid().v4(), email: email, name: 'Parent User');
  }

  @override
  Future<AuthUserModel> signup({required String name, required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return AuthUserModel(id: const Uuid().v4(), email: email, name: name);
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
}
