part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

class ProfileFieldChanged extends ProfileEvent {
  const ProfileFieldChanged({required this.fieldName, required this.value});

  final String fieldName;
  final dynamic value;

  @override
  List<Object?> get props => [fieldName, value];
}

class ProfileChildFieldChanged extends ProfileEvent {
  const ProfileChildFieldChanged({
    required this.childKey,
    required this.index,
    required this.fieldName,
    required this.value,
  });

  final String childKey;
  final int index;
  final String fieldName;
  final dynamic value;

  @override
  List<Object?> get props => [childKey, index, fieldName, value];
}

class ProfileChildEntryAdded extends ProfileEvent {
  const ProfileChildEntryAdded(this.childKey);

  final String childKey;

  @override
  List<Object?> get props => [childKey];
}

class ProfileChildEntryRemoved extends ProfileEvent {
  const ProfileChildEntryRemoved({required this.childKey, required this.index});

  final String childKey;
  final int index;

  @override
  List<Object?> get props => [childKey, index];
}

class ProfileSubmitted extends ProfileEvent {
  const ProfileSubmitted();
}
