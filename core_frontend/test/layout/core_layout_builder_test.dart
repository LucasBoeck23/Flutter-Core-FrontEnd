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

void main() {
  testWidgets(
    'CoreLayout devolve o widget que o builder retornou',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              builder: (BuildContext _, CoreLayoutContext _) {
                return const Text(
                  'rendered-by-builder',
                  key: Key('subject'),
                );
              },
              slots: const <String, Widget>{},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('subject')), findsOneWidget);
      expect(find.text('rendered-by-builder'), findsOneWidget);
    },
  );

  testWidgets(
    'CoreLayout renderiza placeholder em debug quando builder retorna null',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              builder: (BuildContext _, CoreLayoutContext _) => null,
              slots: const <String, Widget>{},
            ),
          ),
        ),
      );
      await tester.pump();

      // Em testes (não-release) o placeholder deve aparecer.
      expect(
        find.textContaining('builder returned null'),
        findsOneWidget,
        reason: 'em modo debug/profile, builder == null deve mostrar '
            'placeholder visível',
      );
    },
  );

  testWidgets(
    'CoreLayout passa breakpoint, tokens e slots para o builder',
    (WidgetTester tester) async {
      CoreLayoutContext? captured;

      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: CoreLayout(
              builder: (BuildContext _, CoreLayoutContext layoutCtx) {
                captured = layoutCtx;
                return const SizedBox(width: 100, height: 100);
              },
              slots: const <String, Widget>{
                'header': SizedBox(key: Key('header'), height: 1),
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(captured, isNotNull);
      expect(captured!.breakpoint, isA<CoreBreakpoint>());
      expect(captured!.tokens, isA<CoreDesignTokens>());
      expect(captured!.slots.containsKey('header'), isTrue);
    },
  );
}
