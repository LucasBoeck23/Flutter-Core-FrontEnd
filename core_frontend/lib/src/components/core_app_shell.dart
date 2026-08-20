library;

import 'package:flutter/material.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'slots.dart';
import 'ui_role.dart';

@immutable
class CoreAppShellDestination {
  const CoreAppShellDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CoreAppShellDestination &&
        other.icon == icon &&
        other.selectedIcon == selectedIcon &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(icon, selectedIcon, label);
}

typedef _AdaptiveNav = ({Widget? bottom, Widget? side});

class CoreAppShell extends StatelessWidget implements UiRoleProvider {
  const CoreAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.appBar,
    this.body,
    this.bottomBar,
    this.drawer,
    this.endDrawer,
    this.semanticLabel,
    this.excludeSemantics = false,
  })  : assert(
          destinations.length >= 2,
          'CoreAppShell requires at least two destinations.',
        ),
        assert(
          selectedIndex >= 0 && selectedIndex < destinations.length,
          'CoreAppShell.selectedIndex must be a valid index.',
        );

  final List<CoreAppShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final String? semanticLabel;
  final bool excludeSemantics;

  @override
  UiRole get uiRole => UiRole.shell;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int safeIndex = selectedIndex.clamp(0, destinations.length - 1);

    final Map<String, Widget> slots = wrapSlotMap(
      <String, Widget?>{
        if (body != null) 'body': body,
        if (bottomBar != null) 'bottomBar': bottomBar,
        if (drawer != null) 'drawer': drawer,
        if (endDrawer != null) 'endDrawer': endDrawer,
      },
      excludeSemantics: excludeSemantics,
    );

    final _AdaptiveNav nav = _adaptiveNav(tokens, breakpoint, safeIndex);

    final Widget scaffold = Scaffold(
      appBar: _wrapAppBar(appBar),
      body: _scaffoldBody(nav.side, slots['body'], tokens),
      bottomNavigationBar: _scaffoldBottom(nav.bottom, slots['bottomBar']),
      drawer: slots['drawer'],
      endDrawer: slots['endDrawer'],
      backgroundColor: tokens.colors.background,
    );

    if (excludeSemantics || semanticLabel == null) return scaffold;
    return Semantics(container: true, label: semanticLabel, child: scaffold);
  }

  PreferredSizeWidget? _wrapAppBar(PreferredSizeWidget? appBar) {
    if (appBar == null || excludeSemantics) return appBar;
    return PreferredSize(
      preferredSize: appBar.preferredSize,
      child: Semantics(container: true, label: 'appBar', child: appBar),
    );
  }

  _AdaptiveNav _adaptiveNav(
    CoreDesignTokens tokens,
    CoreBreakpoint breakpoint,
    int safeIndex,
  ) {
    return switch (breakpoint) {
      CoreBreakpoint.compact => (
          bottom: _buildBottomNavigationBar(tokens, safeIndex),
          side: null,
        ),
      CoreBreakpoint.medium => (
          bottom: null,
          side: _buildNavigationRail(tokens, safeIndex),
        ),
      CoreBreakpoint.expanded || CoreBreakpoint.large => (
          bottom: null,
          side: _buildPermanentNavigationDrawer(tokens, safeIndex),
        ),
    };
  }

  Widget _buildBottomNavigationBar(CoreDesignTokens tokens, int safeIndex) {
    return BottomNavigationBar(
      currentIndex: safeIndex,
      onTap: onDestinationSelected,
      type: BottomNavigationBarType.fixed,
      backgroundColor: tokens.colors.surface,
      selectedItemColor: tokens.colors.primary,
      unselectedItemColor: tokens.colors.onSurface,
      items: <BottomNavigationBarItem>[
        for (final CoreAppShellDestination d in destinations)
          BottomNavigationBarItem(
            icon: d.icon,
            activeIcon: d.selectedIcon,
            label: d.label,
          ),
      ],
    );
  }

  Widget _buildNavigationRail(CoreDesignTokens tokens, int safeIndex) {
    return NavigationRail(
      selectedIndex: safeIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.none,
      backgroundColor: tokens.colors.surface,
      indicatorColor: tokens.colors.primary,
      destinations: <NavigationRailDestination>[
        for (final CoreAppShellDestination d in destinations)
          NavigationRailDestination(
            icon: d.icon,
            selectedIcon: d.selectedIcon,
            label: Text(d.label),
          ),
      ],
    );
  }

  Widget _buildPermanentNavigationDrawer(
    CoreDesignTokens tokens,
    int safeIndex,
  ) {
    return NavigationDrawer(
      selectedIndex: safeIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: tokens.colors.surface,
      indicatorColor: tokens.colors.primary,
      children: <Widget>[
        for (final CoreAppShellDestination d in destinations)
          NavigationDrawerDestination(
            icon: d.icon,
            selectedIcon: d.selectedIcon,
            label: Text(d.label),
          ),
      ],
    );
  }

  Widget? _scaffoldBottom(Widget? nav, Widget? bottomBar) {
    if (nav == null) return bottomBar;
    if (bottomBar == null) return nav;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[bottomBar, nav],
    );
  }

  Widget? _scaffoldBody(Widget? sideNav, Widget? body, CoreDesignTokens tokens) {
    if (sideNav == null) return body;
    return Row(
      children: <Widget>[
        sideNav,
        VerticalDivider(
          width: tokens.border.borderWidthThin,
          thickness: tokens.border.borderWidthThin,
          color: tokens.colors.outline,
        ),
        if (body != null) Expanded(child: body),
      ],
    );
  }
}
