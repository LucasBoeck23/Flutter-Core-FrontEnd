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

Future<void> _pumpList(
  WidgetTester tester, {
  required CoreListVariant variant,
  required List<Widget> items,
  CoreListAxis axis = CoreListAxis.vertical,
}) async {
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(
        body: SizedBox(
          width: 320,
          child: CoreList(
            key: const Key('subject'),
            variant: variant,
            axis: axis,
            items: items,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'CoreList variant=divided renderiza separadores entre itens',
    (WidgetTester tester) async {
      await _pumpList(
        tester,
        variant: CoreListVariant.divided,
        items: List<Widget>.generate(
          4,
          (int i) => Text('item-$i', key: Key('item-$i')),
        ),
      );

      // 4 itens → 3 separadores. Cada separador é um Container com cor
      // explícita (outline) e altura fixa, embrulhado em Padding.
      // Predicate flexível pra não acoplar a detalhes internos do Container.
      final Finder dividers = find.descendant(
        of: find.byKey(const Key('subject')),
        matching: find.byWidgetPredicate((Widget w) {
          if (w is! Container) {
            return false;
          }
          // Separador tem cor diretamente; itens (Text) não estão dentro
          // de Container colorido.
          return w.color != null && w.child == null;
        }),
      );
      expect(
        dividers.evaluate().length,
        3,
        reason: '4 itens devem produzir 3 separadores',
      );
    },
  );

  testWidgets(
    'CoreList variant=plain não renderiza separadores',
    (WidgetTester tester) async {
      await _pumpList(
        tester,
        variant: CoreListVariant.plain,
        items: List<Widget>.generate(
          4,
          (int i) => Text('item-$i', key: Key('item-$i')),
        ),
      );

      final Finder dividers = find.descendant(
        of: find.byKey(const Key('subject')),
        matching: find.byWidgetPredicate((Widget w) {
          return w is Container && w.color != null && w.child == null;
        }),
      );
      expect(dividers.evaluate(), isEmpty);
    },
  );

  testWidgets(
    'CoreList variant=cards embrulha cada item em um CoreCard',
    (WidgetTester tester) async {
      await _pumpList(
        tester,
        variant: CoreListVariant.cards,
        items: List<Widget>.generate(
          3,
          (int i) => Text('item-$i', key: Key('item-$i')),
        ),
      );

      expect(
        find.byType(CoreCard),
        findsNWidgets(3),
        reason: 'variant=cards deve produzir 1 CoreCard por item',
      );
    },
  );
}
