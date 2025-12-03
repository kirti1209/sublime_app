part of 'profile_bloc.dart';

enum ProfileStatus {
  initial,
  loading,
  success,
  failure,
  submitting,
  submitSuccess
}

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.schema,
    this.fieldValues = const {},
    this.childValues = const {},
    this.errorMessage,
  });

  final ProfileStatus status;
  final FormSchema? schema;
  final Map<String, dynamic> fieldValues;
  final Map<String, List<Map<String, dynamic>>> childValues;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    FormSchema? schema,
    Map<String, dynamic>? fieldValues,
    Map<String, List<Map<String, dynamic>>>? childValues,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      schema: schema ?? this.schema,
      fieldValues: fieldValues ?? this.fieldValues,
      childValues: childValues ?? this.childValues,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, schema, fieldValues, childValues, errorMessage];
}
