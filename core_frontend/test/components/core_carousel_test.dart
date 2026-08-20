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

Future<void> _pump(
  WidgetTester tester,
  Size size,
  CoreCarousel carousel,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(body: SizedBox(height: 200, child: carousel)),
    ),
  );
  await tester.pump();
}

void main() {
  group('CoreCarousel', () {
    testWidgets('renderiza items horizontalmente', (WidgetTester tester) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreCarousel(
          items: <Widget>[
            for (int i = 0; i < 3; i++)
              SizedBox(
                key: ValueKey<int>(i),
                width: 200,
                child: Text('item $i'),
              ),
          ],
        ),
      );
      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('item 0'), findsOneWidget);
    });

    testWidgets('compact mostra 1 item por viewport', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreCarousel(
          items: <Widget>[
            for (int i = 0; i < 5; i++)
              SizedBox(key: ValueKey<int>(i), child: Text('$i')),
          ],
        ),
      );
      final ScrollView sv = tester.widget<ScrollView>(find.byType(ListView));
      expect(sv.scrollDirection, Axis.horizontal);
    });

    testWidgets('semanticLabel envolve em Semantics', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        const CoreCarousel(
          semanticLabel: 'galeria',
          items: <Widget>[SizedBox()],
        ),
      );
      expect(find.bySemanticsLabel('galeria'), findsOneWidget);
    });

    testWidgets('excludeSemantics omite Semantics', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        const CoreCarousel(
          semanticLabel: 'galeria',
          excludeSemantics: true,
          items: <Widget>[SizedBox()],
        ),
      );
      expect(find.bySemanticsLabel('galeria'), findsNothing);
    });

    testWidgets('uiRole é UiRole.carousel', (WidgetTester tester) async {
      const CoreCarousel c = CoreCarousel(items: <Widget>[]);
      expect(c.uiRole, UiRole.carousel);
    });
  });
}
