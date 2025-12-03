import 'dart:convert';

class FormSchema {
  FormSchema({
    required this.tableName,
    required this.menuId,
    required this.fields,
    required this.childSections,
    required this.buttons,
    required this.requiresAttachment,
  });

  final String tableName;
  final String menuId;
  final List<FormFieldEntity> fields;
  final List<ChildSectionEntity> childSections;
  final List<FormButton> buttons;
  final bool requiresAttachment;

  Map<String, List<FormFieldEntity>> get sections {
    final Map<String, List<FormFieldEntity>> grouped = {};
    for (final field in fields) {
      final header = field.sectionHeader?.trim() ?? 'GENERAL';
      grouped.putIfAbsent(header, () => []).add(field);
    }
    for (final section in grouped.values) {
      section.sort((a, b) => a.ordering.compareTo(b.ordering));
    }
    return grouped;
  }

  factory FormSchema.fromMap(Map<String, dynamic> map) {
    final fields = (map['fields'] as List<dynamic>? ?? [])
        .map((dynamic item) =>
            FormFieldEntity.fromMap(item as Map<String, dynamic>))
        .toList();

    final children = (map['child'] as List<dynamic>? ?? [])
        .map((dynamic item) =>
            ChildSectionEntity.fromMap(item as Map<String, dynamic>))
        .toList();

    final buttons = (map['buttons'] as List<dynamic>? ?? [])
        .map((dynamic item) => FormButton.fromMap(item as Map<String, dynamic>))
        .toList();

    return FormSchema(
      tableName: map['tableName'] as String? ?? '',
      menuId: map['menuID'] as String? ?? '',
      fields: fields,
      childSections: children,
      buttons: buttons,
      requiresAttachment: map['isRequiredAttachment'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tableName': tableName,
      'menuID': menuId,
      'isRequiredAttachment': requiresAttachment,
      'fields': fields.map((e) => e.toMap()).toList(),
      'child': childSections.map((e) => e.toMap()).toList(),
      'buttons': buttons.map((e) => e.toMap()).toList(),
    };
  }

  String toJson() => json.encode(toMap());

  factory FormSchema.fromJson(String source) =>
      FormSchema.fromMap(json.decode(source) as Map<String, dynamic>);
}

class FormButton {
  FormButton({
    required this.name,
    required this.functionOnClick,
    required this.type,
  });

  final String name;
  final String? functionOnClick;
  final String type;

  factory FormButton.fromMap(Map<String, dynamic> map) {
    return FormButton(
      name: map['name'] as String? ?? '',
      functionOnClick: map['functionOnClick'] as String?,
      type: map['type'] as String? ?? 'button',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'functionOnClick': functionOnClick,
      'type': type,
    };
  }
}

class FormFieldEntity {
  FormFieldEntity({
    required this.fieldName,
    required this.label,
    required this.controlName,
    required this.type,
    required this.ordering,
    required this.isRequired,
    required this.isEditable,
    required this.sectionHeader,
    required this.sectionOrder,
    required this.options,
  });

  final String fieldName;
  final String label;
  final String controlName;
  final String type;
  final int ordering;
  final bool isRequired;
  final bool isEditable;
  final String? sectionHeader;
  final int? sectionOrder;
  final List<DropdownOption> options;

  factory FormFieldEntity.fromMap(Map<String, dynamic> map) {
    final options = (map['dropDownValues'] as List<dynamic>? ??
            map['data'] as List<dynamic>? ??
            [])
        .map((dynamic item) => DropdownOption.fromDynamic(item))
        .toList();

    return FormFieldEntity(
      fieldName: map['fieldname'] as String? ?? '',
      label: map['yourlabel'] as String? ?? '',
      controlName: map['controlname'] as String? ?? 'text',
      type: map['type'] as String? ?? 'string',
      ordering: map['ordering'] as int? ?? 0,
      isRequired: map['isRequired'] as bool? ?? false,
      isEditable: map['isEditable'] as bool? ?? true,
      sectionHeader: map['sectionHeader'] as String?,
      sectionOrder: map['sectionOrder'] as int?,
      options: options,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fieldname': fieldName,
      'yourlabel': label,
      'controlname': controlName,
      'type': type,
      'ordering': ordering,
      'isRequired': isRequired,
      'isEditable': isEditable,
      'sectionHeader': sectionHeader,
      'sectionOrder': sectionOrder,
      'dropDownValues': options.map((e) => e.toMap()).toList(),
    };
  }
}

class ChildSectionEntity {
  ChildSectionEntity({
    required this.tableName,
    required this.heading,
    required this.order,
    required this.fields,
  });

  final String tableName;
  final String heading;
  final int order;
  final List<FormFieldEntity> fields;

  factory ChildSectionEntity.fromMap(Map<String, dynamic> map) {
    final fields = (map['fields'] as List<dynamic>? ?? [])
        .map((dynamic item) =>
            FormFieldEntity.fromMap(item as Map<String, dynamic>))
        .toList();

    return ChildSectionEntity(
      tableName: map['tableName'] as String? ?? '',
      heading: map['childHeading'] as String? ?? 'Sub Section',
      order: map['childOrder'] as int? ?? 0,
      fields: fields,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tableName': tableName,
      'childHeading': heading,
      'childOrder': order,
      'fields': fields.map((e) => e.toMap()).toList(),
    };
  }
}

class DropdownOption {
  DropdownOption({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory DropdownOption.fromDynamic(dynamic item) {
    if (item is Map<String, dynamic>) {
      final value = item['value']?.toString() ??
          item['id']?.toString() ??
          item['name']?.toString() ??
          '';
      final label =
          item['label']?.toString() ?? item['name']?.toString() ?? value;
      return DropdownOption(value: value, label: label);
    }
    final value = item?.toString() ?? '';
    return DropdownOption(value: value, label: value);
  }

  Map<String, dynamic> toMap() => {'value': value, 'label': label};
}
