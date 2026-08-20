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
  group('UiRoleProvider', () {
    test('CoreList se identifica como UiRole.list', () {
      const CoreList list = CoreList(items: <Widget>[]);
      expect(list.uiRole, UiRole.list);
      expect(list, isA<UiRoleProvider>());
    });

    test('CoreCard se identifica como UiRole.card', () {
      const CoreCard card = CoreCard();
      expect(card.uiRole, UiRole.card);
    });

    test('CoreGrid se identifica como UiRole.grid', () {
      const CoreGrid grid = CoreGrid(children: <Widget>[]);
      expect(grid.uiRole, UiRole.grid);
    });

    test('CoreCarousel se identifica como UiRole.carousel', () {
      const CoreCarousel carousel = CoreCarousel(items: <Widget>[]);
      expect(carousel.uiRole, UiRole.carousel);
    });

    test('CoreAppShell se identifica como UiRole.shell', () {
      final CoreAppShell shell = CoreAppShell(
        destinations: const <CoreAppShellDestination>[
          CoreAppShellDestination(icon: Icon(Icons.home), label: 'a'),
          CoreAppShellDestination(icon: Icon(Icons.menu), label: 'b'),
        ],
        selectedIndex: 0,
        onDestinationSelected: _noop,
      );
      expect(shell.uiRole, UiRole.shell);
    });
  });

  group('UiRoleScope', () {
    testWidgets(
      'CoreCard dentro de CoreList lê role=list pelo UiRoleScope.maybeOf',
      (WidgetTester tester) async {
        UiRole? observedRole;

        await tester.pumpWidget(
          CoreApp(
            storage: const _NoopStorage(),
            home: Scaffold(
              body: CoreList(
                items: <Widget>[
                  Builder(
                    builder: (BuildContext ctx) {
                      observedRole = UiRoleScope.maybeOf(ctx);
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          observedRole,
          UiRole.list,
          reason: 'descendente de CoreList deve enxergar role=list',
        );
      },
    );

    testWidgets(
      'CoreCard fora de qualquer scope retorna role=null',
      (WidgetTester tester) async {
        UiRole? observedRole = UiRole.list; // valor inicial pra detectar mudança

        await tester.pumpWidget(
          CoreApp(
            storage: const _NoopStorage(),
            home: Scaffold(
              body: Builder(
                builder: (BuildContext ctx) {
                  observedRole = UiRoleScope.maybeOf(ctx);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pump();

        expect(observedRole, isNull);
      },
    );
  });
}

void _noop(int _) {}
