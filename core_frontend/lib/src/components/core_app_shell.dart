library;

import 'package:flutter/material.dart';

import '../design_tokens/core_design_tokens.dart';
import '../responsive/core_breakpoint.dart';
import 'slots.dart';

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
    if (identical(this, other)) {
      return true;
    }
    return other is CoreAppShellDestination &&
        other.icon == icon &&
        other.selectedIcon == selectedIcon &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(icon, selectedIcon, label);

  @override
  String toString() => 'CoreAppShellDestination(label: $label)';
}

class CoreAppShell extends StatelessWidget {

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
          'CoreAppShell requires at least two destinations because '
          'BottomNavigationBar (used under CoreBreakpoint.compact) requires '
          'a minimum of two items.',
        ),
        assert(
          selectedIndex >= 0 && selectedIndex < destinations.length,
          'CoreAppShell.selectedIndex must be a valid index into destinations.',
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
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    final CoreBreakpoint breakpoint = CoreBreakpointX.of(context);
    final int safeSelectedIndex =
        selectedIndex.clamp(0, destinations.length - 1);

    final PreferredSizeWidget? wrappedAppBar = _wrapAppBar(appBar);
    final Widget? wrappedBody = wrapSlot(
      label: 'body',
      child: body,
      excludeSemantics: excludeSemantics,
    );
    final Widget? wrappedBottomBar = wrapSlot(
      label: 'bottomBar',
      child: bottomBar,
      excludeSemantics: excludeSemantics,
    );
    final Widget? wrappedDrawer = wrapSlot(
      label: 'drawer',
      child: drawer,
      excludeSemantics: excludeSemantics,
    );
    final Widget? wrappedEndDrawer = wrapSlot(
      label: 'endDrawer',
      child: endDrawer,
      excludeSemantics: excludeSemantics,
    );

    final _AdaptiveNavigation nav = _resolveAdaptiveNavigation(
      tokens: tokens,
      breakpoint: breakpoint,
      safeSelectedIndex: safeSelectedIndex,
    );

    final Widget? scaffoldBottom = _composeScaffoldBottom(
      bottomNav: nav.bottom,
      bottomBar: wrappedBottomBar,
    );

    final Widget? scaffoldBody = _composeScaffoldBody(
      sideNav: nav.side,
      body: wrappedBody,
      tokens: tokens,
    );

    final Widget scaffold = Scaffold(
      appBar: wrappedAppBar,
      body: scaffoldBody,
      bottomNavigationBar: scaffoldBottom,
      drawer: wrappedDrawer,
      endDrawer: wrappedEndDrawer,
      backgroundColor: tokens.colors.background,
    );

    if (excludeSemantics || semanticLabel == null) {
      return scaffold;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: scaffold,
    );
  }

  PreferredSizeWidget? _wrapAppBar(PreferredSizeWidget? appBar) {
    if (appBar == null) {
      return null;
    }
    if (excludeSemantics) {
      return appBar;
    }
    return PreferredSize(
      preferredSize: appBar.preferredSize,
      child: Semantics(
        container: true,
        label: 'appBar',
        child: appBar,
      ),
    );
  }

  _AdaptiveNavigation _resolveAdaptiveNavigation({
    required CoreDesignTokens tokens,
    required CoreBreakpoint breakpoint,
    required int safeSelectedIndex,
  }) {
    switch (breakpoint) {
      case CoreBreakpoint.compact:
        return _AdaptiveNavigation(
          bottom: _buildBottomNavigationBar(tokens, safeSelectedIndex),
        );
      case CoreBreakpoint.medium:
        return _AdaptiveNavigation(
          side: _buildNavigationRail(tokens, safeSelectedIndex),
        );
      case CoreBreakpoint.expanded:
      case CoreBreakpoint.large:
        return _AdaptiveNavigation(
          side: _buildPermanentNavigationDrawer(tokens, safeSelectedIndex),
        );
    }
  }

  Widget _buildBottomNavigationBar(
    CoreDesignTokens tokens,
    int safeSelectedIndex,
  ) {
    return BottomNavigationBar(
      currentIndex: safeSelectedIndex,
      onTap: onDestinationSelected,
      type: BottomNavigationBarType.fixed,
      backgroundColor: tokens.colors.surface,
      selectedItemColor: tokens.colors.primary,
      unselectedItemColor: tokens.colors.onSurface,
      items: <BottomNavigationBarItem>[
        for (final CoreAppShellDestination destination in destinations)
          BottomNavigationBarItem(
            icon: destination.icon,
            activeIcon: destination.selectedIcon,
            label: destination.label,
          ),
      ],
    );
  }

  Widget _buildNavigationRail(
    CoreDesignTokens tokens,
    int safeSelectedIndex,
  ) {
    return NavigationRail(
      selectedIndex: safeSelectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.none,
      backgroundColor: tokens.colors.surface,
      indicatorColor: tokens.colors.primary,
      destinations: <NavigationRailDestination>[
        for (final CoreAppShellDestination destination in destinations)
          NavigationRailDestination(
            icon: destination.icon,
            selectedIcon: destination.selectedIcon,
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget _buildPermanentNavigationDrawer(
    CoreDesignTokens tokens,
    int safeSelectedIndex,
  ) {
    return NavigationDrawer(
      selectedIndex: safeSelectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: tokens.colors.surface,
      indicatorColor: tokens.colors.primary,
      children: <Widget>[
        for (final CoreAppShellDestination destination in destinations)
          NavigationDrawerDestination(
            icon: destination.icon,
            selectedIcon: destination.selectedIcon,
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget? _composeScaffoldBottom({
    required Widget? bottomNav,
    required Widget? bottomBar,
  }) {
    if (bottomNav == null) {
      return bottomBar;
    }
    if (bottomBar == null) {
      return bottomNav;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        bottomBar,
        bottomNav,
      ],
    );
  }

  Widget? _composeScaffoldBody({
    required Widget? sideNav,
    required Widget? body,
    required CoreDesignTokens tokens,
  }) {
    if (sideNav == null) {
      return body;
    }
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

class _AdaptiveNavigation {
  const _AdaptiveNavigation({this.bottom, this.side});

  final Widget? bottom;

  final Widget? side;
}
