import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/entities/form_schema.dart';

abstract class ProfileRemoteDataSource {
  Future<FormSchema> fetchSchema();
}

class MockProfileRemoteDataSource implements ProfileRemoteDataSource {
  MockProfileRemoteDataSource({AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  final Map<String, List<Map<String, String>>> _mockDropdownValues = {
    'jobId': [
      {'value': '1', 'label': 'Flutter Developer'},
      {'value': '2', 'label': 'QA Engineer'},
      {'value': '3', 'label': 'Product Manager'},
    ],
    'designationId': [
      {'value': '1', 'label': 'Associate'},
      {'value': '2', 'label': 'Senior'},
      {'value': '3', 'label': 'Lead'},
    ],
    'profileStatus': [
      {'value': 'open', 'label': 'Open'},
      {'value': 'in_review', 'label': 'In Review'},
      {'value': 'closed', 'label': 'Closed'},
    ],
    'countryId': [
      {'value': 'IN', 'label': 'India'},
      {'value': 'US', 'label': 'United States'},
      {'value': 'UK', 'label': 'United Kingdom'},
    ],
    'stateId': [
      {'value': 'MH', 'label': 'Maharashtra'},
      {'value': 'DL', 'label': 'Delhi'},
      {'value': 'KA', 'label': 'Karnataka'},
    ],
    'cityId': [
      {'value': 'MUM', 'label': 'Mumbai'},
      {'value': 'BLR', 'label': 'Bengaluru'},
      {'value': 'PUN', 'label': 'Pune'},
    ],
    'refEmployeeDesignationId': [
      {'value': '1', 'label': 'Consultant'},
      {'value': '2', 'label': 'Manager'},
    ],
    'educationLevel': [
      {'value': 'bachelors', 'label': 'Bachelors'},
      {'value': 'masters', 'label': 'Masters'},
      {'value': 'phd', 'label': 'PhD'},
    ],
  };

  @override
  Future<FormSchema> fetchSchema() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final raw = await _bundle.loadString('asset/Assingment JSON.json');
    final payload = json.decode(raw) as List<dynamic>;
    final schemaMap = _injectDropdowns(
        Map<String, dynamic>.from(payload.first as Map<String, dynamic>));
    return FormSchema.fromMap(schemaMap);
  }

  Map<String, dynamic> _injectDropdowns(Map<String, dynamic> schemaMap) {
    void patchFields(List<dynamic>? fields) {
      if (fields == null) return;
      for (final dynamic item in fields) {
        final field = item as Map<String, dynamic>;
        final fieldName = field['fieldname'] as String?;
        final existing = field['dropDownValues'] as List<dynamic>?;
        if ((field['controlname'] == 'dropdown') &&
            (existing == null || existing.isEmpty) &&
            fieldName != null &&
            _mockDropdownValues.containsKey(fieldName)) {
          field['dropDownValues'] = _mockDropdownValues[fieldName];
        }
      }
    }

    patchFields(schemaMap['fields'] as List<dynamic>?);

    final childSections = schemaMap['child'] as List<dynamic>?;
    if (childSections != null) {
      for (final dynamic section in childSections) {
        final sectionMap = section as Map<String, dynamic>;
        patchFields(sectionMap['fields'] as List<dynamic>?);
      }
    }

    return schemaMap;
  }
}
