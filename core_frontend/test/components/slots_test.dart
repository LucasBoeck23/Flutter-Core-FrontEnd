import 'package:core_frontend/src/components/slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('wrapSlot', () {
    test('retorna null quando child é null', () {
      expect(wrapSlot(label: 'x', child: null), isNull);
    });

    test('embrulha em Semantics quando excludeSemantics é falso', () {
      final Widget child = Container();
      final Widget? wrapped = wrapSlot(label: 'x', child: child);
      expect(wrapped, isA<Semantics>());
    });

    test('devolve o child cru quando excludeSemantics é verdadeiro', () {
      final Widget child = Container();
      final Widget? wrapped = wrapSlot(
        label: 'x',
        child: child,
        excludeSemantics: true,
      );
      expect(wrapped, same(child));
    });
  });

  group('wrapSlotMap', () {
    test('retorna mapa com apenas slots não-nulos, indexado por chave', () {
      final Map<String, Widget> result = wrapSlotMap(<String, Widget?>{
        'leading': const SizedBox(key: Key('leading')),
        'title': null,
        'trailing': const SizedBox(key: Key('trailing')),
      });
      expect(result.keys, <String>{'leading', 'trailing'});
      expect(result['leading'], isA<Semantics>());
      expect(result['title'], isNull);
      expect(result['trailing'], isA<Semantics>());
    });

    test('respeita excludeSemantics: true', () {
      final Widget child = Container();
      final Map<String, Widget> result = wrapSlotMap(
        <String, Widget?>{'a': child},
        excludeSemantics: true,
      );
      expect(result['a'], same(child));
    });
  });
}
