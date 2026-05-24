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

class _ThemeProbe extends StatefulWidget {
  const _ThemeProbe({super.key});

  @override
  State<_ThemeProbe> createState() => _ThemeProbeState();
}

class _ThemeProbeState extends State<_ThemeProbe> {
  final List<ThemeData> observedThemes = <ThemeData>[];

  @override
  Widget build(BuildContext context) {
    observedThemes.add(Theme.of(context));
    return const SizedBox.shrink();
  }
}

void main() {
  testWidgets(
    'CoreApp reusa instância de ThemeData entre rebuilds que não mudaram '
    'o state (cache)',
    (WidgetTester tester) async {
      final GlobalKey<_ThemeProbeState> probeKey =
          GlobalKey<_ThemeProbeState>();

      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: _ThemeProbe(key: probeKey),
        ),
      );
      await tester.pumpAndSettle();

      // Rebuild forçado sem mudar state. O cache deve devolver mesma
      // instância de ThemeData.
      tester.element(find.byKey(probeKey)).markNeedsBuild();
      await tester.pumpAndSettle();

      final List<ThemeData> seen = probeKey.currentState!.observedThemes;
      expect(
        seen.length,
        greaterThanOrEqualTo(2),
        reason: 'esperava ao menos 2 builds capturados',
      );
      expect(
        identical(seen.first, seen.last),
        isTrue,
        reason: 'cache de ResolvedTheme deve devolver a mesma instância de '
            'ThemeData quando o state não muda',
      );
    },
  );

  testWidgets(
    'CoreApp produz ThemeData com brightness diferente quando state muda',
    (WidgetTester tester) async {
      final GlobalKey<_ThemeProbeState> probeKey =
          GlobalKey<_ThemeProbeState>();

      await tester.pumpWidget(
        CoreApp(
          // Começa explicitamente em light pra garantir mudança visível.
          initialState: CoreConfiguratorState.defaults.copyWith(
            themeMode: CoreThemeMode.light,
          ),
          storage: const _NoopStorage(),
          home: _ThemeProbe(key: probeKey),
        ),
      );
      await tester.pumpAndSettle();
      final ThemeData beforeTheme = probeKey.currentState!.observedThemes.last;
      expect(beforeTheme.brightness, Brightness.light);

      // Muda para dark; CoreApp deve invalidar cache e propagar novo theme.
      final BuildContext probeContext = tester.element(find.byKey(probeKey));
      CoreInheritedState.of(probeContext).setThemeMode(CoreThemeMode.dark);
      await tester.pumpAndSettle();

      final ThemeData afterTheme = probeKey.currentState!.observedThemes.last;
      expect(
        afterTheme.brightness,
        Brightness.dark,
        reason: 'após setThemeMode(dark), Theme.of deve refletir dark',
      );
      expect(
        identical(beforeTheme, afterTheme),
        isFalse,
        reason: 'ThemeData deve ser nova instância (cache invalidado)',
      );
    },
  );
}
