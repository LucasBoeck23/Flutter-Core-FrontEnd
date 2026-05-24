import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopStorage implements CoreStorageAdapter {
  const _NoopStorage();

  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};

  @override
  Future<void> write(Map<String, Object?> state) async {}
}

Future<void> _pumpConfiguratorWith(
  WidgetTester tester, {
  required CoreThemeMode themeMode,
  String themePresetName = 'light',
}) async {
  final initial = CoreConfiguratorState.defaults.copyWith(
    themeMode: themeMode,
    themePresetName: themePresetName,
  );
  await tester.pumpWidget(
    CoreApp(
      initialState: initial,
      storage: const _NoopStorage(),
      home: const Scaffold(
        body: SizedBox(
          width: 1024,
          height: 800,
          child: CoreConfigurator(
            sections: <CoreConfiguratorSection>[
              CoreConfiguratorSection.colors,
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

bool _treeContainsColor(Element root, Color expected) {
  bool found = false;
  void visitor(Element element) {
    if (found) return;
    final widget = element.widget;
    if (widget is DecoratedBox) {
      final deco = widget.decoration;
      if (deco is BoxDecoration && deco.color == expected) {
        found = true;
        return;
      }
    }
    if (widget is Container) {
      final deco = widget.decoration;
      if (deco is BoxDecoration && deco.color == expected) {
        found = true;
        return;
      }
    }
    element.visitChildren(visitor);
  }

  visitor(root);
  return found;
}

void main() {
  testWidgets('shows light palette swatches when themeMode=light', (
    WidgetTester tester,
  ) async {
    await _pumpConfiguratorWith(tester, themeMode: CoreThemeMode.light);

    final Element root = tester.element(find.byType(CoreConfigurator));
    for (final Color expected in BackgroundPalette.byPreset['light']!) {
      expect(
        _treeContainsColor(root, expected),
        isTrue,
        reason: 'light palette swatch $expected not rendered',
      );
    }
    for (final Color darkOnly in <Color>[
      const Color(0xFF101010),
      const Color(0xFF1A1A1A),
    ]) {
      expect(
        _treeContainsColor(root, darkOnly),
        isFalse,
        reason: 'dark-only swatch $darkOnly should NOT appear in light',
      );
    }
  });

  testWidgets('shows dark palette swatches when themeMode=dark', (
    WidgetTester tester,
  ) async {
    await _pumpConfiguratorWith(tester, themeMode: CoreThemeMode.dark);

    final Element root = tester.element(find.byType(CoreConfigurator));
    for (final Color expected in BackgroundPalette.byPreset['dark']!) {
      expect(
        _treeContainsColor(root, expected),
        isTrue,
        reason: 'dark palette swatch $expected not rendered',
      );
    }
    for (final Color lightOnly in <Color>[
      const Color(0xFFF1F8E9),
      const Color(0xFFFCE4EC),
    ]) {
      expect(
        _treeContainsColor(root, lightOnly),
        isFalse,
        reason: 'light-only swatch $lightOnly should NOT appear in dark',
      );
    }
  });

  testWidgets('shows high_contrast palette swatches when HC is on', (
    WidgetTester tester,
  ) async {
    await _pumpConfiguratorWith(
      tester,
      themeMode: CoreThemeMode.dark,
      themePresetName: 'high_contrast',
    );

    final Element root = tester.element(find.byType(CoreConfigurator));
    for (final Color expected
        in BackgroundPalette.byPreset['high_contrast']!) {
      expect(
        _treeContainsColor(root, expected),
        isTrue,
        reason: 'HC palette swatch $expected not rendered',
      );
    }
  });
}
