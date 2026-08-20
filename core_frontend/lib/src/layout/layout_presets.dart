library;

import 'package:flutter/widgets.dart';

import '../components/ui_role.dart';
import '../responsive/core_breakpoint.dart';
import 'core_layout_context.dart';
import 'core_layout_preset.dart';
import 'layout_helpers.dart';

Map<String, Widget> _slotsFromContext(CoreLayoutContext ctx) {
  if (ctx.slots.isNotEmpty) {
    return ctx.slots;
  }
  if (ctx.roles.isEmpty) {
    return const <String, Widget>{};
  }
  final double gap = ctx.breakpoint.padding(ctx.tokens.spacing);

  final List<Widget> primary = <Widget>[
    ...?ctx.roles[UiRole.body],
    ...?ctx.roles[UiRole.list],
    ...?ctx.roles[UiRole.grid],
    ...?ctx.roles[UiRole.carousel],
    ...?ctx.roles[UiRole.card],
  ];

  final List<Widget> footer = <Widget>[
    ...?ctx.roles[UiRole.actions],
    ...?ctx.roles[UiRole.footer],
  ];

  final Map<String, Widget> slots = <String, Widget>{};
  if (ctx.roles[UiRole.header]?.isNotEmpty ?? false) {
    slots['header'] = stackVertical(ctx.roles[UiRole.header], gap);
  }
  if (ctx.roles[UiRole.hero]?.isNotEmpty ?? false) {
    slots['hero'] = stackVertical(ctx.roles[UiRole.hero], gap);
  }
  if (primary.isNotEmpty) {
    slots['primary'] = stackVertical(primary, gap);
  }
  if (footer.isNotEmpty) {
    slots['footer'] = stackVertical(footer, gap);
  }
  return slots;
}

Widget _buildCompactStack(CoreLayoutContext ctx) {
  final Map<String, Widget> slots = _slotsFromContext(ctx);
  final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
  final List<Widget> presentSlots = <Widget>[
    for (final String name in canonicalCompactSlotOrder)
      if (slots[name] case final Widget w) w,
  ];
  return paddedColumn(pad: pad, children: joinWithGap(presentSlots, pad));
}

final class ClassicFeedLayoutPreset extends CoreLayoutPreset {
  const ClassicFeedLayoutPreset() : super(name: 'classic_feed');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    return _buildCompactStack(ctx);
  }
}

const double _kHeroListPrimaryMaxWidth = 1080;

final class HeroListLayoutPreset extends CoreLayoutPreset {
  const HeroListLayoutPreset() : super(name: 'hero_list');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final Map<String, Widget> slots = _slotsFromContext(ctx);
    final Widget? hero = slots['hero'];
    if (hero == null) return _buildCompactStack(ctx);

    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final Widget? header = slots['header'];
    final Widget? primary = slots['primary'];
    final Widget? footer = slots['footer'];

    final Widget? constrainedPrimary = primary == null
        ? null
        : ctx.breakpoint.isWide
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _kHeroListPrimaryMaxWidth,
                  ),
                  child: primary,
                ),
              )
            : primary;

    return paddedColumn(
      pad: pad,
      children: joinWithGap(
        <Widget>[
          ?header,
          hero,
          ?constrainedPrimary,
          ?footer,
        ],
        pad,
      ),
    );
  }
}

final class DashboardGridLayoutPreset extends CoreLayoutPreset {
  const DashboardGridLayoutPreset() : super(name: 'dashboard_grid');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final Map<String, Widget> slots = _slotsFromContext(ctx);
    final Widget? primary = slots['primary'];
    final Widget? secondary = slots['secondary'];

    if (!ctx.breakpoint.isWide || primary == null || secondary == null) {
      return _buildCompactStack(ctx);
    }

    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    return paddedColumn(
      pad: pad,
      children: joinWithGap(
        <Widget>[
          if (slots['header'] case final Widget h) h,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 2, child: primary),
              SizedBox(width: pad),
              Expanded(flex: 1, child: secondary),
            ],
          ),
          if (slots['footer'] case final Widget f) f,
        ],
        pad,
      ),
    );
  }
}

const double _kSidebarWidthExpanded = 280;
const double _kSidebarWidthLarge = 320;

final class SidebarContentLayoutPreset extends CoreLayoutPreset {
  const SidebarContentLayoutPreset() : super(name: 'sidebar_content');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final Map<String, Widget> slots = _slotsFromContext(ctx);
    final Widget? sidebar = slots['sidebar'];
    final Widget? primary = slots['primary'];

    if (!ctx.breakpoint.isWide || sidebar == null || primary == null) {
      return _buildCompactStack(ctx);
    }

    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final double sidebarWidth = ctx.breakpoint == CoreBreakpoint.large
        ? _kSidebarWidthLarge
        : _kSidebarWidthExpanded;

    return paddedColumn(
      pad: pad,
      children: joinWithGap(
        <Widget>[
          if (slots['header'] case final Widget h) h,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(width: sidebarWidth, child: sidebar),
              SizedBox(width: pad),
              Expanded(child: primary),
            ],
          ),
          if (slots['footer'] case final Widget f) f,
        ],
        pad,
      ),
    );
  }
}

final class MasterDetailLayoutPreset extends CoreLayoutPreset {
  const MasterDetailLayoutPreset() : super(name: 'master_detail');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final Map<String, Widget> slots = _slotsFromContext(ctx);
    final Widget? master = slots['master'];
    final Widget? detail = slots['detail'];
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);

    if (!ctx.breakpoint.isWide) {
      return paddedColumn(
        pad: pad,
        children: joinWithGap(
          <Widget>[
            if (slots['header'] case final Widget h) h,
            ?master,
            if (slots['footer'] case final Widget f) f,
          ],
          pad,
        ),
      );
    }

    if (master == null || detail == null) return _buildCompactStack(ctx);

    return paddedColumn(
      pad: pad,
      children: joinWithGap(
        <Widget>[
          if (slots['header'] case final Widget h) h,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 1, child: master),
              SizedBox(width: pad),
              Expanded(flex: 2, child: detail),
            ],
          ),
          if (slots['footer'] case final Widget f) f,
        ],
        pad,
      ),
    );
  }
}
