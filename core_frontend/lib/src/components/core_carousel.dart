library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'ui_role.dart';

class CoreCarousel extends StatelessWidget implements UiRoleProvider {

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
  UiRole get uiRole => UiRole.carousel;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int visibleItems = _visibleItemsFor(breakpoint);
    final double padding = breakpoint.padding(tokens.spacing);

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
    return switch (breakpoint) {
      CoreBreakpoint.compact => 1,
      CoreBreakpoint.medium => 2,
      CoreBreakpoint.expanded || CoreBreakpoint.large => 3,
    };
  }
}
