import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/login_usecases.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckLoginStatusUseCase checkLoginStatusUseCase,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _checkLoginStatusUseCase = checkLoginStatusUseCase,
        super(const LoginState()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginStatusRequested>(_onLoginStatusRequested);
    on<LoginLoggedOut>(_onLoggedOut);
  }

  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckLoginStatusUseCase _checkLoginStatusUseCase;

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));
    try {
      await _loginUseCase(email: event.email, password: event.password);
      emit(state.copyWith(status: LoginStatus.success, isLoggedIn: true));
    } on AuthException catch (error) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: error.message,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Unable to login. Please try again.',
      ));
    }
  }

  Future<void> _onLoginStatusRequested(
    LoginStatusRequested event,
    Emitter<LoginState> emit,
  ) async {
    final loggedIn = await _checkLoginStatusUseCase();
    emit(state.copyWith(isLoggedIn: loggedIn));
  }

  Future<void> _onLoggedOut(
    LoginLoggedOut event,
    Emitter<LoginState> emit,
  ) async {
    await _logoutUseCase();
    emit(const LoginState());
  }
}
