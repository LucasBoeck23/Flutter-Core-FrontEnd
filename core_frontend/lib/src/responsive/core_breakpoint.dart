library;

import 'package:flutter/widgets.dart';

enum CoreBreakpoint {

  compact,

  medium,

  expanded,

  large,
}

CoreBreakpoint breakpointFromWidth(double w) => switch (w) {
      < 600 => CoreBreakpoint.compact,
      < 905 => CoreBreakpoint.medium,
      < 1240 => CoreBreakpoint.expanded,
      _ => CoreBreakpoint.large,
    };

extension CoreBreakpointX on CoreBreakpoint {

  static CoreBreakpoint of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return breakpointFromWidth(width);
  }
}
