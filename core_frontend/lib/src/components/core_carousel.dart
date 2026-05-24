library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';

class CoreCarousel extends StatelessWidget {

  const CoreCarousel({
    super.key,
    required this.items,
    this.semanticLabel,
    this.excludeSemantics = false,
  });

  final List<Widget> items;

  final String? semanticLabel;

  final bool excludeSemantics;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int visibleItems = _visibleItemsFor(breakpoint);
    final double padding = _paddingFor(breakpoint, tokens);

    final Widget carousel = Padding(
      padding: EdgeInsetsDirectional.all(padding),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double itemWidth = constraints.maxWidth / visibleItems;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) {
              return SizedBox(
                width: itemWidth,
                child: items[index],
              );
            },
          );
        },
      ),
    );

    if (semanticLabel != null && !excludeSemantics) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: carousel,
      );
    }
    return carousel;
  }

  static int _visibleItemsFor(CoreBreakpoint breakpoint) {
    switch (breakpoint) {
      case CoreBreakpoint.compact:
        return 1;
      case CoreBreakpoint.medium:
        return 2;
      case CoreBreakpoint.expanded:
      case CoreBreakpoint.large:
        return 3;
    }
  }

  static double _paddingFor(
    CoreBreakpoint breakpoint,
    CoreDesignTokens tokens,
  ) {
    switch (breakpoint) {
      case CoreBreakpoint.compact:
        return tokens.spacing.spacingS;
      case CoreBreakpoint.medium:
        return tokens.spacing.spacingM;
      case CoreBreakpoint.expanded:
      case CoreBreakpoint.large:
        return tokens.spacing.spacingL;
    }
  }
}
