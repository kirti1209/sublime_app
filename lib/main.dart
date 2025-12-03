import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/history/data/repositories/history_repository_impl.dart';
import 'features/history/domain/repositories/history_repository.dart';
import 'features/login/data/repositories/auth_repository_impl.dart';
import 'features/login/domain/repositories/auth_repository.dart';
import 'features/profile/data/datasources/profile_local_data_source.dart';
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  final profileLocalDataSource = ProfileLocalDataSource(
    sharedPreferences: sharedPreferences,
  );

  final profileRemoteDataSource = MockProfileRemoteDataSource();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SharedPreferences>.value(value: sharedPreferences),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              AuthRepositoryImpl(sharedPreferences: sharedPreferences),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => ProfileRepositoryImpl(
            localDataSource: profileLocalDataSource,
            remoteDataSource: profileRemoteDataSource,
          ),
        ),
        RepositoryProvider<HistoryRepository>(
          create: (_) =>
              HistoryRepositoryImpl(sharedPreferences: sharedPreferences),
        ),
      ],
      child: const SublimeApp(),
    ),
  );
}
