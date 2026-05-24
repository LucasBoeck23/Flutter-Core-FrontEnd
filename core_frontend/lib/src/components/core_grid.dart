library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';

class CoreGrid extends StatelessWidget {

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
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);

    final int crossAxisCount = switch (breakpoint) {
      CoreBreakpoint.compact => 2,
      CoreBreakpoint.medium => 4,
      CoreBreakpoint.expanded => 8,
      CoreBreakpoint.large => 12,
    };

    final double outerPadding = switch (breakpoint) {
      CoreBreakpoint.compact => tokens.spacing.spacingS,
      CoreBreakpoint.medium => tokens.spacing.spacingM,
      CoreBreakpoint.expanded => tokens.spacing.spacingL,
      CoreBreakpoint.large => tokens.spacing.spacingL,
    };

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
