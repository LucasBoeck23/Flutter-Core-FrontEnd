import 'package:core_frontend/core_frontend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

class _AlwaysFalseStore extends SharedPreferencesStorePlatform {
  final Map<String, Object> _data = <String, Object>{};

  @override
  Future<bool> clear() async => false;

  @override
  Future<bool> clearWithPrefix(String prefix) async => false;

  @override
  Future<bool> clearWithParameters(ClearParameters parameters) async => false;

  @override
  Future<Map<String, Object>> getAll() async => _data;

  @override
  Future<Map<String, Object>> getAllWithPrefix(String prefix) async => _data;

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async => _data;

  @override
  Future<bool> remove(String key) async => false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      false;
}

void main() {
  setUp(() {
    SharedPreferencesStorePlatform.instance =
        InMemorySharedPreferencesStore.empty();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('CoreSharedPreferencesStorageAdapter', () {
    test('read retorna mapa vazio quando não há chave salva', () async {
      const CoreStorageAdapter adapter =
          CoreSharedPreferencesStorageAdapter();
      final Map<String, Object?> read = await adapter.read();
      expect(read, isEmpty);
    });

    test('write seguido de read recupera o mesmo conteúdo', () async {
      const CoreStorageAdapter adapter =
          CoreSharedPreferencesStorageAdapter();
      await adapter.write(<String, Object?>{
        'themeMode': 'dark',
        'fontScale': 1.2,
      });
      final Map<String, Object?> read = await adapter.read();
      expect(read['themeMode'], 'dark');
      expect(read['fontScale'], 1.2);
    });

    test('read lança quando payload não é JSON object', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        CoreSharedPreferencesStorageAdapter.storageKey: '"isso é uma string"',
      });
      const CoreStorageAdapter adapter =
          CoreSharedPreferencesStorageAdapter();
      expect(adapter.read(), throwsA(isA<Exception>()));
    });

    test('write lança quando setString retorna false', () async {
      SharedPreferencesStorePlatform.instance = _AlwaysFalseStore();
      const CoreStorageAdapter adapter =
          CoreSharedPreferencesStorageAdapter();
      expect(
        adapter.write(<String, Object?>{'k': 'v'}),
        throwsA(isA<Exception>()),
      );
    });
  });
}
