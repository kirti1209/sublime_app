import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/form_schema.dart';
import '../../domain/entities/profile_draft.dart';

class ProfileLocalDataSource {
  ProfileLocalDataSource({
    required SharedPreferences sharedPreferences,
    AssetBundle? bundle,
  })  : _preferences = sharedPreferences,
        _bundle = bundle ?? rootBundle;

  final SharedPreferences _preferences;
  final AssetBundle _bundle;

  static const _schemaKey = 'profile_schema';
  static const _draftKey = 'profile_draft';

  Future<FormSchema?> getCachedSchema() async {
    final jsonString = _preferences.getString(_schemaKey);
    if (jsonString == null) return null;
    return FormSchema.fromJson(jsonString);
  }

  Future<void> cacheSchema(FormSchema schema) async {
    await _preferences.setString(_schemaKey, schema.toJson());
  }

  Future<FormSchema> seedSchemaFromAsset() async {
    final raw = await _bundle.loadString('asset/Assingment JSON.json');
    final List<dynamic> data = json.decode(raw) as List<dynamic>;
    final Map<String, dynamic> schema = data.first as Map<String, dynamic>;
    return FormSchema.fromMap(schema);
  }

  Future<ProfileDraft?> getDraft() async {
    final jsonString = _preferences.getString(_draftKey);
    if (jsonString == null) return null;
    return ProfileDraft.fromJson(jsonString);
  }

  Future<void> saveDraft(ProfileDraft draft) async {
    await _preferences.setString(_draftKey, draft.toJson());
  }

  Future<void> clearDraft() async {
    await _preferences.remove(_draftKey);
  }
}
