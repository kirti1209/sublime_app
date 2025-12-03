import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/history/domain/repositories/history_repository.dart';
import 'features/history/presentation/bloc/history_bloc.dart';
import 'features/history/presentation/pages/history_page.dart';
import 'features/login/domain/repositories/auth_repository.dart';
import 'features/login/domain/usecases/login_usecases.dart';
import 'features/login/presentation/bloc/login_bloc.dart';
import 'features/login/presentation/pages/login_page.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/profile_usecases.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const profile = '/profile';
  static const history = '/history';
}

class SublimeApp extends StatelessWidget {
  const SublimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sublime HR',
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return MaterialPageRoute<void>(
              builder: (_) => const SplashPage(),
            );
          case AppRoutes.login:
            return MaterialPageRoute<void>(
              builder: (ctx) {
                final repository = RepositoryProvider.of<AuthRepository>(ctx);
                return BlocProvider(
                  create: (_) => LoginBloc(
                    loginUseCase: LoginUseCase(repository),
                    checkLoginStatusUseCase:
                        CheckLoginStatusUseCase(repository),
                    logoutUseCase: LogoutUseCase(repository),
                  ),
                  child: const LoginPage(),
                );
              },
            );
          case AppRoutes.profile:
            return MaterialPageRoute<void>(
              builder: (ctx) {
                final repository =
                    RepositoryProvider.of<ProfileRepository>(ctx);
                final historyRepository =
                    RepositoryProvider.of<HistoryRepository>(ctx);
                return BlocProvider(
                  create: (_) => ProfileBloc(
                    getProfileSchema: GetProfileSchema(repository),
                    getProfileDraft: GetProfileDraft(repository),
                    saveProfileDraft: SaveProfileDraft(repository),
                    submitProfile: SubmitProfile(repository),
                    historyRepository: historyRepository,
                  )..add(const ProfileStarted()),
                  child: const ProfilePage(),
                );
              },
            );
          case AppRoutes.history:
            return MaterialPageRoute<void>(
              builder: (ctx) {
                final repository =
                    RepositoryProvider.of<HistoryRepository>(ctx);
                return BlocProvider(
                  create: (_) => HistoryBloc(repository: repository)
                    ..add(const HistoryStarted()),
                  child: const HistoryPage(),
                );
              },
            );
          default:
            return MaterialPageRoute<void>(
              builder: (_) => const SplashPage(),
            );
        }
      },
    );
  }
}
