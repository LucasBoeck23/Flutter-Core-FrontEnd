library;

import 'package:flutter/material.dart';

import '../../components/ui_role.dart';
import '../../responsive/core_breakpoint.dart';
import '../core_layout_context.dart';
import '../core_layout_preset.dart';
import '../layout_helpers.dart';

final class WizardFlowLayoutPreset extends CoreLayoutPreset {
  const WizardFlowLayoutPreset() : super(name: 'wizard_flow');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    if (ctx.roles.isEmpty && ctx.slots.isEmpty) {
      return compactRoleFallback(ctx);
    }
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<Widget>? progress = ctx.roles[UiRole.progress];
    final List<Widget>? actions = ctx.roles[UiRole.actions];
    final List<Widget>? footer = ctx.roles[UiRole.footer];
    final List<Widget> bodyWidgets = flattenContentRoles(ctx);

    return Column(
      children: <Widget>[
        if (progress != null && progress.isNotEmpty)
          Material(
            color: scheme.surface,
            elevation: ctx.tokens.elevation.elevationLow,
            child: Padding(
              padding: EdgeInsetsDirectional.all(pad),
              child: stackVertical(progress, pad),
            ),
          ),
        Expanded(
          child: bodyWidgets.isEmpty
              ? const SizedBox.shrink()
              : SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: joinWithGap(bodyWidgets, pad),
                  ),
                ),
        ),
        if (footer != null && footer.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: pad),
            child: stackVertical(footer, pad),
          ),
        if (actions != null && actions.isNotEmpty)
          Material(
            color: scheme.surface,
            elevation: ctx.tokens.elevation.elevationMedium,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(pad),
                  child: stackVertical(actions, pad),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
