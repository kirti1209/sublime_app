import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';

part 'history_event.dart';
part 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({required HistoryRepository repository})
      : _repository = repository,
        super(const HistoryState()) {
    on<HistoryStarted>(_onStarted);
    on<HistoryDeleted>(_onDeleted);
    on<HistoryCleared>(_onCleared);
  }

  final HistoryRepository _repository;

  Future<void> _onStarted(
    HistoryStarted event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(status: HistoryStatus.loading));
    try {
      final entries = await _repository.getAllHistory();
      emit(state.copyWith(
        status: HistoryStatus.success,
        entries: entries,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: HistoryStatus.failure,
        errorMessage: 'Failed to load history',
      ));
    }
  }

  Future<void> _onDeleted(
    HistoryDeleted event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await _repository.deleteHistoryEntry(event.id);
      final entries = await _repository.getAllHistory();
      emit(state.copyWith(entries: entries));
    } catch (error) {
      emit(state.copyWith(
        errorMessage: 'Failed to delete entry',
      ));
    }
  }

  Future<void> _onCleared(
    HistoryCleared event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await _repository.clearHistory();
      emit(state.copyWith(entries: []));
    } catch (error) {
      emit(state.copyWith(
        errorMessage: 'Failed to clear history',
      ));
    }
  }
}
