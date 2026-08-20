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

const List<CoreAppShellDestination> _twoDestinations =
    <CoreAppShellDestination>[
  CoreAppShellDestination(icon: Icon(Icons.home), label: 'Home'),
  CoreAppShellDestination(icon: Icon(Icons.settings), label: 'Config'),
];

Future<void> _pump(
  WidgetTester tester,
  Size size,
  CoreAppShell shell,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    CoreApp(storage: const _NoopStorage(), home: shell),
  );
  await tester.pump();
}

void main() {
  group('CoreAppShellDestination', () {
    test('aceita label dinâmico via construtor non-const', () {
      const Icon icon = Icon(Icons.home);
      // ignore: prefer_const_constructors
      final CoreAppShellDestination a = CoreAppShellDestination(
        icon: icon,
        label: 'home-${DateTime.now().microsecondsSinceEpoch}',
      );
      expect(a.label, startsWith('home-'));
      expect(a.icon, icon);
    });

    test('mesma instância é igual a si mesma', () {
      const Icon icon = Icon(Icons.home);
      const CoreAppShellDestination a = CoreAppShellDestination(
        icon: icon,
        label: 'Home',
      );
      const CoreAppShellDestination b = CoreAppShellDestination(
        icon: icon,
        label: 'Home',
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('!= quando label difere', () {
      const Icon icon = Icon(Icons.home);
      const CoreAppShellDestination a = CoreAppShellDestination(
        icon: icon,
        label: 'A',
      );
      const CoreAppShellDestination b = CoreAppShellDestination(
        icon: icon,
        label: 'B',
      );
      expect(a == b, false);
    });
  });

  group('CoreAppShell asserts', () {
    test('exige >= 2 destinos', () {
      expect(
        () => CoreAppShell(
          destinations: const <CoreAppShellDestination>[
            CoreAppShellDestination(icon: Icon(Icons.home), label: 'Home'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('exige selectedIndex válido', () {
      expect(
        () => CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 5,
          onDestinationSelected: (_) {},
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('CoreAppShell breakpoints', () {
    testWidgets('compact: usa BottomNavigationBar', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('body'),
        ),
      );
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('medium: usa NavigationRail', (WidgetTester tester) async {
      await _pump(
        tester,
        const Size(720, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('body'),
        ),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
    });

    testWidgets('expanded: usa NavigationDrawer', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(1100, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('body'),
        ),
      );
      expect(find.byType(NavigationDrawer), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
    });

    testWidgets('clique muda destino selecionado', (
      WidgetTester tester,
    ) async {
      int selected = 0;
      await _pump(
        tester,
        const Size(400, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: selected,
          onDestinationSelected: (int i) => selected = i,
          body: const Text('body'),
        ),
      );
      await tester.tap(find.text('Config'));
      expect(selected, 1);
    });

    testWidgets('semanticLabel envolve em Semantics quando set', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          semanticLabel: 'shell',
          body: const Text('body'),
        ),
      );
      expect(find.bySemanticsLabel('shell'), findsOneWidget);
    });

    testWidgets('appBar é renderizado quando passado', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          appBar: AppBar(title: const Text('título')),
          body: const Text('body'),
        ),
      );
      expect(find.text('título'), findsOneWidget);
    });

    testWidgets('bottomBar empilha junto do BottomNavigationBar', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const Size(400, 800),
        CoreAppShell(
          destinations: _twoDestinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('body'),
          bottomBar: const Text('bottom-bar-extra'),
        ),
      );
      expect(find.text('bottom-bar-extra'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('uiRole é UiRole.shell', (WidgetTester tester) async {
      final CoreAppShell shell = CoreAppShell(
        destinations: _twoDestinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      );
      expect(shell.uiRole, UiRole.shell);
    });
  });
}
