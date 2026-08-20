library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'core_card.dart';
import 'slots.dart';
import 'ui_role.dart';

enum CoreListAxis {

  auto,

  vertical,
}

enum CoreListVariant {

  divided,

  cards,

  plain,
}

@immutable
class CoreList extends StatelessWidget implements UiRoleProvider {

  const CoreList({
    super.key,
    required this.items,
    this.header,
    this.footer,
    this.axis = CoreListAxis.auto,
    this.variant = CoreListVariant.divided,
    this.semanticLabel,
    this.excludeSemantics = false,
  });

  final List<Widget> items;

  final Widget? header;

  final Widget? footer;

  final CoreListAxis axis;

  final CoreListVariant variant;

  final String? semanticLabel;

  final bool excludeSemantics;

  @override
  UiRole get uiRole => UiRole.list;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int columns = _resolveColumnCount(breakpoint);
    final double padding = breakpoint.padding(tokens.spacing);
    final double gap = tokens.spacing.spacingS;

    final Map<String, Widget> wrappedSlots = wrapSlotMap(
      <String, Widget?>{
        if (header != null) 'header': header,
        if (footer != null) 'footer': footer,
      },
      excludeSemantics: excludeSemantics,
    );

    final List<Widget> decoratedItems = _decorateItems();
    final Widget itemsBlock = columns > 1
        ? _buildGrid(decoratedItems, columns: columns, gap: gap)
        : _buildVerticalStack(decoratedItems, gap: gap, tokens: tokens);

    final List<Widget> columnChildren = <Widget>[
      if (wrappedSlots['header'] case final Widget h) ...<Widget>[
        h,
        SizedBox(height: gap),
      ],
      itemsBlock,
      if (wrappedSlots['footer'] case final Widget f) ...<Widget>[
        SizedBox(height: gap),
        f,
      ],
    ];

    final Widget body = Padding(
      padding: EdgeInsetsDirectional.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: columnChildren,
      ),
    );

    final Widget scoped = UiRoleScope(role: UiRole.list, child: body);

    if (excludeSemantics || semanticLabel == null) {
      return scoped;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: scoped,
    );
  }

  int _resolveColumnCount(CoreBreakpoint breakpoint) =>
      axis == CoreListAxis.vertical
          ? 1
          : switch (breakpoint) {
              CoreBreakpoint.compact => 1,
              CoreBreakpoint.medium => 2,
              CoreBreakpoint.expanded || CoreBreakpoint.large => 3,
            };

  List<Widget> _decorateItems() {
    if (variant == CoreListVariant.cards) {
      return <Widget>[
        for (final Widget item in items) CoreCard(content: item),
      ];
    }
    return List<Widget>.unmodifiable(items);
  }

  Widget _buildVerticalStack(
    List<Widget> decoratedItems, {
    required double gap,
    required CoreDesignTokens tokens,
  }) {
    final Widget spacer = _interItemSpacing(gap, tokens);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < decoratedItems.length; i++) ...<Widget>[
          if (i > 0) spacer,
          decoratedItems[i],
        ],
      ],
    );
  }

  Widget _buildGrid(
    List<Widget> decoratedItems, {
    required int columns,
    required double gap,
  }) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final Widget item in decoratedItems)
              SizedBox(width: itemWidth, child: item),
          ],
        );
      },
    );
  }

  Widget _interItemSpacing(double gap, CoreDesignTokens tokens) {
    if (variant != CoreListVariant.divided) {
      return SizedBox(height: gap);
    }
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: gap / 2),
      child: Container(
        height: tokens.border.borderWidthThin,
        color: tokens.colors.outline,
      ),
    );
  }
}
