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

class _RoleBox extends StatelessWidget implements UiRoleProvider {
  const _RoleBox({required this.role, required this.label});
  final UiRole role;
  final String label;

  @override
  UiRole get uiRole => role;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 40, child: Text(label));
}

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required CoreLayoutPreset preset,
  required List<Widget> children,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(
        body: CoreLayout(preset: preset, children: children),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('wizard_flow', () {
    testWidgets('renderiza progress, body, footer e actions', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(400, 800),
        preset: const WizardFlowLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.progress, label: 'prog'),
          _RoleBox(role: UiRole.body, label: 'body'),
          _RoleBox(role: UiRole.footer, label: 'foot'),
          _RoleBox(role: UiRole.actions, label: 'act'),
        ],
      );
      expect(find.text('prog'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('foot'), findsOneWidget);
      expect(find.text('act'), findsOneWidget);
    });

    testWidgets('com slots e roles vazios cai no fallback', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(400, 800),
        preset: const WizardFlowLayoutPreset(),
        children: const <Widget>[],
      );
      expect(find.byType(SizedBox), findsWidgets);
    });
  });

  group('content_with_state', () {
    testWidgets('exibe content + footer + actions juntos', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(400, 800),
        preset: const ContentWithStateLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.body, label: 'body'),
          _RoleBox(role: UiRole.actions, label: 'act'),
          _RoleBox(role: UiRole.footer, label: 'foot'),
        ],
      );
      expect(find.text('body'), findsOneWidget);
      expect(find.text('act'), findsOneWidget);
      expect(find.text('foot'), findsOneWidget);
    });
  });

  group('tabbed_layout', () {
    testWidgets('renderiza tabs + actions + footer', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(1500, 900),
        preset: const TabbedLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.body, label: 'tab1'),
          _RoleBox(role: UiRole.list, label: 'tab2'),
          _RoleBox(role: UiRole.actions, label: 'a'),
          _RoleBox(role: UiRole.footer, label: 'f'),
        ],
      );
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });
  });

  group('search_results', () {
    testWidgets('renderiza search bar + results + actions + footer', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(400, 800),
        preset: const SearchResultsLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.searchBar, label: 'search'),
          _RoleBox(role: UiRole.body, label: 'r1'),
          _RoleBox(role: UiRole.list, label: 'r2'),
          _RoleBox(role: UiRole.actions, label: 'a'),
          _RoleBox(role: UiRole.footer, label: 'f'),
        ],
      );
      expect(find.text('search'), findsOneWidget);
      expect(find.text('r1'), findsOneWidget);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });
  });

  group('modal_sheet', () {
    testWidgets('renderiza header, content (todos roles), actions, footer', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        size: const Size(400, 800),
        preset: const ModalSheetLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.header, label: 'h'),
          _RoleBox(role: UiRole.hero, label: 'hero'),
          _RoleBox(role: UiRole.body, label: 'body'),
          _RoleBox(role: UiRole.carousel, label: 'car'),
          _RoleBox(role: UiRole.grid, label: 'grid'),
          _RoleBox(role: UiRole.list, label: 'list'),
          _RoleBox(role: UiRole.card, label: 'card'),
          _RoleBox(role: UiRole.actions, label: 'a'),
          _RoleBox(role: UiRole.footer, label: 'f'),
        ],
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('hero'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });
  });
}
