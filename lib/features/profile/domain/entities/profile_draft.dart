import 'dart:convert';

class ProfileDraft {
  ProfileDraft({
    required this.fieldValues,
    required this.childValues,
  });

  final Map<String, dynamic> fieldValues;
  final Map<String, List<Map<String, dynamic>>> childValues;

  factory ProfileDraft.empty(List<String> fieldNames, List<String> childKeys) {
    return ProfileDraft(
      fieldValues: {for (final name in fieldNames) name: null},
      childValues: {
        for (final key in childKeys) key: [<String, dynamic>{}]
      },
    );
  }

  ProfileDraft copyWith({
    Map<String, dynamic>? fieldValues,
    Map<String, List<Map<String, dynamic>>>? childValues,
  }) {
    return ProfileDraft(
      fieldValues: fieldValues ?? this.fieldValues,
      childValues: childValues ?? this.childValues,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fieldValues': fieldValues,
      'childValues': childValues,
    };
  }

  String toJson() => json.encode(toMap());

  factory ProfileDraft.fromJson(String source) {
    final map = json.decode(source) as Map<String, dynamic>;
    final fieldValues = Map<String, dynamic>.from(map['fieldValues'] as Map);
    final childValuesRaw = Map<String, dynamic>.from(map['childValues'] as Map);

    final childValues = childValuesRaw.map(
      (key, value) => MapEntry<String, List<Map<String, dynamic>>>(
        key,
        (value as List<dynamic>)
            .map((dynamic item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      ),
    );

    return ProfileDraft(fieldValues: fieldValues, childValues: childValues);
  }
}
