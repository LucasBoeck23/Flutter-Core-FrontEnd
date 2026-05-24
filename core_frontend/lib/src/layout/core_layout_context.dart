library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';

typedef CoreLayoutContext = ({
  CoreBreakpoint breakpoint,
  CoreDesignTokens tokens,
  Map<String, Widget> slots,
});
