import '../entities/form_schema.dart';
import '../entities/profile_draft.dart';
import '../repositories/profile_repository.dart';

class GetProfileSchema {
  GetProfileSchema(this._repository);

  final ProfileRepository _repository;

  Future<FormSchema> call() => _repository.getFormSchema();
}

class GetProfileDraft {
  GetProfileDraft(this._repository);

  final ProfileRepository _repository;

  Future<ProfileDraft?> call() => _repository.getDraft();
}

class SaveProfileDraft {
  SaveProfileDraft(this._repository);

  final ProfileRepository _repository;

  Future<void> call(ProfileDraft draft) => _repository.saveDraft(draft);
}

class SubmitProfile {
  SubmitProfile(this._repository);

  final ProfileRepository _repository;

  Future<void> call(ProfileDraft draft) => _repository.submitProfile(draft);
}
