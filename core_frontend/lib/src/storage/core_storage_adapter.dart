import 'package:flutter/foundation.dart';

@immutable
abstract class CoreStorageAdapter {

  const CoreStorageAdapter();

  Future<Map<String, Object?>> read();

  Future<void> write(Map<String, Object?> state);
}
