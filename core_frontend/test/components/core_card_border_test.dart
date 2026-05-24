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

Future<void> _pumpCard(
  WidgetTester tester, {
  required CoreThemeMode themeMode,
  required CoreCardVariant variant,
}) async {
  final initial = CoreConfiguratorState.defaults.copyWith(
    themeMode: themeMode,
  );
  await tester.pumpWidget(
    CoreApp(
      initialState: initial,
      storage: const _NoopStorage(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: CoreCard(
              key: const Key('subject'),
              variant: variant,
              title: const Text('title'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

ShapeBorder? _resolveCardShape(WidgetTester tester) {
  final Material m = tester.widget<Material>(
    find
        .descendant(
          of: find.byKey(const Key('subject')),
          matching: find.byType(Material),
        )
        .first,
  );
  return m.shape;
}

BorderSide _expectVisibleBorder(WidgetTester tester) {
  final shape = _resolveCardShape(tester);
  expect(
    shape,
    isA<RoundedRectangleBorder>(),
    reason: 'CoreCard must use RoundedRectangleBorder so a BorderSide can be '
        'enforced regardless of the variant',
  );
  final RoundedRectangleBorder rr = shape! as RoundedRectangleBorder;
  expect(
    rr.side.width,
    greaterThan(0),
    reason: 'border width must be > 0 so the card is visible without relying '
        'on shadow alone',
  );
  expect(
    rr.side.style,
    BorderStyle.solid,
    reason: 'border style must be solid',
  );
  return rr.side;
}

void main() {
  group('CoreCard border in dark theme', () {
    for (final CoreCardVariant variant in CoreCardVariant.values) {
      testWidgets('${variant.name}: visible border with outline color', (
        WidgetTester tester,
      ) async {
        await _pumpCard(
          tester,
          themeMode: CoreThemeMode.dark,
          variant: variant,
        );
        final BorderSide side = _expectVisibleBorder(tester);

        final BuildContext ctx = tester.element(find.byKey(const Key('subject')));
        final ColorTokens colors = CoreDesignTokens.of(ctx).colors;
        expect(
          side.color,
          colors.outline,
          reason: 'border color must be tokens.colors.outline so it adapts '
              'to the active theme',
        );
      });
    }
  });

  group('CoreCard border in light theme', () {
    for (final CoreCardVariant variant in CoreCardVariant.values) {
      testWidgets('${variant.name}: visible border with outline color', (
        WidgetTester tester,
      ) async {
        await _pumpCard(
          tester,
          themeMode: CoreThemeMode.light,
          variant: variant,
        );
        final BorderSide side = _expectVisibleBorder(tester);

        final BuildContext ctx = tester.element(find.byKey(const Key('subject')));
        final ColorTokens colors = CoreDesignTokens.of(ctx).colors;
        expect(side.color, colors.outline);
      });
    }
  });
}
