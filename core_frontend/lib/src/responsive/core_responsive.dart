import 'package:flutter/widgets.dart';

import 'core_breakpoint.dart';

@immutable
class CoreResponsive<T> {

  const CoreResponsive({
    this.compact,
    this.medium,
    this.expanded,
    this.large,
    required this.defaultValue,
  });

  factory CoreResponsive.all(T value) =>
      CoreResponsive<T>(defaultValue: value);

  final T? compact;

  final T? medium;

  final T? expanded;

  final T? large;

  final T defaultValue;

  T resolve(BuildContext context) {
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    switch (breakpoint) {
      case CoreBreakpoint.compact:
        return compact ?? defaultValue;
      case CoreBreakpoint.medium:
        return medium ?? defaultValue;
      case CoreBreakpoint.expanded:
        return expanded ?? defaultValue;
      case CoreBreakpoint.large:
        return large ?? defaultValue;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CoreResponsive<T> &&
        other.compact == compact &&
        other.medium == medium &&
        other.expanded == expanded &&
        other.large == large &&
        other.defaultValue == defaultValue;
  }

  @override
  int get hashCode => Object.hash(
        compact,
        medium,
        expanded,
        large,
        defaultValue,
      );
}
