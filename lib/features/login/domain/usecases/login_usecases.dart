import '../repositories/auth_repository.dart';

class LoginUseCase {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) {
    return _repository.login(email: email, password: password);
  }
}

class LogoutUseCase {
  LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() {
    return _repository.logout();
  }
}

class CheckLoginStatusUseCase {
  CheckLoginStatusUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> call() {
    return _repository.isLoggedIn();
  }
}
