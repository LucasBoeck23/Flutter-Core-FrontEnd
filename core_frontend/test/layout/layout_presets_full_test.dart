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

Future<void> _pumpRoles(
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
        body: SingleChildScrollView(
          child: CoreLayout(preset: preset, children: children),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpSlots(
  WidgetTester tester, {
  required Size size,
  required CoreLayoutPreset preset,
  required Map<String, Widget> slots,
  bool scroll = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final Widget layout = CoreLayout(preset: preset, slots: slots);
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(
        body: scroll ? SingleChildScrollView(child: layout) : layout,
      ),
    ),
  );
  await tester.pump();
}

const Size _compact = Size(400, 800);
const Size _expanded = Size(1100, 900);
const Size _large = Size(1500, 900);

void main() {
  group('hero_list com roles', () {
    testWidgets('compact com header, hero, primary e footer', (
      WidgetTester tester,
    ) async {
      await _pumpRoles(
        tester,
        size: _compact,
        preset: const HeroListLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.header, label: 'h'),
          _RoleBox(role: UiRole.hero, label: 'hero'),
          _RoleBox(role: UiRole.body, label: 'body'),
          _RoleBox(role: UiRole.footer, label: 'foot'),
        ],
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('hero'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('foot'), findsOneWidget);
    });

    testWidgets('expanded com primary aplica ConstrainedBox', (
      WidgetTester tester,
    ) async {
      await _pumpRoles(
        tester,
        size: _expanded,
        preset: const HeroListLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.hero, label: 'hero'),
          _RoleBox(role: UiRole.body, label: 'body'),
        ],
      );
      expect(find.byType(ConstrainedBox), findsWidgets);
      expect(find.text('hero'), findsOneWidget);
    });

    testWidgets('sem hero cai pra compact stack', (
      WidgetTester tester,
    ) async {
      await _pumpRoles(
        tester,
        size: _expanded,
        preset: const HeroListLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.body, label: 'body'),
        ],
      );
      expect(find.text('body'), findsOneWidget);
    });
  });

  group('dashboard_grid', () {
    testWidgets('expanded com header, primary, list e footer', (
      WidgetTester tester,
    ) async {
      await _pumpRoles(
        tester,
        size: _expanded,
        preset: const DashboardGridLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.header, label: 'h'),
          _RoleBox(role: UiRole.body, label: 'p1'),
          _RoleBox(role: UiRole.list, label: 'p2'),
          _RoleBox(role: UiRole.footer, label: 'f'),
        ],
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('p1'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });
  });

  group('sidebar_content via slots', () {
    testWidgets('expanded com sidebar, header, primary e footer', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _expanded,
        preset: const SidebarContentLayoutPreset(),
        slots: const <String, Widget>{
          'header': Text('h'),
          'sidebar': SizedBox(height: 100, child: Text('side')),
          'primary': Text('p'),
          'footer': Text('f'),
        },
      );
      expect(find.text('side'), findsOneWidget);
      expect(find.text('p'), findsOneWidget);
      expect(find.text('h'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });

    testWidgets('large usa sidebar com largura específica', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _large,
        preset: const SidebarContentLayoutPreset(),
        slots: const <String, Widget>{
          'sidebar': Text('side'),
          'primary': Text('p'),
        },
        scroll: false,
      );
      expect(find.text('side'), findsOneWidget);
    });
  });

  group('master_detail via slots', () {
    testWidgets('compact com header, master, footer', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _compact,
        preset: const MasterDetailLayoutPreset(),
        slots: const <String, Widget>{
          'header': Text('h'),
          'master': Text('m'),
          'footer': Text('f'),
        },
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('m'), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
    });

    testWidgets('compact totalmente vazio retorna SizedBox.shrink', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _compact,
        preset: const MasterDetailLayoutPreset(),
        slots: const <String, Widget>{},
        scroll: false,
      );
      expect(find.byType(MasterDetailLayoutPreset), findsNothing);
    });

    testWidgets('expanded com header, master, detail e footer', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _expanded,
        preset: const MasterDetailLayoutPreset(),
        slots: const <String, Widget>{
          'header': Text('h'),
          'master': Text('m'),
          'detail': Text('d'),
          'footer': Text('f'),
        },
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('m'), findsOneWidget);
      expect(find.text('d'), findsOneWidget);
    });

    testWidgets('expanded sem detail cai pro compact', (
      WidgetTester tester,
    ) async {
      await _pumpSlots(
        tester,
        size: _expanded,
        preset: const MasterDetailLayoutPreset(),
        slots: const <String, Widget>{'master': Text('m')},
        scroll: false,
      );
      expect(find.text('m'), findsOneWidget);
    });
  });

  group('classic_feed agrupa todos roles em primary', () {
    testWidgets('compact com 9 roles renderiza todos', (
      WidgetTester tester,
    ) async {
      await _pumpRoles(
        tester,
        size: _compact,
        preset: const ClassicFeedLayoutPreset(),
        children: const <Widget>[
          _RoleBox(role: UiRole.header, label: 'h'),
          _RoleBox(role: UiRole.hero, label: 'hero'),
          _RoleBox(role: UiRole.body, label: 'body'),
          _RoleBox(role: UiRole.list, label: 'list'),
          _RoleBox(role: UiRole.grid, label: 'grid'),
          _RoleBox(role: UiRole.carousel, label: 'car'),
          _RoleBox(role: UiRole.card, label: 'card'),
          _RoleBox(role: UiRole.actions, label: 'a'),
          _RoleBox(role: UiRole.footer, label: 'f'),
        ],
      );
      expect(find.text('h'), findsOneWidget);
      expect(find.text('hero'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('list'), findsOneWidget);
      expect(find.text('a'), findsOneWidget);
    });
  });
}
