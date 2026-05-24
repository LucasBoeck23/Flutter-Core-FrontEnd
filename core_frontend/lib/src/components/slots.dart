library;

import 'package:flutter/widgets.dart';

/// Embrulha um único slot com `Semantics(label: label)` quando
/// `excludeSemantics` é falso. Retorna `null` quando `child == null`.
Widget? wrapSlot({
  required String label,
  required Widget? child,
  bool excludeSemantics = false,
}) {
  if (child == null) {
    return null;
  }
  if (excludeSemantics) {
    return child;
  }
  return Semantics(
    container: true,
    label: label,
    child: child,
  );
}

/// Aplica [wrapSlot] em todos os slots de [slots], filtra os `null` e
/// preserva a ordem de inserção do mapa de entrada. Útil para componentes
/// que renderizam slots sequencialmente sem precisar acessar por chave.
List<Widget> assembleSlots(
  Map<String, Widget?> slots, {
  bool excludeSemantics = false,
}) {
  final List<Widget> children = <Widget>[];
  for (final MapEntry<String, Widget?> entry in slots.entries) {
    final Widget? wrapped = wrapSlot(
      label: entry.key,
      child: entry.value,
      excludeSemantics: excludeSemantics,
    );
    if (wrapped != null) {
      children.add(wrapped);
    }
  }
  return children;
}

/// Como [assembleSlots], mas retorna um `Map<String, Widget>` com apenas
/// os slots não-nulos. Útil quando o componente precisa acessar slots
/// **por chave** (não por posição) — evita acoplamento à ordem de iteração
/// do mapa de entrada.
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
    if (wrapped != null) {
      result[entry.key] = wrapped;
    }
  }
  return result;
}
