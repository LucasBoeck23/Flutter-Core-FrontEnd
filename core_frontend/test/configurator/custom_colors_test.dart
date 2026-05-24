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
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    const CoreApp(
      storage: _NoopStorage(),
      home: Scaffold(body: CoreConfigurator()),
    ),
  );
  await tester.pump();

  final BuildContext ctx = tester.element(find.byType(CoreConfigurator));
  return CoreInheritedState.of(ctx);
}

void main() {
  group('Custom colors propagation', () {
    testWidgets('setCustomThemeColor.primary updates state.customTheme', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      expect(c.state.customTheme, isNull);
      expect(c.state.themeMode, CoreThemeMode.system);
      expect(c.state.useCustomTheme, isFalse);

      const Color picked = Color(0xFF1976D2);
      c.setCustomThemeColor(CoreCustomThemeColorField.primary, picked);
      await tester.pump();

      // O modo declarado fica intacto. O toggle de paleta personalizada liga.
      expect(c.state.themeMode, CoreThemeMode.system);
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme?.colors.primary, picked);
    });

    testWidgets('custom primary propagates to ColorScheme.primary', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);

      const Color picked = Color(0xFF1976D2);
      c.setCustomThemeColor(CoreCustomThemeColorField.primary, picked);
      // pumpAndSettle so the MaterialApp theme animation completes.
      await tester.pumpAndSettle();

      final BuildContext appCtx = tester.element(find.byType(Scaffold));
      final ColorScheme scheme = Theme.of(appCtx).colorScheme;
      expect(scheme.primary, picked);
    });

    testWidgets('custom primary propagates to CoreDesignTokens.of', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);

      const Color picked = Color(0xFF1976D2);
      c.setCustomThemeColor(CoreCustomThemeColorField.primary, picked);
      await tester.pumpAndSettle();

      final BuildContext appCtx = tester.element(find.byType(Scaffold));
      final CoreDesignTokens tokens = CoreDesignTokens.of(appCtx);
      expect(tokens.colors.primary, picked);
    });

    testWidgets('setting custom secondary preserves a previously set primary', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);

      const Color primaryPick = Color(0xFF1976D2);
      const Color secondaryPick = Color(0xFFB00020);

      c.setCustomThemeColor(CoreCustomThemeColorField.primary, primaryPick);
      await tester.pump();
      c.setCustomThemeColor(CoreCustomThemeColorField.secondary, secondaryPick);
      await tester.pump();

      expect(c.state.customTheme?.colors.primary, primaryPick);
      expect(c.state.customTheme?.colors.secondary, secondaryPick);
    });

    testWidgets(
      'the custom primary swatch in UI updates after setCustomThemeColor',
      (WidgetTester tester) async {
        final c = await _pumpConfigurator(tester);

        const Color picked = Color(0xFF1976D2);
        c.setCustomThemeColor(CoreCustomThemeColorField.primary, picked);
        await tester.pump();

        bool found = false;
        for (final Element el in tester.elementList(find.byType(Container))) {
          final Container w = el.widget as Container;
          final dec = w.decoration;
          if (dec is BoxDecoration && dec.color == picked) {
            found = true;
            break;
          }
        }
        expect(
          found,
          isTrue,
          reason: 'No Container with color=$picked found in the rendered tree',
        );
      },
    );

    testWidgets('low-contrast background is now applied (no silent block)', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);
      // This pair would have failed the old contrast block (#B00020 vs
      // light's onBackground=#000000 has ratio < 3.0).
      const Color custom = Color(0xFFB00020);
      c.setCustomThemeColor(CoreCustomThemeColorField.background, custom);
      await tester.pump();

      // The customTheme tokens reflect the override — no silent rejection.
      expect(c.state.customTheme?.colors.background, custom);
    });

    testWidgets(
      'contraste é auto-corrigido ao escolher cor pelo picker '
      '(onPrimary recalcula com luminância)',
      (WidgetTester tester) async {
        final c = await _pumpConfigurator(tester);
        // Branco quase puro: sem auto-correção, contraste primary/onPrimary
        // ficaria ~1.0 contra o onPrimary preto do preset.
        c.setCustomThemeColor(
          CoreCustomThemeColorField.primary,
          const Color(0xFFFFFFFE),
        );
        await tester.pump();

        // Auto-correção garante que onPrimary virou preto sobre branco.
        // Logo, NÃO deve haver aviso para o par primary/onPrimary.
        final bool primaryHasWarning = c.contrastWarnings
            .any((w) => w.pair == CoreContrastPair.primary);
        expect(
          primaryHasWarning,
          isFalse,
          reason: 'setCustomThemeColor deve recalcular onPrimary pra '
              'manter contraste mínimo automaticamente',
        );

        // E o tokens.colors.onPrimary efetivamente é a cor escura.
        expect(
          c.state.customTheme?.colors.onPrimary,
          const Color(0xFF000000),
        );
      },
    );

    testWidgets('resetTheme clears customTheme and goes back to system', (
      WidgetTester tester,
    ) async {
      final c = await _pumpConfigurator(tester);

      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFF1976D2),
      );
      await tester.pump();
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme, isNotNull);

      c.resetTheme();
      await tester.pumpAndSettle();

      expect(c.state.customTheme, isNull);
      expect(c.state.useCustomTheme, isFalse);
      // Modo de tema declarado volta a system se estava em custom (caso raro).
      expect(c.state.themeMode, CoreThemeMode.system);

      final BuildContext appCtx = tester.element(find.byType(Scaffold));
      final ColorScheme scheme = Theme.of(appCtx).colorScheme;
      // primary must be the default light preset's primary, not the custom blue.
      expect(scheme.primary, isNot(const Color(0xFF1976D2)));
    });
  });
}
