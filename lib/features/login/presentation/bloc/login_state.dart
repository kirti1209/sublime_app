part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.errorMessage,
    this.isLoggedIn = false,
  });

  final LoginStatus status;
  final String? errorMessage;
  final bool isLoggedIn;

  LoginState copyWith({
    LoginStatus? status,
    String? errorMessage,
    bool? isLoggedIn,
  }) {
    return LoginState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, isLoggedIn];
}
