import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'core_storage_adapter.dart';

class CoreSharedPreferencesStorageAdapter implements CoreStorageAdapter {

  const CoreSharedPreferencesStorageAdapter();

  static const String storageKey = 'core_frontend.configurator_state';

  @override
  Future<Map<String, Object?>> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(storageKey);
    if (raw == null) {
      return <String, Object?>{};
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is Map<String, Object?>) {
      return decoded;
    }
    throw Exception(
      'Persisted Configurator_State payload at "$storageKey" is not a JSON '
      'object.',
    );
  }

  @override
  Future<void> write(Map<String, Object?> state) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(state);
    final bool ok = await prefs.setString(storageKey, encoded);
    if (!ok) {
      throw Exception(
        'SharedPreferences.setString returned false while writing '
        'Configurator_State to "$storageKey".',
      );
    }
  }
}
