import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpAtSize(
  WidgetTester tester,
  Size size,
  CoreResponsive<int> r,
  ValueSetter<int> capture,
) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Builder(
        builder: (BuildContext context) {
          capture(r.resolve(context));
          return const SizedBox.shrink();
        },
      ),
    ),
  );
}

void main() {
  group('CoreResponsive', () {
    test('default constructor com defaultValue só', () {
      const CoreResponsive<int> r = CoreResponsive<int>(defaultValue: 7);
      expect(r.compact, isNull);
      expect(r.medium, isNull);
      expect(r.expanded, isNull);
      expect(r.large, isNull);
      expect(r.defaultValue, 7);
    });

    test('CoreResponsive.all preenche apenas defaultValue', () {
      final CoreResponsive<String> r = CoreResponsive<String>.all('x');
      expect(r.defaultValue, 'x');
      expect(r.compact, isNull);
    });

    test('==/hashCode coerentes', () {
      const CoreResponsive<int> a = CoreResponsive<int>(
        defaultValue: 1,
        compact: 2,
      );
      const CoreResponsive<int> b = CoreResponsive<int>(
        defaultValue: 1,
        compact: 2,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('!= quando defaultValue difere', () {
      const CoreResponsive<int> a = CoreResponsive<int>(defaultValue: 1);
      const CoreResponsive<int> b = CoreResponsive<int>(defaultValue: 2);
      expect(a == b, false);
    });
  });

  group('CoreResponsive.resolve', () {
    testWidgets('compact retorna valor compact', (WidgetTester tester) async {
      int? captured;
      const CoreResponsive<int> r = CoreResponsive<int>(
        defaultValue: 0,
        compact: 1,
      );
      await _pumpAtSize(tester, const Size(400, 800), r, (v) => captured = v);
      expect(captured, 1);
    });

    testWidgets('medium retorna valor medium', (WidgetTester tester) async {
      int? captured;
      const CoreResponsive<int> r = CoreResponsive<int>(
        defaultValue: 0,
        medium: 2,
      );
      await _pumpAtSize(tester, const Size(700, 800), r, (v) => captured = v);
      expect(captured, 2);
    });

    testWidgets('expanded retorna valor expanded', (WidgetTester tester) async {
      int? captured;
      const CoreResponsive<int> r = CoreResponsive<int>(
        defaultValue: 0,
        expanded: 3,
      );
      await _pumpAtSize(tester, const Size(1000, 800), r, (v) => captured = v);
      expect(captured, 3);
    });

    testWidgets('large retorna valor large', (WidgetTester tester) async {
      int? captured;
      const CoreResponsive<int> r = CoreResponsive<int>(
        defaultValue: 0,
        large: 4,
      );
      await _pumpAtSize(tester, const Size(1500, 800), r, (v) => captured = v);
      expect(captured, 4);
    });

    testWidgets('cai em defaultValue quando breakpoint específico é null', (
      WidgetTester tester,
    ) async {
      int? captured;
      const CoreResponsive<int> r = CoreResponsive<int>(
        defaultValue: 99,
        large: 4,
      );
      await _pumpAtSize(tester, const Size(400, 800), r, (v) => captured = v);
      expect(captured, 99);
    });
  });
}
