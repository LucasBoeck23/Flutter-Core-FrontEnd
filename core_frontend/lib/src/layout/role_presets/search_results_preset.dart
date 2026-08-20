library;

import 'package:flutter/material.dart';

import '../../components/ui_role.dart';
import '../../responsive/core_breakpoint.dart';
import '../../util/app_strings.dart';
import '../core_layout_context.dart';
import '../core_layout_preset.dart';
import '../layout_helpers.dart';

final class SearchResultsLayoutPreset extends CoreLayoutPreset {
  const SearchResultsLayoutPreset() : super(name: 'search_results');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<Widget>? searchBar = ctx.roles[UiRole.searchBar];
    final List<Widget> resultWidgets = flattenContentRoles(ctx);
    final List<Widget>? actions = ctx.roles[UiRole.actions];
    final List<Widget>? footer = ctx.roles[UiRole.footer];

    final Widget results = resultWidgets.isEmpty
        ? Center(
            child: Padding(
              padding: EdgeInsetsDirectional.all(pad * 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.search_off,
                    size: 56,
                    color: scheme.onSurface.withValues(alpha: 0.4),
                  ),
                  SizedBox(height: pad),
                  Text(
                    AppStrings.searchEmptyTitle,
                    style: ctx.tokens.typography.titleMedium.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          )
        : SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: joinWithGap(resultWidgets, pad),
            ),
          );

    return Column(
      children: <Widget>[
        if (searchBar != null && searchBar.isNotEmpty)
          Material(
            color: scheme.surface,
            elevation: ctx.tokens.elevation.elevationLow,
            child: Padding(
              padding: EdgeInsetsDirectional.all(pad),
              child: stackVertical(searchBar, pad),
            ),
          ),
        Expanded(child: results),
        if (actions != null && actions.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.all(pad),
            child: stackVertical(actions, pad),
          ),
        if (footer != null && footer.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: pad),
            child: stackVertical(footer, pad),
          ),
      ],
    );
  }
}
