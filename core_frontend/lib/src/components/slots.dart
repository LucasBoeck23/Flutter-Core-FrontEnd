library;

import 'package:flutter/widgets.dart';

Widget? wrapSlot({
  required String label,
  required Widget? child,
  bool excludeSemantics = false,
}) {
  if (child == null) return null;
  if (excludeSemantics) return child;
  return Semantics(container: true, label: label, child: child);
}

Map<String, Widget> wrapSlotMap(
  Map<String, Widget?> slots, {
  bool excludeSemantics = false,
}) {
  final Map<String, Widget> result = <String, Widget>{};
  for (final MapEntry<String, Widget?> entry in slots.entries) {
    final Widget? wrapped = wrapSlot(
      label: entry.key,
      child: entry.value,
      excludeSemantics: excludeSemantics,
    );
    if (wrapped != null) result[entry.key] = wrapped;
  }
  return result;
}
