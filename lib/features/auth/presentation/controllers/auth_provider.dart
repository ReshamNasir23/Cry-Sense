import 'package:cry_sense/features/auth/domain/entities/auth_user.dart';
import 'package:cry_sense/features/auth/domain/usecases/login_usecase.dart';
import 'package:cry_sense/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._loginUseCase, this._signupUseCase);

  final LoginUseCase _loginUseCase;
  final SignupUseCase _signupUseCase;

  bool _isLoading = false;
  String? _error;
  AuthUser? _user;

  bool get isLoading => _isLoading;
  String? get error => _error;
  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _error = null;
    try {
      _user = await _loginUseCase(email: email, password: password);
      return true;
    } catch (_) {
      _error = 'Failed to login. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signup({required String name, required String email, required String password}) async {
    _setLoading(true);
    _error = null;
    try {
      _user = await _signupUseCase(name: name, email: email, password: password);
      return true;
    } catch (_) {
      _error = 'Failed to signup. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
