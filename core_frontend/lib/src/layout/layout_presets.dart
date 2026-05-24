library;

import 'package:flutter/widgets.dart';

import '../design_tokens/spacing_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'core_layout_context.dart';
import 'core_layout_preset.dart';

// ---------------------------------------------------------------------------
// Shared helpers used by every preset.
// ---------------------------------------------------------------------------

const List<String> _kCanonicalCompactSlotOrder = <String>[
  'header',
  'hero',
  'sidebar',
  'master',
  'primary',
  'secondary',
  'detail',
  'footer',
];

double _resolveLayoutPadding(CoreBreakpoint breakpoint, SpacingTokens spacing) {
  switch (breakpoint) {
    case CoreBreakpoint.compact:
      return spacing.spacingS;
    case CoreBreakpoint.medium:
      return spacing.spacingM;
    case CoreBreakpoint.expanded:
    case CoreBreakpoint.large:
      return spacing.spacingL;
  }
}

bool _isWideBreakpoint(CoreBreakpoint breakpoint) {
  return breakpoint == CoreBreakpoint.expanded ||
      breakpoint == CoreBreakpoint.large;
}

Widget _buildCompactStack(CoreLayoutContext layoutCtx) {
  final double spacing =
      _resolveLayoutPadding(layoutCtx.breakpoint, layoutCtx.tokens.spacing);
  final List<Widget> children = <Widget>[];
  for (final String slotName in _kCanonicalCompactSlotOrder) {
    final Widget? slot = layoutCtx.slots[slotName];
    if (slot == null) {
      continue;
    }
    if (children.isNotEmpty) {
      children.add(SizedBox(height: spacing));
    }
    children.add(slot);
  }
  if (children.isEmpty) {
    return const SizedBox.shrink();
  }
  return Padding(
    padding: EdgeInsetsDirectional.all(spacing),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    ),
  );
}

// ---------------------------------------------------------------------------
// classic_feed: canonical vertical stack for any breakpoint.
// ---------------------------------------------------------------------------

final class ClassicFeedLayoutPreset extends CoreLayoutPreset {
  const ClassicFeedLayoutPreset() : super(name: 'classic_feed');

  @override
  Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
    return _buildCompactStack(layoutCtx);
  }
}

// ---------------------------------------------------------------------------
// hero_list: hero spans full width, primary capped on wide breakpoints.
// ---------------------------------------------------------------------------

const double _kHeroListPrimaryMaxWidth = 1080;

final class HeroListLayoutPreset extends CoreLayoutPreset {
  const HeroListLayoutPreset() : super(name: 'hero_list');

  @override
  Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
    final Widget? hero = layoutCtx.slots['hero'];
    final Widget? primary = layoutCtx.slots['primary'];
    final Widget? header = layoutCtx.slots['header'];
    final Widget? footer = layoutCtx.slots['footer'];

    // Without a hero we behave like classic_feed.
    if (hero == null) {
      return _buildCompactStack(layoutCtx);
    }

    final double pad =
        _resolveLayoutPadding(layoutCtx.breakpoint, layoutCtx.tokens.spacing);
    final bool wide = _isWideBreakpoint(layoutCtx.breakpoint);

