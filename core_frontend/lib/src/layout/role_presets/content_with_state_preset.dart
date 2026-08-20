library;

import 'package:flutter/material.dart';

import '../../components/ui_role.dart';
import '../../responsive/core_breakpoint.dart';
import '../../util/app_strings.dart';
import '../core_layout_context.dart';
import '../core_layout_preset.dart';
import '../layout_helpers.dart';

final class ContentWithStateLayoutPreset extends CoreLayoutPreset {
  const ContentWithStateLayoutPreset() : super(name: 'content_with_state');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<Widget> contentWidgets = flattenContentRoles(ctx);
    final List<Widget>? actions = ctx.roles[UiRole.actions];
    final List<Widget>? footer = ctx.roles[UiRole.footer];

    if (contentWidgets.isEmpty &&
        (actions?.isEmpty ?? true) &&
        (footer?.isEmpty ?? true)) {
      return Center(
        child: Padding(
          padding: EdgeInsetsDirectional.all(pad * 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.inbox_outlined,
                size: 64,
                color: scheme.onSurface.withValues(alpha: 0.4),
              ),
              SizedBox(height: pad),
              Text(
                AppStrings.emptyStateTitle,
                style: ctx.tokens.typography.titleMedium.copyWith(
                  color: scheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: pad / 2),
              Text(
                AppStrings.emptyStateMessage,
                style: ctx.tokens.typography.bodyMedium.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ...joinWithGap(contentWidgets, pad),
          if (actions != null && actions.isNotEmpty) ...<Widget>[
            SizedBox(height: pad),
            stackVertical(actions, pad),
          ],
          if (footer != null && footer.isNotEmpty) ...<Widget>[
            SizedBox(height: pad),
            stackVertical(footer, pad),
          ],
        ],
      ),
    );
  }
}
