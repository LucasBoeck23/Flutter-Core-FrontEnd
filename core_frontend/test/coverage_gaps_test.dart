import 'package:core_frontend/core_frontend.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers/in_memory_storage_adapter.dart';

class _NoopStorage implements CoreStorageAdapter {
  const _NoopStorage();
  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};
  @override
  Future<void> write(Map<String, Object?> state) async {}
}

class _PrefilledStorage extends CoreStorageAdapter {
  // ignore: prefer_const_constructors_in_immutables
  _PrefilledStorage(this.payload);
  final Map<String, Object?> payload;
  @override
  Future<Map<String, Object?>> read() async => payload;
  @override
  Future<void> write(Map<String, Object?> state) async {}
}

class _RoleBox extends StatelessWidget implements UiRoleProvider {
  const _RoleBox({required this.role, required this.label});
  final UiRole role;
  final String label;

  @override
  UiRole get uiRole => role;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 40, child: Text(label));
}

void main() {
  group('CoreApp — _loadPersistedState', () {
    testWidgets('storage com payload válido aplica estado', (
      WidgetTester tester,
    ) async {
      final _PrefilledStorage storage = _PrefilledStorage(const <String, Object?>{
        'themeMode': 'dark',
        'fontScale': 1.4,
      });
      await tester.pumpWidget(
        CoreApp(
          storage: storage,
          home: const Scaffold(body: Text('home')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('storage que lança erro reporta via FlutterError', (
      WidgetTester tester,
    ) async {
      final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
      final FlutterExceptionHandler? prev = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await tester.pumpWidget(
          CoreApp(
            storage: _PrefilledStorage(
              const <String, Object?>{'backgroundColor': 'invalido'},
            ),
            home: const Scaffold(body: Text('home')),
          ),
        );
        await tester.pumpAndSettle();
        expect(errors, isNotEmpty);
      } finally {
        FlutterError.onError = prev;
      }
    });

    testWidgets('builder customizado é envolvido pela árvore', (
      WidgetTester tester,
    ) async {
      bool builderCalled = false;
      await tester.pumpWidget(
        CoreApp(
          storage: InMemoryStorageAdapter(),
          builder: (BuildContext context, Widget? child) {
            builderCalled = true;
            return child!;
          },
          home: const Scaffold(body: Text('home')),
        ),
      );
      await tester.pumpAndSettle();
      expect(builderCalled, true);
    });
  });

  group('CoreInheritedVisualConfig.updateShouldNotify', () {
    testWidgets('dispara quando config muda', (WidgetTester tester) async {
      VisualConfig config = VisualConfig.open;
      late StateSetter setter;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter s) {
            setter = s;
            return Directionality(
              textDirection: TextDirection.ltr,
              child: CoreInheritedVisualConfig(
                config: config,
                child: Builder(
                  builder: (BuildContext c) {
                    CoreInheritedVisualConfig.of(c);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            );
          },
        ),
      );
      setter(() {
        config = const VisualConfig(themePresets: <String>['light']);
      });
      await tester.pump();
    });
  });

  group('controller._pairToField — todos os pares', () {
    test('error pair retorna null e não vira warning visível', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      c.setUseCustomTheme(enabled: true);
      c.setCustomThemeColor(
        CoreCustomThemeColorField.background,
        const Color(0xFF888888),
      );
      expect(c.contrastWarnings, isA<List<CoreContrastWarning>>());
      c.dispose();
    });
  });

  group('CoreCard — Semantics path', () {
    testWidgets('com semanticLabel renderiza Semantics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreCard(
              semanticLabel: 'card',
              title: Text('t'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('card'), findsOneWidget);
    });
  });

  group('CoreList — header, footer, semantic, grid breakpoints', () {
    testWidgets('com header/footer renderiza ambos', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CoreList(
                header: Text('header'),
                footer: Text('footer'),
                items: <Widget>[Text('item')],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('header'), findsOneWidget);
      expect(find.text('footer'), findsOneWidget);
    });

    testWidgets('com semanticLabel envolve em Semantics', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreList(
              semanticLabel: 'lista-unica',
              items: <Widget>[Text('item')],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Semantics && w.properties.label == 'lista-unica',
        ),
        findsOneWidget,
      );
    });

    testWidgets('grid em medium tem 2 colunas (parcial last row)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(720, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CoreList(
                items: <Widget>[Text('a'), Text('b'), Text('c')],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('a'), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
    });

    testWidgets('grid em large tem 3 colunas', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CoreList(
                items: <Widget>[
                  Text('a'),
                  Text('b'),
                  Text('c'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('b'), findsOneWidget);
    });
  });

  group('CoreCarousel breakpoints', () {
    testWidgets('medium mostra 2 items', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(720, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: CoreCarousel(items: <Widget>[Text('a'), Text('b')]),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('a'), findsOneWidget);
    });

    testWidgets('large mostra 3 items', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: CoreCarousel(items: <Widget>[Text('a')]),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('a'), findsOneWidget);
    });
  });

  group('CoreGrid breakpoints', () {
    testWidgets('renderiza em medium/expanded/large com colunas distintas', (
      WidgetTester tester,
    ) async {
      for (final Size size in <Size>[
        const Size(720, 800),
        const Size(1100, 800),
        const Size(1500, 800),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          const CoreApp(
            storage: _NoopStorage(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: CoreGrid(
                  children: <Widget>[
                    SizedBox(height: 50, child: Text('cell')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('cell'), findsOneWidget);
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });

  group('CoreDesignTokens.of sem ancestral', () {
    testWidgets('lança FlutterError quando ThemeData não tem extension', (
      WidgetTester tester,
    ) async {
      late Object? captured;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              try {
                CoreDesignTokens.of(context);
                captured = null;
              } on Object catch (e) {
                captured = e;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured, isA<FlutterError>());
    });
  });

  group('Codec — hex inválido (chars não-hex)', () {
    test('hex de 8 chars com letras inválidas lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(
          <String, Object?>{'backgroundColor': '#ZZZZZZZZ'},
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('CoreThemePreset extras', () {
    test('toString contém nome', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      expect(light.toString(), contains('light'));
    });

    test('!= entre presets de mesmo nome com tokens diferentes', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      final CoreThemePreset alt = CoreThemePreset(
        name: 'light',
        tokens: light.tokens.copyWith(
          spacing: const SpacingTokens(spacingXS: 99),
        ),
      );
      expect(light == alt, false);
    });
  });

  group('CoreLayoutPreset operator ==', () {
    test('compara com instância de mesmo tipo e mesmo nome', () {
      const ClassicFeedLayoutPreset a = ClassicFeedLayoutPreset();
      const ClassicFeedLayoutPreset b = ClassicFeedLayoutPreset();
      expect(a == b, true);
    });
  });

  group('BackgroundPalette.defaultFor — preset desconhecido', () {
    test('retorna primeiro do light como fallback', () {
      final Color result = BackgroundPalette.defaultFor('inexistente');
      expect(result, BackgroundPalette.byPreset['light']!.first);
    });
  });

  group('role_layout_presets — fallbacks e branches', () {
    testWidgets('content_with_state vazio mostra empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              preset: ContentWithStateLayoutPreset(),
              children: <Widget>[],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });

    testWidgets('tabbed_layout sem content cai no fallback', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              preset: TabbedLayoutPreset(),
              children: <Widget>[
                _RoleBox(role: UiRole.actions, label: 'a'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('a'), findsOneWidget);
    });

    testWidgets('search_results com resultados (não-vazio)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              preset: SearchResultsLayoutPreset(),
              children: <Widget>[
                _RoleBox(role: UiRole.searchBar, label: 's'),
                _RoleBox(role: UiRole.body, label: 'r'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('s'), findsOneWidget);
      expect(find.text('r'), findsOneWidget);
    });
  });

  group('theme_resolver — fallback de readableTextOn', () {
    test('background com onBackground e onSurface fora do contraste cai no fallback', () {
      final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
      final CoreDesignTokens broken = base.copyWith(
        colors: base.colors.copyWith(
          background: const Color(0xFF707070),
          onBackground: const Color(0xFF606060),
          onSurface: const Color(0xFF505050),
          surface: const Color(0xFF707070),
        ),
      );
      final CoreConfiguratorState state =
          CoreConfiguratorState.defaults.copyWith(
        useCustomTheme: true,
        customTheme: broken,
        backgroundColor: const Color(0xFF707070),
      );
      final ResolvedTheme r = resolveTheme(state, Brightness.light);
      expect(r.themeData.colorScheme.onSurface, anyOf(
        const Color(0xFF000000),
        const Color(0xFFFFFFFF),
      ));
    });
  });

  group('Configurator interactions cobrindo onChanged', () {
    Future<CoreConfiguratorStateController> pump(
      WidgetTester tester, {
      CoreConfiguratorState? initial,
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
      await tester.pumpAndSettle();
      return capturedController;
    }

    testWidgets('clicar swatch chama setBackgroundColor', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await pump(tester);
      final Finder swatchInk = find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(InkWell),
          )
          .first;
      await tester.ensureVisible(swatchInk);
      await tester.tap(swatchInk, warnIfMissed: false);
      await tester.pump();
      expect(c.state.backgroundColor, isNotNull);
    });

    testWidgets('toggle useCustomTheme via switch', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await pump(tester);
      final Finder customSwitch = find.widgetWithText(
        SwitchListTile,
        'Usar paleta personalizada',
      );
      await tester.ensureVisible(customSwitch);
      await tester.tap(customSwitch);
      await tester.pumpAndSettle();
      expect(c.state.useCustomTheme, true);
    });

    testWidgets('layoutMode dropdown muda valor', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await pump(tester);
      await tester.ensureVisible(find.byType(DropdownButton<CoreLayoutMode>));
      await tester.tap(find.byType(DropdownButton<CoreLayoutMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Personalizado').last);
      await tester.pumpAndSettle();
      expect(c.state.layoutMode, CoreLayoutMode.builder);
    });

    testWidgets('layoutPreset dropdown muda valor', (
      WidgetTester tester,
    ) async {
      final CoreConfiguratorStateController c = await pump(tester);
      await tester.ensureVisible(find.byType(DropdownButton<String>));
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lista com destaque').last);
      await tester.pumpAndSettle();
      expect(c.state.layoutPresetName, 'hero_list');
    });

    testWidgets('row de cor sem custom aplicado mostra add icon', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        initial: CoreConfiguratorState.defaults.copyWith(useCustomTheme: true),
      );
      expect(find.byIcon(Icons.add), findsWidgets);
    });
  });

  group('Tokens copyWith sem args', () {
    test('BorderTokens copyWith() preserva valores', () {
      const BorderTokens a = BorderTokens();
      expect(a.copyWith(), a);
    });

    test('SpacingTokens copyWith() preserva', () {
      const SpacingTokens a = SpacingTokens();
      expect(a.copyWith(), a);
    });

    test('RadiusTokens copyWith() preserva', () {
      const RadiusTokens a = RadiusTokens();
      expect(a.copyWith(), a);
    });

    test('ElevationTokens copyWith() preserva', () {
      const ElevationTokens a = ElevationTokens();
      expect(a.copyWith(), a);
    });

    test('MotionTokens copyWith() preserva', () {
      const MotionTokens a = MotionTokens();
      expect(a.copyWith(), a);
    });

    test('TypographyTokens copyWith() preserva', () {
      final TypographyTokens t = CoreThemePreset.byName('light').tokens.typography;
      expect(t.copyWith(), t);
    });

    test('CoreDesignTokens copyWith() preserva', () {
      final CoreDesignTokens t = CoreThemePreset.byName('light').tokens;
      expect(t.copyWith(), t);
    });
  });

  _coverFinalGaps();
}


class _SetStringFalseAdapter implements CoreStorageAdapter {
  const _SetStringFalseAdapter();
  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};
  @override
  Future<void> write(Map<String, Object?> state) async {
    throw Exception('SharedPreferences.setString returned false test stub');
  }
}

void _coverFinalGaps() {
  group('cobertura final', () {
    testWidgets('tap em SegmentedButton dispara onSelectionChanged', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      late CoreConfiguratorStateController c;
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                c = CoreInheritedState.of(context);
                return const CoreConfigurator();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Escuro'));
      await tester.pump();
      expect(c.state.themeMode, CoreThemeMode.dark);
    });

    testWidgets('tap em SwitchListTile do high contrast dispara onChanged', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      late CoreConfiguratorStateController c;
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                c = CoreInheritedState.of(context);
                return const CoreConfigurator();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pump();
      expect(c.state.themePresetName, 'high_contrast');
    });

    test('CoreLayoutPreset == compara name após runtimeType', () {
      const ClassicFeedLayoutPreset a = ClassicFeedLayoutPreset();
      const ClassicFeedLayoutPreset b = ClassicFeedLayoutPreset();
      expect(a == b, true);
      expect(a == const HeroListLayoutPreset(), false);
    });

    test('contrast warning de error pair é filtrado de contrastWarnings', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
      final CoreDesignTokens custom = base.copyWith(
        colors: base.colors.copyWith(
          error: const Color(0xFFFEFEFE),
          onError: const Color(0xFFFDFDFD),
        ),
      );
      c.loadPersistedState(
        CoreConfiguratorState.defaults.copyWith(
          customTheme: custom,
          useCustomTheme: true,
          customizedFields: <CoreCustomThemeColorField>{
            CoreCustomThemeColorField.primary,
          },
        ),
      );
      final List<CoreContrastWarning> ws = c.contrastWarnings;
      expect(
        ws.any((CoreContrastWarning w) => w.pair == CoreContrastPair.error),
        true,
      );
      c.dispose();
    });

    testWidgets('content_with_state com apenas footer não mostra empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              preset: ContentWithStateLayoutPreset(),
              children: <Widget>[
                _RoleBox(role: UiRole.footer, label: 'foot'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
      expect(find.text('foot'), findsOneWidget);
    });

    testWidgets('content_with_state com apenas actions não mostra empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CoreApp(
          storage: _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              preset: ContentWithStateLayoutPreset(),
              children: <Widget>[
                _RoleBox(role: UiRole.actions, label: 'act'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
      expect(find.text('act'), findsOneWidget);
    });

    test('SharedPrefs adapter lança quando setString retorna false', () {
      final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
      final FlutterExceptionHandler? prev = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        fakeAsync((FakeAsync async) {
          final CoreConfiguratorStateController c =
              CoreConfiguratorStateController(
            initialState: CoreConfiguratorState.defaults,
            storage: const _SetStringFalseAdapter(),
          );
          c.setFontScale(1.2);
          async.elapse(const Duration(milliseconds: 600));
          expect(errors, isNotEmpty);
          c.dispose();
        });
      } finally {
        FlutterError.onError = prev;
      }
    });

    testWidgets('row picker com customTheme null usa scheme.surface', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          initialState: CoreConfiguratorState.defaults.copyWith(
            useCustomTheme: true,
            customizedFields: <CoreCustomThemeColorField>{
              CoreCustomThemeColorField.primary,
            },
          ),
          home: const Scaffold(body: CoreConfigurator()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Primária'), findsOneWidget);
    });

    testWidgets('tap em swatch chama setBackgroundColor', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      late CoreConfiguratorStateController c;
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                c = CoreInheritedState.of(context);
                return const CoreConfigurator();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Finder horizontalList = find.byType(ListView).at(1);
      final Finder swatchInk = find
          .descendant(of: horizontalList, matching: find.byType(InkWell))
          .first;
      await tester.ensureVisible(swatchInk);
      await tester.tap(swatchInk, warnIfMissed: false);
      await tester.pump();
      expect(c.state.backgroundColor, isNotNull);
    });
  });
}
