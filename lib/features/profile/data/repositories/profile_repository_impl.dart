import '../../domain/entities/form_schema.dart';
import '../../domain/entities/profile_draft.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileLocalDataSource localDataSource,
    required ProfileRemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  final ProfileLocalDataSource _localDataSource;
  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<FormSchema> getFormSchema() async {
    try {
      final schema = await _remoteDataSource.fetchSchema();
      await _localDataSource.cacheSchema(schema);
      return schema;
    } catch (error) {
      final cached = await _localDataSource.getCachedSchema();
      if (cached != null) return cached;
      final seeded = await _localDataSource.seedSchemaFromAsset();
      await _localDataSource.cacheSchema(seeded);
      return seeded;
    }
  }

  @override
  Future<ProfileDraft?> getDraft() {
    return _localDataSource.getDraft();
  }

  @override
  Future<void> saveDraft(ProfileDraft draft) {
    return _localDataSource.saveDraft(draft);
  }

  @override
  Future<void> submitProfile(ProfileDraft draft) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    await _localDataSource.clearDraft();
  }
}
