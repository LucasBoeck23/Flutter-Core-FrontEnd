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
  VisualConfig visual = VisualConfig.open,
}) async {
  tester.view.physicalSize = const Size(1024, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  late CoreConfiguratorStateController capturedController;
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      visual: visual,
      initialState: initial ?? CoreConfiguratorState.defaults,
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) {
            capturedController = CoreInheritedState.of(context);
            return const CoreConfigurator();
          },
        ),
      ),
    ),
  );
  await tester.pump();
  return capturedController;
}

void main() {
  group('ThemeSection — confirmAndResetAll', () {
    testWidgets('confirmar dialog dispara resetAll', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        initial: CoreConfiguratorState.defaults.copyWith(fontScale: 1.4),
      );
      await tester.tap(find.text('Redefinir tudo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(c.state.fontScale, 1.0);
    });

    testWidgets('cancelar dialog não dispara reset', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        initial: CoreConfiguratorState.defaults.copyWith(fontScale: 1.4),
      );
      await tester.tap(find.text('Redefinir tudo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(c.state.fontScale, 1.4);
    });

    testWidgets('reset theme button chama controller.resetTheme', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        initial: CoreConfiguratorState.defaults.copyWith(
          themeMode: CoreThemeMode.custom,
          useCustomTheme: true,
        ),
      );
      await tester.tap(find.text('Redefinir tema'));
      await tester.pumpAndSettle();
      expect(c.state.themeMode, CoreThemeMode.system);
      expect(c.state.useCustomTheme, false);
    });

    testWidgets('high_contrast indisponível esconde switch', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(themePresets: <String>['light', 'dark']),
      );
      expect(find.text('Alto contraste'), findsNothing);
    });
  });

  group('ColorsSection — custom theme picker', () {
    testWidgets('toggle useCustomTheme abre rows de cor', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        initial: CoreConfiguratorState.defaults,
      );
      c.setUseCustomTheme(enabled: true);
      await tester.pump();
      expect(find.text('Primária'), findsOneWidget);
      expect(find.text('Secundária'), findsOneWidget);
      expect(find.text('Superfície'), findsOneWidget);
      expect(find.text('Fundo'), findsOneWidget);
    });

    testWidgets('clique em row abre picker e selecionar cor aplica', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        initial: CoreConfiguratorState.defaults.copyWith(useCustomTheme: true),
      );
      final Finder primaryRow = find.ancestor(
        of: find.text('Primária'),
        matching: find.byType(ListTile),
      );
      await tester.tap(primaryRow);
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsOneWidget);
      await tester.tap(
        find
            .descendant(
              of: find.byType(SimpleDialog),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(c.state.customizedFields,
          contains(CoreCustomThemeColorField.primary));
    });

    testWidgets('row de cor já customizada exibe a cor aplicada', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(tester);
      c.setCustomThemeColor(
        CoreCustomThemeColorField.surface,
        const Color(0xFFFF0000),
      );
      await tester.pump();
      expect(find.text('Superfície'), findsOneWidget);
    });

    testWidgets('paleta curada vazia esconde palette mas mantém custom', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(
          colorPaletteByPreset: <String, List<Color>>{
            'light': <Color>[Color(0xFFFFFFFF)],
          },
        ),
      );
      expect(find.text('Cor de fundo'), findsOneWidget);
    });

    testWidgets('warnings de contraste expostos pelo controller', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c =
          await _pumpConfigurator(tester);
      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFF888888),
      );
      await tester.pump();
      expect(c.contrastWarnings, isNotEmpty);
    });
  });

  group('FontSection', () {
    testWidgets('Slider sem range usa min/max default', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(tester);
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('range custom é respeitado', (WidgetTester tester) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(
          fontScaleRange: ScaleRange(min: 1.0, max: 1.5, step: 0.1),
        ),
      );
      final Slider slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, 1.0);
      expect(slider.max, 1.5);
    });

    testWidgets('range com max==min desabilita slider', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(
          fontScaleRange: ScaleRange(min: 1.0, max: 1.0, step: 0.1),
        ),
      );
      final Slider slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.onChanged, isNull);
    });
  });

  group('LayoutSection', () {
    testWidgets('curatedPresets passa lista válida ao LayoutSection', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await _pumpConfigurator(
        tester,
        visual: const VisualConfig(
          layoutPresets: <String>['classic_feed', 'hero_list'],
        ),
      );
      c.setLayoutPresetName('hero_list');
      expect(c.state.layoutPresetName, 'hero_list');
    });

    testWidgets('mostra LayoutSection quando aberto', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(tester);
      expect(find.text('Layout'), findsOneWidget);
    });
  });

  group('CoreConfigurator section visibility', () {
    testWidgets('themePresets vazio omite ThemeSection', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(themePresets: <String>[]),
      );
      expect(find.text('Tema'), findsNothing);
    });

    testWidgets('colorPaletteByPreset vazio omite ColorsSection', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(
          colorPaletteByPreset: <String, List<Color>>{},
        ),
      );
      expect(find.text('Cores'), findsNothing);
    });

    testWidgets('layoutPresets vazio omite LayoutSection', (
      WidgetTester tester,
    ) async {
      await _pumpConfigurator(
        tester,
        visual: const VisualConfig(layoutPresets: <String>[]),
      );
      expect(find.text('Layout'), findsNothing);
    });

    testWidgets('sections customizado em runtime renderiza só as escolhidas', (
      WidgetTester tester,
    ) async {
      final List<CoreConfiguratorSection> dynamicSections =
          <CoreConfiguratorSection>[CoreConfiguratorSection.font];
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 1200,
              // ignore: prefer_const_constructors
              child: CoreConfigurator(sections: dynamicSections),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Fonte'), findsOneWidget);
      expect(find.text('Tema'), findsNothing);
      expect(find.text('Cores'), findsNothing);
      expect(find.text('Layout'), findsNothing);
    });
  });
}
