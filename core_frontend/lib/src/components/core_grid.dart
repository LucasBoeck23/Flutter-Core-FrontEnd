library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'ui_role.dart';

class CoreGrid extends StatelessWidget implements UiRoleProvider {

  const CoreGrid({
    super.key,
    required this.children,
    this.semanticLabel,
    this.excludeSemantics = false,
  });

  final List<Widget> children;

  final String? semanticLabel;

  final bool excludeSemantics;

  @override
  UiRole get uiRole => UiRole.grid;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);

    final int crossAxisCount = switch (breakpoint) {
      CoreBreakpoint.compact => 2,
      CoreBreakpoint.medium => 3,
      CoreBreakpoint.expanded => 4,
      CoreBreakpoint.large => 6,
    };

    final double outerPadding = breakpoint.padding(tokens.spacing);

    final Widget grid = GridView.count(
      crossAxisCount: crossAxisCount,
      padding: EdgeInsetsDirectional.all(outerPadding),
      mainAxisSpacing: tokens.spacing.spacingS,
      crossAxisSpacing: tokens.spacing.spacingS,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );

    if (semanticLabel != null && !excludeSemantics) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: grid,
      );
    }

    return grid;
  }
}