    final List<Widget> children = <Widget>[];
    if (header != null) {
      children
        ..add(header)
        ..add(SizedBox(height: pad));
    }
    children.add(hero);
    if (primary != null) {
      children.add(SizedBox(height: pad));
      if (wide) {
        children.add(
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: _kHeroListPrimaryMaxWidth,
              ),
              child: primary,
            ),
          ),
        );
      } else {
        children.add(primary);
      }
    }
    if (footer != null) {
      children
        ..add(SizedBox(height: pad))
        ..add(footer);
    }

    return Padding(
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// dashboard_grid: side-by-side primary 2/3 + secondary 1/3 on wide.
// ---------------------------------------------------------------------------

final class DashboardGridLayoutPreset extends CoreLayoutPreset {
  const DashboardGridLayoutPreset() : super(name: 'dashboard_grid');

  @override
  Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
    final Widget? primary = layoutCtx.slots['primary'];
    final Widget? secondary = layoutCtx.slots['secondary'];

    final bool sideBySide = _isWideBreakpoint(layoutCtx.breakpoint) &&
        primary != null &&
        secondary != null;
    if (!sideBySide) {
      return _buildCompactStack(layoutCtx);
    }

    final double pad =
        _resolveLayoutPadding(layoutCtx.breakpoint, layoutCtx.tokens.spacing);
    final Widget? header = layoutCtx.slots['header'];
    final Widget? footer = layoutCtx.slots['footer'];

    final List<Widget> children = <Widget>[];
    if (header != null) {
      children
        ..add(header)
        ..add(SizedBox(height: pad));
    }
    children.add(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(flex: 2, child: primary),
          SizedBox(width: pad),
          Expanded(flex: 1, child: secondary),
        ],
      ),
    );
    if (footer != null) {
      children
        ..add(SizedBox(height: pad))
        ..add(footer);
    }

    return Padding(
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// sidebar_content: fixed-width sidebar + flexible primary on wide.
// ---------------------------------------------------------------------------

const double _kSidebarWidthExpanded = 280;
const double _kSidebarWidthLarge = 320;

final class SidebarContentLayoutPreset extends CoreLayoutPreset {
  const SidebarContentLayoutPreset() : super(name: 'sidebar_content');

  @override
  Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
    final Widget? sidebar = layoutCtx.slots['sidebar'];
    final Widget? primary = layoutCtx.slots['primary'];

    final bool sideBySide = _isWideBreakpoint(layoutCtx.breakpoint) &&
        sidebar != null &&
        primary != null;
    if (!sideBySide) {
      return _buildCompactStack(layoutCtx);
    }

    final double pad =
        _resolveLayoutPadding(layoutCtx.breakpoint, layoutCtx.tokens.spacing);
    final double sidebarWidth = layoutCtx.breakpoint == CoreBreakpoint.large
        ? _kSidebarWidthLarge
        : _kSidebarWidthExpanded;

    final Widget? header = layoutCtx.slots['header'];
    final Widget? footer = layoutCtx.slots['footer'];

    final List<Widget> children = <Widget>[];
    if (header != null) {
      children
        ..add(header)
        ..add(SizedBox(height: pad));
    }
    children.add(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: sidebarWidth, child: sidebar),
          SizedBox(width: pad),
          Expanded(child: primary),
        ],
      ),
    );
    if (footer != null) {
      children
        ..add(SizedBox(height: pad))
        ..add(footer);
    }

    return Padding(
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// master_detail: master only on compact/medium; master 1/3 + detail 2/3 wide.
// ---------------------------------------------------------------------------

final class MasterDetailLayoutPreset extends CoreLayoutPreset {
  const MasterDetailLayoutPreset() : super(name: 'master_detail');

  @override
  Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
    final Widget? master = layoutCtx.slots['master'];
    final Widget? detail = layoutCtx.slots['detail'];
    final Widget? header = layoutCtx.slots['header'];
    final Widget? footer = layoutCtx.slots['footer'];

    final double pad =
        _resolveLayoutPadding(layoutCtx.breakpoint, layoutCtx.tokens.spacing);

    if (!_isWideBreakpoint(layoutCtx.breakpoint)) {
      // Compact / medium: render only master. The consumer app is responsible
      // for navigating to detail (Navigator.push or similar).
      final List<Widget> children = <Widget>[];
      if (header != null) {
        children
          ..add(header)
          ..add(SizedBox(height: pad));
      }
      if (master != null) {
        children.add(master);
      }
      if (footer != null) {
        children
          ..add(SizedBox(height: pad))
          ..add(footer);
      }
      if (children.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsetsDirectional.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      );
    }

    // Wide: side-by-side master 1/3 + detail 2/3.
    if (master == null || detail == null) {
      return _buildCompactStack(layoutCtx);
    }

    final List<Widget> children = <Widget>[];
    if (header != null) {
      children
        ..add(header)
        ..add(SizedBox(height: pad));
    }
    children.add(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(flex: 1, child: master),
          SizedBox(width: pad),
          Expanded(flex: 2, child: detail),
        ],
      ),
    );
    if (footer != null) {
      children
        ..add(SizedBox(height: pad))
        ..add(footer);
    }

    return Padding(
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}
