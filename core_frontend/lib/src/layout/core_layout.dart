library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../components/ui_role.dart';
import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import '../util/app_colors.dart';
import 'core_layout_context.dart';
import 'core_layout_preset.dart';

typedef CoreLayoutBuilder = Widget? Function(
  BuildContext context,
  CoreLayoutContext layoutCtx,
);

class CoreLayout extends StatelessWidget {

  const CoreLayout({
    super.key,
    this.preset,
    this.builder,
    this.slots = const <String, Widget>{},
    this.children = const <Widget>[],
  }) : assert(
          (preset != null) ^ (builder != null),
          'CoreLayout requires exactly one of `preset` or `builder` to be '
          'provided.',
        );

  final CoreLayoutPreset? preset;
  final CoreLayoutBuilder? builder;

  final Map<String, Widget> slots;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreLayoutContext layoutCtx = (
      breakpoint: breakpoint,
      tokens: tokens,
      slots: slots,
      roles: _groupByRole(children),
    );

    final CoreLayoutPreset? preset = this.preset;
    if (preset != null) {
      return preset.render(context, layoutCtx);
    }

    final Widget? result = builder!(context, layoutCtx);
    if (result != null) {
      return result;
    }
    if (kReleaseMode) {
      return const SizedBox.shrink();
    }
    return const _CoreLayoutBuilderPlaceholder();
  }

  static Map<UiRole, List<Widget>> _groupByRole(List<Widget> children) {
    if (children.isEmpty) {
      return const <UiRole, List<Widget>>{};
    }
    final Map<UiRole, List<Widget>> grouped = <UiRole, List<Widget>>{};
    for (final Widget child in children) {
      final UiRole role = child is UiRoleProvider
          ? (child as UiRoleProvider).uiRole
          : UiRole.body;
      grouped.putIfAbsent(role, () => <Widget>[]).add(child);
    }
    return grouped;
  }
}

class _CoreLayoutBuilderPlaceholder extends StatelessWidget {
  const _CoreLayoutBuilderPlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orangeDebugTransparent,
        border: Border.all(color: AppColors.orangeDebug, width: 2),
      ),
      child: const Padding(
        padding: EdgeInsetsDirectional.all(16),
        child: Text(
          'CoreLayout: builder returned null.',
          style: TextStyle(
            color: AppColors.orangeDebug,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
