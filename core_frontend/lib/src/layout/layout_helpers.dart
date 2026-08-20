library;

import 'package:flutter/widgets.dart';

import '../components/ui_role.dart';
import '../responsive/core_breakpoint.dart';
import 'core_layout_context.dart';

const List<UiRole> contentRoles = <UiRole>[
  UiRole.header,
  UiRole.hero,
  UiRole.body,
  UiRole.carousel,
  UiRole.grid,
  UiRole.list,
  UiRole.card,
];

const List<UiRole> canonicalCompactRoleOrder = <UiRole>[
  UiRole.searchBar,
  UiRole.progress,
  UiRole.header,
  UiRole.hero,
  UiRole.body,
  UiRole.carousel,
  UiRole.grid,
  UiRole.list,
  UiRole.card,
  UiRole.actions,
  UiRole.footer,
];

const List<String> canonicalCompactSlotOrder = <String>[
  'header',
  'hero',
  'sidebar',
  'master',
  'primary',
  'secondary',
  'detail',
  'footer',
];

Widget stackVertical(List<Widget>? items, double gap) {
  if (items == null || items.isEmpty) return const SizedBox.shrink();
  if (items.length == 1) return items.first;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (int i = 0; i < items.length; i++) ...<Widget>[
        if (i > 0) SizedBox(height: gap),
        items[i],
      ],
    ],
  );
}

List<Widget> flattenContentRoles(CoreLayoutContext ctx) {
  final List<Widget> flat = <Widget>[];
  for (final UiRole role in contentRoles) {
    final List<Widget>? widgets = ctx.roles[role];
    if (widgets != null) flat.addAll(widgets);
  }
  return flat;
}

Widget compactRoleFallback(CoreLayoutContext ctx) {
  final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
  final List<Widget> stacks = <Widget>[
    for (final UiRole role in canonicalCompactRoleOrder)
      if (ctx.roles[role] case final List<Widget> w when w.isNotEmpty)
        stackVertical(w, pad),
  ];
  return paddedColumn(pad: pad, children: joinWithGap(stacks, pad));
}

Widget paddedColumn({
  required double pad,
  required List<Widget> children,
  CrossAxisAlignment crossAxis = CrossAxisAlignment.stretch,
}) {
  if (children.isEmpty) return const SizedBox.shrink();
  return Padding(
    padding: EdgeInsetsDirectional.all(pad),
    child: Column(
      crossAxisAlignment: crossAxis,
      mainAxisSize: MainAxisSize.min,
      children: children,
    ),
  );
}

List<Widget> joinWithGap(List<Widget> items, double gap) {
  if (items.length <= 1) return items;
  return <Widget>[
    for (int i = 0; i < items.length; i++) ...<Widget>[
      if (i > 0) SizedBox(height: gap),
      items[i],
    ],
  ];
}
