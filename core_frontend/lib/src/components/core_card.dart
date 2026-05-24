library;

import 'package:flutter/material.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'slots.dart';

enum CoreCardVariant {
  /// Surface elevada com sombra. Mantém borda outline para visibilidade.
  elevated,

  /// Surface plana sem sombra. Mantém borda outline para visibilidade.
  filled,

  /// Surface plana com borda outline. Sem sombra.
  outlined,
}

@immutable
class CoreCard extends StatelessWidget {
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
  final Widget? actions;
  final CoreCardVariant variant;
  final String? semanticLabel;
  final bool excludeSemantics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final EdgeInsetsDirectional padding = _resolvePadding(tokens, breakpoint);

    final Map<String, Widget> wrappedSlots = wrapSlotMap(
      <String, Widget?>{
        'leading': leading,
        'title': _wrapTitle(title),
        'subtitle': _wrapSubtitle(subtitle),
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
    final double value = switch (breakpoint) {
      CoreBreakpoint.compact => tokens.spacing.spacingS,
      CoreBreakpoint.medium => tokens.spacing.spacingM,
      CoreBreakpoint.expanded || CoreBreakpoint.large => tokens.spacing.spacingL,
    };
    return EdgeInsetsDirectional.all(value);
  }

  Widget? _wrapTitle(Widget? title) {
    if (title == null || title is! Text) {
      return title;
    }
    return DefaultTextStyle.merge(
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      softWrap: false,
      child: title,
    );
  }

  Widget? _wrapSubtitle(Widget? subtitle) {
    if (subtitle == null || subtitle is! Text) {
      return subtitle;
    }
    return DefaultTextStyle.merge(
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
      child: subtitle,
    );
  }

  Widget? _wrapActions(Widget? actions) {
    if (actions == null) {
      return null;
    }
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[actions],
    );
  }

  Widget _buildSurface(CoreDesignTokens tokens, Widget body) {
    final BorderRadius borderRadius =
        BorderRadius.circular(tokens.radius.radiusM);

    // Decisão arquitetural (testada): TODAS as variants têm a mesma borda
    // outline visível para garantir que o card sempre seja perceptível
    // independente do modo de tema. Variants diferem apenas em `elevation`
    // (sombra Material). Para mudar a borda, atualize os testes em
    // `test/components/core_card_border_test.dart` e justifique.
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
