library;

import 'package:flutter/material.dart';

import '../../components/ui_role.dart';
import '../../responsive/core_breakpoint.dart';
import '../../util/app_strings.dart';
import '../core_layout_context.dart';
import '../core_layout_preset.dart';
import '../layout_helpers.dart';

final class TabbedLayoutPreset extends CoreLayoutPreset {
  const TabbedLayoutPreset() : super(name: 'tabbed_layout');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<({UiRole role, List<Widget> widgets})> tabs =
        <({UiRole role, List<Widget> widgets})>[
      for (final UiRole role in contentRoles)
        if (ctx.roles[role] case final List<Widget> w when w.isNotEmpty)
          (role: role, widgets: w),
    ];

    if (tabs.isEmpty) {
      return compactRoleFallback(ctx);
    }

    final List<Widget>? actions = ctx.roles[UiRole.actions];
    final List<Widget>? footer = ctx.roles[UiRole.footer];

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: <Widget>[
          Material(
            color: scheme.surface,
            elevation: ctx.tokens.elevation.elevationNone,
            child: TabBar(
              isScrollable: !ctx.breakpoint.isWide,
              tabs: <Widget>[
                for (final ({UiRole role, List<Widget> widgets}) tab in tabs)
                  Tab(text: AppStrings.tabLabelForRole(tab.role)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: <Widget>[
                for (final ({UiRole role, List<Widget> widgets}) tab in tabs)
                  SingleChildScrollView(
                    padding: EdgeInsetsDirectional.all(pad),
                    child: stackVertical(tab.widgets, pad),
                  ),
              ],
            ),
          ),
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
      ),
    );
  }
}
