import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required SharedPreferences sharedPreferences})
      : _preferences = sharedPreferences;

  static const _loggedInKey = 'auth_logged_in';
  static const _emailKey = 'auth_email';

  final SharedPreferences _preferences;

  @override
  Future<void> login({required String email, required String password}) async {
    // In lieu of a backend check, treat any non-empty credentials as success.
    if (email.isEmpty || password.isEmpty) {
      throw const AuthException('Please provide both email and password.');
    }

    await _preferences.setBool(_loggedInKey, true);
    await _preferences.setString(_emailKey, email);
  }

  @override
  Future<bool> isLoggedIn() async {
    return _preferences.getBool(_loggedInKey) ?? false;
  }

  @override
  Future<void> logout() async {
    await _preferences.setBool(_loggedInKey, false);
    await _preferences.remove(_emailKey);
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
