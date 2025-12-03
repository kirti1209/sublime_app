part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class LoginStatusRequested extends LoginEvent {
  const LoginStatusRequested();
}

class LoginLoggedOut extends LoginEvent {
  const LoginLoggedOut();
}
