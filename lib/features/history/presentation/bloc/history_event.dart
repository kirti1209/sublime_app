part of 'history_bloc.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryStarted extends HistoryEvent {
  const HistoryStarted();
}

class HistoryDeleted extends HistoryEvent {
  const HistoryDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class HistoryCleared extends HistoryEvent {
  const HistoryCleared();
}
