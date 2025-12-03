import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences;

  final SharedPreferences _sharedPreferences;
  static const String _historyKey = 'profile_submit_history';

  @override
  Future<List<HistoryEntry>> getAllHistory() async {
    final historyJson = _sharedPreferences.getString(_historyKey);
    if (historyJson == null || historyJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = json.decode(historyJson) as List<dynamic>;
      return decoded
          .map((item) => HistoryEntry.fromMap(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveHistory(HistoryEntry entry) async {
    final existing = await getAllHistory();
    final updated = [entry, ...existing];
    final jsonList = updated.map((e) => e.toMap()).toList();
    await _sharedPreferences.setString(_historyKey, json.encode(jsonList));
  }

  @override
  Future<void> clearHistory() async {
    await _sharedPreferences.remove(_historyKey);
  }

  @override
  Future<void> deleteHistoryEntry(String id) async {
    final existing = await getAllHistory();
    final updated = existing.where((entry) => entry.id != id).toList();
    final jsonList = updated.map((e) => e.toMap()).toList();
    await _sharedPreferences.setString(_historyKey, json.encode(jsonList));
  }
}
