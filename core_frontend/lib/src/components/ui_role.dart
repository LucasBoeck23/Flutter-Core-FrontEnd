library;

import 'package:flutter/widgets.dart';

enum UiRole {

  header,

  hero,

  body,

  list,

  grid,

  carousel,

  card,

  actions,

  searchBar,

  progress,

  footer,

  shell,
}

abstract interface class UiRoleProvider {
  UiRole get uiRole;
}

class UiRoleScope extends InheritedWidget {
  const UiRoleScope({
    super.key,
    required this.role,
    required super.child,
  });

  final UiRole role;

  static UiRole? maybeOf(BuildContext context) {
    final UiRoleScope? scope = context
        .getInheritedWidgetOfExactType<UiRoleScope>();
    return scope?.role;
  }

  @override
  bool updateShouldNotify(UiRoleScope oldWidget) => oldWidget.role != role;
}
