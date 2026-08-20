import 'package:core_frontend/core_frontend.dart';

class InMemoryStorageAdapter extends CoreStorageAdapter {
  InMemoryStorageAdapter([Map<String, Object?>? initial])
      : _data = <String, Object?>{...?initial},
        super();

  final Map<String, Object?> _data;

  Map<String, Object?> get data => _data;

  @override
  Future<Map<String, Object?>> read() async =>
      Map<String, Object?>.unmodifiable(_data);

  @override
  Future<void> write(Map<String, Object?> state) async {
    _data
      ..clear()
      ..addAll(state);
  }
}
