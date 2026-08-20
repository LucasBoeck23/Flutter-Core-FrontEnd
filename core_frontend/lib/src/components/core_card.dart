library;

import 'package:flutter/material.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'slots.dart';
import 'ui_role.dart';

enum CoreCardVariant {

  elevated,

  filled,

  outlined,
}

@immutable
class CoreCard extends StatelessWidget implements UiRoleProvider {
  const CoreCard({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.content,
    this.trailing,
    this.actions,
    this.variant = CoreCardVariant.elevated,
    this.semanticLabel,
    this.excludeSemantics = false,
    this.onTap,
  });

  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? content;
  final Widget? trailing;
  final List<Widget>? actions;
  final CoreCardVariant variant;
  final String? semanticLabel;
  final bool excludeSemantics;
  final VoidCallback? onTap;

  @override
  UiRole get uiRole => UiRole.card;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);

    final UiRole? parentRole = UiRoleScope.maybeOf(context);
    final bool insideCollection =
        parentRole == UiRole.list || parentRole == UiRole.grid;
    final EdgeInsetsDirectional padding = insideCollection
        ? EdgeInsetsDirectional.zero
        : _resolvePadding(tokens, breakpoint);

    final Map<String, Widget> wrappedSlots = wrapSlotMap(
      <String, Widget?>{
        'leading': leading,
        'title': title,
        'subtitle': subtitle,
        'content': content,
        'trailing': trailing,
        'actions': _wrapActions(actions),
      },
      excludeSemantics: excludeSemantics,
    );

    final Widget body = _CoreCardLayout(
      padding: padding,
      gap: tokens.spacing.spacingS,
      slots: wrappedSlots,
    );

    final Widget surface = _buildSurface(tokens, body);
    final Widget sized = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: surface,
    );

    if (excludeSemantics || semanticLabel == null) {
      return sized;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: sized,
    );
  }

  EdgeInsetsDirectional _resolvePadding(
    CoreDesignTokens tokens,
    CoreBreakpoint breakpoint,
  ) {
    return EdgeInsetsDirectional.all(breakpoint.padding(tokens.spacing));
  }

  Widget? _wrapActions(List<Widget>? actions) {
    if (actions == null || actions.isEmpty) {
      return null;
    }
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
  }

  Widget _buildSurface(CoreDesignTokens tokens, Widget body) {
    final BorderRadius borderRadius =
        BorderRadius.circular(tokens.radius.radiusM);

    final BorderSide outlineSide = BorderSide(
      color: tokens.colors.outline,
      width: tokens.border.borderWidthThin,
    );

    final double elevation = switch (variant) {
      CoreCardVariant.elevated => tokens.elevation.elevationLow,
      CoreCardVariant.filled => tokens.elevation.elevationNone,
      CoreCardVariant.outlined => tokens.elevation.elevationNone,
    };

    return Material(
      type: MaterialType.card,
      color: tokens.colors.surface,
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: outlineSide,
      ),
      clipBehavior: Clip.antiAlias,
      child: _wrapInkWell(body, borderRadius),
    );
  }

  Widget _wrapInkWell(Widget body, BorderRadius borderRadius) {
    if (onTap == null) {
      return body;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: body,
    );
  }
}

class _CoreCardLayout extends StatelessWidget {
  const _CoreCardLayout({
    required this.padding,
    required this.gap,
    required this.slots,
  });

  final EdgeInsetsDirectional padding;
  final double gap;
  final Map<String, Widget> slots;

  @override
  Widget build(BuildContext context) {
    final Widget? leadingChild = slots['leading'];
    final Widget? titleChild = slots['title'];
    final Widget? subtitleChild = slots['subtitle'];
    final Widget? contentChild = slots['content'];
    final Widget? trailingChild = slots['trailing'];
    final Widget? actionsChild = slots['actions'];

    final List<Widget> textColumnChildren = <Widget>[
      ?titleChild,
      if (subtitleChild != null) ...<Widget>[
        SizedBox(height: gap / 2),
        subtitleChild,
      ],
      if (contentChild != null) ...<Widget>[
        SizedBox(height: gap),
        contentChild,
      ],
    ];

    final List<Widget> headerRowChildren = <Widget>[
      if (leadingChild != null) ...<Widget>[
        leadingChild,
        SizedBox(width: gap),
      ],
      if (textColumnChildren.isNotEmpty)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: textColumnChildren,
          ),
        ),
      if (trailingChild != null) ...<Widget>[
        SizedBox(width: gap),
        trailingChild,
      ],
    ];

    final List<Widget> columnChildren = <Widget>[
      if (headerRowChildren.isNotEmpty)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: headerRowChildren,
        ),
      if (actionsChild != null) ...<Widget>[
        SizedBox(height: gap),
        actionsChild,
      ],
    ];

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: columnChildren,
      ),
    );
  }
}
