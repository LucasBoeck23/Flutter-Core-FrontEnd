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

Future<void> _pump(WidgetTester tester, Size size, CoreGrid grid) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(body: SingleChildScrollView(child: grid)),
    ),
  );
  await tester.pump();
}

List<Widget> _children(int n) => <Widget>[
      for (int i = 0; i < n; i++)
        SizedBox(
          key: ValueKey<int>(i),
          height: 60,
          child: Text('cell-$i'),
        ),
    ];

void main() {
  group('CoreGrid', () {
    testWidgets('renderiza GridView com 6 children', (WidgetTester tester) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreGrid(children: _children(6)),
      );
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('cell-0'), findsOneWidget);
      expect(find.text('cell-5'), findsOneWidget);
    });

    testWidgets('semanticLabel envolve em Semantics', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreGrid(
          semanticLabel: 'painel',
          children: _children(2),
        ),
      );
      expect(find.bySemanticsLabel('painel'), findsOneWidget);
    });

    testWidgets('excludeSemantics omite Semantics', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreGrid(
          semanticLabel: 'painel',
          excludeSemantics: true,
          children: _children(2),
        ),
      );
      expect(find.bySemanticsLabel('painel'), findsNothing);
    });

    testWidgets('uiRole é UiRole.grid', (WidgetTester tester) async {
      const CoreGrid g = CoreGrid(children: <Widget>[]);
      expect(g.uiRole, UiRole.grid);
    });
  });
}
