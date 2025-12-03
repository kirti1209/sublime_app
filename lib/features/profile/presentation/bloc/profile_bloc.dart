import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../history/domain/entities/history_entry.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../domain/entities/form_schema.dart';
import '../../domain/entities/profile_draft.dart';
import '../../domain/usecases/profile_usecases.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required GetProfileSchema getProfileSchema,
    required GetProfileDraft getProfileDraft,
    required SaveProfileDraft saveProfileDraft,
    required SubmitProfile submitProfile,
    HistoryRepository? historyRepository,
  })  : _getProfileSchema = getProfileSchema,
        _getProfileDraft = getProfileDraft,
        _saveProfileDraft = saveProfileDraft,
        _submitProfile = submitProfile,
        _historyRepository = historyRepository,
        super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileFieldChanged>(_onFieldChanged);
    on<ProfileChildFieldChanged>(_onChildFieldChanged);
    on<ProfileChildEntryAdded>(_onChildEntryAdded);
    on<ProfileChildEntryRemoved>(_onChildEntryRemoved);
    on<ProfileSubmitted>(_onSubmitted);
  }

  final GetProfileSchema _getProfileSchema;
  final GetProfileDraft _getProfileDraft;
  final SaveProfileDraft _saveProfileDraft;
  final SubmitProfile _submitProfile;
  final HistoryRepository? _historyRepository;

  Future<void> _onStarted(
      ProfileStarted event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading, errorMessage: null));
    try {
      final schema = await _getProfileSchema();
      final draft = await _getProfileDraft();
      final initialFields = _buildFieldValues(schema, draft);
      final initialChildValues = _buildChildValues(schema, draft);
      emit(state.copyWith(
        status: ProfileStatus.success,
        schema: schema,
        fieldValues: initialFields,
        childValues: initialChildValues,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: 'Unable to load profile configuration.',
      ));
    }
  }

  Future<void> _onFieldChanged(
    ProfileFieldChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final updated = Map<String, dynamic>.from(state.fieldValues)
      ..[event.fieldName] = event.value;
    emit(state.copyWith(fieldValues: updated));
    await _persistDraft(updated, state.childValues);
  }

  Future<void> _onChildFieldChanged(
    ProfileChildFieldChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final childList = List<Map<String, dynamic>>.from(
      state.childValues[event.childKey] ?? [<String, dynamic>{}],
    );
    while (childList.length <= event.index) {
      childList.add(<String, dynamic>{});
    }
    final entry = Map<String, dynamic>.from(childList[event.index])
      ..[event.fieldName] = event.value;
    childList[event.index] = entry;

    final updatedChildValues =
        Map<String, List<Map<String, dynamic>>>.from(state.childValues)
          ..[event.childKey] = childList;

    emit(state.copyWith(childValues: updatedChildValues));
    await _persistDraft(state.fieldValues, updatedChildValues);
  }

  Future<void> _onChildEntryAdded(
    ProfileChildEntryAdded event,
    Emitter<ProfileState> emit,
  ) async {
    final childList = List<Map<String, dynamic>>.from(
      state.childValues[event.childKey] ?? <Map<String, dynamic>>[],
    )..add(<String, dynamic>{});

    final updatedChildValues =
        Map<String, List<Map<String, dynamic>>>.from(state.childValues)
          ..[event.childKey] = childList;

    emit(state.copyWith(childValues: updatedChildValues));
    await _persistDraft(state.fieldValues, updatedChildValues);
  }

  Future<void> _onChildEntryRemoved(
    ProfileChildEntryRemoved event,
    Emitter<ProfileState> emit,
  ) async {
    final childList = List<Map<String, dynamic>>.from(
      state.childValues[event.childKey] ?? <Map<String, dynamic>>[],
    );
    if (childList.length <= 1) return;
    childList.removeAt(event.index);

    final updatedChildValues =
        Map<String, List<Map<String, dynamic>>>.from(state.childValues)
          ..[event.childKey] = childList;

    emit(state.copyWith(childValues: updatedChildValues));
    await _persistDraft(state.fieldValues, updatedChildValues);
  }

  Future<void> _onSubmitted(
    ProfileSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.submitting, errorMessage: null));
    try {
      final draft = ProfileDraft(
        fieldValues: state.fieldValues,
        childValues: state.childValues,
      );
      await _submitProfile(draft);

      // Save to history
      if (_historyRepository != null) {
        final historyEntry = HistoryEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          submittedAt: DateTime.now(),
          fieldValues: draft.fieldValues,
          childValues: draft.childValues,
        );
        await _historyRepository.saveHistory(historyEntry);
      }

      final schema = state.schema;
      if (schema != null) {
        final resetFields = _buildFieldValues(schema, null);
        final resetChildValues = _buildChildValues(schema, null);
        emit(state.copyWith(
          status: ProfileStatus.submitSuccess,
          fieldValues: resetFields,
          childValues: resetChildValues,
        ));
      } else {
        emit(state.copyWith(status: ProfileStatus.submitSuccess));
      }
    } catch (_) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: 'Submission failed. Please retry.',
      ));
    }
  }

  Future<void> _persistDraft(
    Map<String, dynamic> fieldValues,
    Map<String, List<Map<String, dynamic>>> childValues,
  ) async {
    final copiedChildValues = childValues.map(
      (key, value) => MapEntry(
        key,
        value.map((entry) => Map<String, dynamic>.from(entry)).toList(),
      ),
    );
    final draft = ProfileDraft(
      fieldValues: Map<String, dynamic>.from(fieldValues),
      childValues: copiedChildValues,
    );
    await _saveProfileDraft(draft);
  }

  Map<String, dynamic> _buildFieldValues(
      FormSchema schema, ProfileDraft? draft) {
    final base = <String, dynamic>{
      for (final field in schema.fields) field.fieldName: null
    };
    if (draft == null) return base;
    base.addAll(draft.fieldValues);
    return base;
  }

  Map<String, List<Map<String, dynamic>>> _buildChildValues(
      FormSchema schema, ProfileDraft? draft) {
    final base = <String, List<Map<String, dynamic>>>{
      for (final child in schema.childSections)
        child.tableName: draft?.childValues[child.tableName] != null &&
                draft!.childValues[child.tableName]!.isNotEmpty
            ? draft.childValues[child.tableName]!
            : [<String, dynamic>{}]
    };
    if (draft == null) return base;
    for (final entry in draft.childValues.entries) {
      base[entry.key] = entry.value;
    }
    return base;
  }
}
