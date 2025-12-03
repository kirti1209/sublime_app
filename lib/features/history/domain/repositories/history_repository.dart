import '../entities/history_entry.dart';

abstract class HistoryRepository {
  Future<List<HistoryEntry>> getAllHistory();
  Future<void> saveHistory(HistoryEntry entry);
  Future<void> clearHistory();
  Future<void> deleteHistoryEntry(String id);
}
