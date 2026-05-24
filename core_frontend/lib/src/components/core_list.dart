library;

import 'package:flutter/widgets.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'core_card.dart';
import 'slots.dart';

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
class CoreList extends StatelessWidget {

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
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int columns = _resolveColumnCount(breakpoint);
    final double padding = _paddingFor(breakpoint, tokens);
    final double gap = tokens.spacing.spacingS;

    final List<Widget> slotChildren = assembleSlots(
      <String, Widget?>{
        'header': header,
        'footer': footer,
      },
      excludeSemantics: excludeSemantics,
    );
    int slotCursor = 0;
    final Widget? headerChild =
        header != null ? slotChildren[slotCursor++] : null;
    final Widget? footerChild =
        footer != null ? slotChildren[slotCursor++] : null;

    final List<Widget> decoratedItems = _decorateItems(tokens);
    final Widget itemsBlock = columns > 1
        ? _buildGrid(decoratedItems, columns: columns, gap: gap, tokens: tokens)
        : _buildVerticalStack(decoratedItems, gap: gap, tokens: tokens);

    final List<Widget> columnChildren = <Widget>[
      if (headerChild != null) ...<Widget>[
        headerChild,
        SizedBox(height: gap),
      ],
      itemsBlock,
      if (footerChild != null) ...<Widget>[
        SizedBox(height: gap),
        footerChild,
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

    if (excludeSemantics || semanticLabel == null) {
      return body;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: body,
    );
  }

  int _resolveColumnCount(CoreBreakpoint breakpoint) {
    if (axis == CoreListAxis.vertical) {
      return 1;
    }
    switch (breakpoint) {
      case CoreBreakpoint.compact:
        return 1;
      case CoreBreakpoint.medium:
        return 2;
      case CoreBreakpoint.expanded:
        return 3;
      case CoreBreakpoint.large:
        return 4;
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

  List<Widget> _decorateItems(CoreDesignTokens tokens) {
    if (variant == CoreListVariant.cards) {
      return <Widget>[
        for (final Widget item in items)
          CoreCard(
            content: item,
          ),
      ];
    }
    return List<Widget>.unmodifiable(items);
  }

  Widget _buildVerticalStack(
    List<Widget> decoratedItems, {
    required double gap,
    required CoreDesignTokens tokens,
  }) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < decoratedItems.length; i++) {
      rows.add(decoratedItems[i]);
      if (i < decoratedItems.length - 1) {
        rows.add(_interItemSpacing(gap, tokens));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }

  Widget _buildGrid(
    List<Widget> decoratedItems, {
    required int columns,
    required double gap,
    required CoreDesignTokens tokens,
  }) {
    final List<Widget> rows = <Widget>[];
    for (int rowStart = 0;
        rowStart < decoratedItems.length;
        rowStart += columns) {
      final List<Widget> rowChildren = <Widget>[];
      for (int col = 0; col < columns; col++) {
        final int index = rowStart + col;
        final Widget cell = index < decoratedItems.length
            ? decoratedItems[index]
            : const SizedBox.shrink();
        if (col > 0) {
          rowChildren.add(SizedBox(width: gap));
        }
        rowChildren.add(Expanded(child: cell));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
      final bool hasNextRow = rowStart + columns < decoratedItems.length;
      if (hasNextRow) {
        rows.add(_interItemSpacing(gap, tokens));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: rows,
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
