import 'dart:convert';

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.submittedAt,
    required this.fieldValues,
    required this.childValues,
  });

  final String id;
  final DateTime submittedAt;
  final Map<String, dynamic> fieldValues;
  final Map<String, List<Map<String, dynamic>>> childValues;

  String get displayName {
    final firstName = fieldValues['FirstName']?.toString() ?? '';
    final lastName = fieldValues['LastName']?.toString() ?? '';
    final email = fieldValues['emailAddress']?.toString() ?? '';
    if (firstName.isNotEmpty || lastName.isNotEmpty) {
      return '${firstName.trim()} ${lastName.trim()}'.trim();
    }
    return email.isNotEmpty ? email : 'Profile Submission';
  }

  String get displayJob {
    return fieldValues['jobId']?.toString() ?? 'N/A';
  }

  String get displayEmail {
    return fieldValues['emailAddress']?.toString() ?? 'N/A';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'submittedAt': submittedAt.toIso8601String(),
      'fieldValues': fieldValues,
      'childValues': childValues,
    };
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map) {
    final childValuesRaw = Map<String, dynamic>.from(map['childValues'] as Map);
    final childValues = childValuesRaw.map(
      (key, value) => MapEntry<String, List<Map<String, dynamic>>>(
        key,
        (value as List<dynamic>)
            .map((dynamic item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      ),
    );

    return HistoryEntry(
      id: map['id'] as String,
      submittedAt: DateTime.parse(map['submittedAt'] as String),
      fieldValues: Map<String, dynamic>.from(map['fieldValues'] as Map),
      childValues: childValues,
    );
  }

  String toJson() => json.encode(toMap());

  factory HistoryEntry.fromJson(String source) =>
      HistoryEntry.fromMap(json.decode(source) as Map<String, dynamic>);
}
