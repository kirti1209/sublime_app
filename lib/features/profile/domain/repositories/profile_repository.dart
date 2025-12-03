import '../entities/form_schema.dart';
import '../entities/profile_draft.dart';

abstract class ProfileRepository {
  Future<FormSchema> getFormSchema();

  Future<ProfileDraft?> getDraft();

  Future<void> saveDraft(ProfileDraft draft);

  Future<void> submitProfile(ProfileDraft draft);
}
