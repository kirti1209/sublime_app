part of 'history_bloc.dart';

enum HistoryStatus {
  initial,
  loading,
  success,
  failure,
}

class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.entries = const [],
    this.errorMessage,
  });

  final HistoryStatus status;
  final List<HistoryEntry> entries;
  final String? errorMessage;

  HistoryState copyWith({
    HistoryStatus? status,
    List<HistoryEntry>? entries,
    String? errorMessage,
  }) {
    return HistoryState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, entries, errorMessage];
}
