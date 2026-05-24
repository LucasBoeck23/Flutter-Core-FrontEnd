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

Future<CoreConfiguratorStateController> _pumpConfigurator(
  WidgetTester tester, {
  CoreConfiguratorState? initial,
}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      initialState: initial ?? CoreConfiguratorState.defaults,
      home: const Scaffold(body: CoreConfigurator()),
    ),
  );
  await tester.pump();

  // Resolve the controller from the inherited state.
  final BuildContext ctx = tester.element(find.byType(CoreConfigurator));
  return CoreInheritedState.of(ctx);
}

void main() {
  group('Theme section reactivity', () {
    testWidgets('SegmentedButton reflects setThemeMode', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      expect(c.state.themeMode, CoreThemeMode.system);

      c.setThemeMode(CoreThemeMode.dark);
      await tester.pump();

      expect(c.state.themeMode, CoreThemeMode.dark);
      // The segmented button must show "Dark" as selected.
      final SegmentedButton<CoreThemeMode> seg =
          tester.widget<SegmentedButton<CoreThemeMode>>(
        find.byType(SegmentedButton<CoreThemeMode>),
      );
      expect(seg.selected, contains(CoreThemeMode.dark));
    });

    testWidgets('Switch reflects setHighContrast', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      c.setHighContrast(enabled: true);
      await tester.pump();

      // Existem múltiplos SwitchListTile na tela (alto contraste,
      // paleta personalizada). O primeiro é o de alto contraste —
      // dentro da seção Tema.
      final SwitchListTile s = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile).first,
      );
      expect(s.value, isTrue);
    });

    testWidgets('resetAll restores SegmentedButton to system', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      c.setThemeMode(CoreThemeMode.dark);
      await tester.pump();

      c.resetAll();
      await tester.pump();

      final SegmentedButton<CoreThemeMode> seg =
          tester.widget<SegmentedButton<CoreThemeMode>>(
        find.byType(SegmentedButton<CoreThemeMode>),
      );
      expect(seg.selected, contains(CoreThemeMode.system));
    });
  });

  group('Colors section reactivity', () {
    testWidgets(
      'background swatch selection updates after setBackgroundColor',
      (WidgetTester tester) async {
        final c = await _pumpConfigurator(tester);
        // Default background is light[0] = #FFFFFF.
        expect(c.state.backgroundColor, const Color(0xFFFFFFFF));

        // Pick another light palette color.
        const Color picked = Color(0xFFFAF7F2);
        c.setBackgroundColor(picked);
        await tester.pump();

        expect(c.state.backgroundColor, picked);
      },
    );

    testWidgets(
      'switching themeMode updates which palette is shown',
      (WidgetTester tester) async {
        final c = await _pumpConfigurator(tester);
        c.setThemeMode(CoreThemeMode.dark);
        await tester.pump();

        // After switching to dark, backgroundColor must be in the dark palette.
        expect(
          BackgroundPalette.byPreset['dark'],
          contains(c.state.backgroundColor),
        );
      },
    );
  });

  group('Font section reactivity', () {
    testWidgets('Slider value reflects setFontScale', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      expect(c.state.fontScale, 1.0);

      c.setFontScale(1.25);
      await tester.pump();

      final Slider slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, closeTo(1.25, 0.001));
    });

    testWidgets('resetAll resets Slider to 1.0', (WidgetTester tester) async {
      final c = await _pumpConfigurator(tester);
      c.setFontScale(1.4);
      await tester.pump();

      c.resetAll();
      await tester.pump();

      final Slider slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, closeTo(1.0, 0.001));
    });
  });

  group('Layout section reactivity', () {
    testWidgets('Layout preset dropdown reflects setLayoutPresetName', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      c.setLayoutPresetName('master_detail');
      await tester.pump();

      // Look for a DropdownButton<String> that has master_detail as value.
      final List<DropdownButton<String>> dropdowns = tester
          .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .toList();
      expect(
        dropdowns.any((d) => d.value == 'master_detail'),
        isTrue,
        reason: 'No DropdownButton<String> reflects master_detail',
      );
    });

    testWidgets('Layout mode dropdown reflects setLayoutMode', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      c.setLayoutMode(CoreLayoutMode.builder);
      await tester.pump();

      final DropdownButton<CoreLayoutMode> dd =
          tester.widget<DropdownButton<CoreLayoutMode>>(
        find.byType(DropdownButton<CoreLayoutMode>),
      );
      expect(dd.value, CoreLayoutMode.builder);
    });
  });

  group('End-to-end resetAll cascade', () {
    testWidgets(
      'resetAll restores every visible control to its default rendering',
      (WidgetTester tester) async {
        final c = await _pumpConfigurator(tester);

        c
          ..setThemeMode(CoreThemeMode.dark)
          ..setHighContrast(enabled: true)
          ..setFontScale(1.4)
          ..setLayoutPresetName('master_detail')
          ..setLayoutMode(CoreLayoutMode.builder);
        await tester.pump();

        c.resetAll();
        await tester.pump();

        // Theme: SegmentedButton on system, switch off
        final SegmentedButton<CoreThemeMode> seg =
            tester.widget<SegmentedButton<CoreThemeMode>>(
          find.byType(SegmentedButton<CoreThemeMode>),
        );
        expect(seg.selected, contains(CoreThemeMode.system));

        final SwitchListTile sw = tester.widget<SwitchListTile>(
          find.byType(SwitchListTile).first,
        );
        expect(sw.value, isFalse);

        // Font: slider at 1.0
        final Slider slider = tester.widget<Slider>(find.byType(Slider));
        expect(slider.value, closeTo(1.0, 0.001));

        // Layout: mode = preset, presetName = classic_feed
        final DropdownButton<CoreLayoutMode> modeDd =
            tester.widget<DropdownButton<CoreLayoutMode>>(
          find.byType(DropdownButton<CoreLayoutMode>),
        );
        expect(modeDd.value, CoreLayoutMode.preset);

        final List<DropdownButton<String>> stringDds = tester
            .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .toList();
        expect(
          stringDds.any((d) => d.value == 'classic_feed'),
          isTrue,
        );
      },
    );
  });
}
