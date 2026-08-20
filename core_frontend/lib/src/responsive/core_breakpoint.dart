library;

import 'package:flutter/widgets.dart';

import '../design_tokens/spacing_tokens.dart';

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

  double padding(SpacingTokens spacing) {
    switch (this) {
      case CoreBreakpoint.compact:
        return spacing.spacingS;
      case CoreBreakpoint.medium:
        return spacing.spacingM;
      case CoreBreakpoint.expanded:
      case CoreBreakpoint.large:
        return spacing.spacingL;
    }
  }

  bool get isWide =>
      this == CoreBreakpoint.expanded || this == CoreBreakpoint.large;
}
