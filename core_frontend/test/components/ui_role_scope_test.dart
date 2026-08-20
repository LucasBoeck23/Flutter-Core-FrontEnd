import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UiRoleScope', () {
    testWidgets('maybeOf retorna null sem ancestral', (
      WidgetTester tester,
    ) async {
      UiRole? captured;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (BuildContext context) {
              captured = UiRoleScope.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured, isNull);
    });

    testWidgets('maybeOf retorna o role do ancestral', (
      WidgetTester tester,
    ) async {
      UiRole? captured;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: UiRoleScope(
            role: UiRole.list,
            child: Builder(
              builder: (BuildContext context) {
                captured = UiRoleScope.maybeOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(captured, UiRole.list);
    });

    testWidgets('updateShouldNotify dispara quando role muda', (
      WidgetTester tester,
    ) async {
      int builds = 0;
      Widget tree(UiRole r) => Directionality(
            textDirection: TextDirection.ltr,
            child: UiRoleScope(
              role: r,
              child: Builder(
                builder: (BuildContext context) {
                  UiRoleScope.maybeOf(context);
                  builds++;
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
      await tester.pumpWidget(tree(UiRole.list));
      final int afterFirst = builds;
      await tester.pumpWidget(tree(UiRole.grid));
      expect(builds, greaterThan(afterFirst));
    });
  });
}
