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

class _FakeProgress extends StatelessWidget implements UiRoleProvider {
  const _FakeProgress();
  @override
  UiRole get uiRole => UiRole.progress;
  @override
  Widget build(BuildContext context) =>
      const SizedBox(key: Key('progress'), height: 8);
}

class _FakeActions extends StatelessWidget implements UiRoleProvider {
  const _FakeActions();
  @override
  UiRole get uiRole => UiRole.actions;
  @override
  Widget build(BuildContext context) =>
      const SizedBox(key: Key('actions'), height: 48);
}

class _FakeSearchBar extends StatelessWidget implements UiRoleProvider {
  const _FakeSearchBar();
  @override
  UiRole get uiRole => UiRole.searchBar;
  @override
  Widget build(BuildContext context) =>
      const SizedBox(key: Key('search'), height: 56);
}

class _FakeHeader extends StatelessWidget implements UiRoleProvider {
  const _FakeHeader();
  @override
  UiRole get uiRole => UiRole.header;
  @override
  Widget build(BuildContext context) =>
      const Text('header', key: Key('header'));
}

Future<void> _pumpLayout(
  WidgetTester tester, {
  required String preset,
  required List<Widget> children,
}) async {
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(
        body: CoreLayout(
          preset: CoreLayoutPreset.byName(preset),
          children: children,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('CoreLayout auto-detect by role', () {
    testWidgets('agrupa filhos por UiRoleProvider em map de roles', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'wizard_flow',
        children: const <Widget>[
          _FakeProgress(),
          Text('body content', key: Key('body')),
          _FakeActions(),
        ],
      );

      expect(find.byKey(const Key('progress')), findsOneWidget);
      expect(find.byKey(const Key('body')), findsOneWidget);
      expect(find.byKey(const Key('actions')), findsOneWidget);
    });

    testWidgets('Widget sem UiRoleProvider cai em UiRole.body', (
      WidgetTester tester,
    ) async {
      // Text é Widget cru; deve ser tratado como body e renderizar normalmente.
      await _pumpLayout(
        tester,
        preset: 'wizard_flow',
        children: const <Widget>[
          Text('só body', key: Key('only-body')),
        ],
      );
      expect(find.byKey(const Key('only-body')), findsOneWidget);
    });
  });

  group('wizard_flow preset', () {
    testWidgets('renderiza progress, body e actions juntos', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'wizard_flow',
        children: const <Widget>[
          _FakeProgress(),
          Text('formulário', key: Key('body')),
          _FakeActions(),
        ],
      );
      expect(find.byKey(const Key('progress')), findsOneWidget);
      expect(find.byKey(const Key('body')), findsOneWidget);
      expect(find.byKey(const Key('actions')), findsOneWidget);
    });
  });

  group('content_with_state preset', () {
    testWidgets('exibe empty state quando children está vazio', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'content_with_state',
        children: const <Widget>[],
      );
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
      expect(find.text('Nada por aqui ainda'), findsOneWidget);
    });

    testWidgets('exibe conteúdo quando children não está vazio', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'content_with_state',
        children: const <Widget>[
          Text('tem conteúdo aqui', key: Key('content')),
        ],
      );
      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
      expect(find.byKey(const Key('content')), findsOneWidget);
    });
  });

  group('tabbed_layout preset', () {
    testWidgets('renderiza TabBar quando há body widgets', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'tabbed_layout',
        children: const <Widget>[
          Text('aba 1', key: Key('t1')),
          Text('aba 2', key: Key('t2')),
        ],
      );
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TabBarView), findsOneWidget);
    });
  });

  group('search_results preset', () {
    testWidgets('renderiza search bar pinned no topo', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'search_results',
        children: const <Widget>[
          _FakeSearchBar(),
          Text('resultado 1', key: Key('r1')),
        ],
      );
      expect(find.byKey(const Key('search')), findsOneWidget);
      expect(find.byKey(const Key('r1')), findsOneWidget);
    });

    testWidgets('exibe empty state quando não há resultados', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'search_results',
        children: const <Widget>[
          _FakeSearchBar(),
        ],
      );
      expect(find.byIcon(Icons.search_off), findsOneWidget);
      expect(find.text('Sem resultados'), findsOneWidget);
    });
  });

  group('modal_sheet preset', () {
    testWidgets('renderiza header e actions', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        preset: 'modal_sheet',
        children: const <Widget>[
          _FakeHeader(),
          Text('conteúdo', key: Key('content')),
          _FakeActions(),
        ],
      );
      expect(find.byKey(const Key('header')), findsOneWidget);
      expect(find.byKey(const Key('content')), findsOneWidget);
      expect(find.byKey(const Key('actions')), findsOneWidget);
    });
  });

  group('CoreLayoutPreset registry', () {
    test('lista contém os 5 presets clássicos + 5 role-first', () {
      final List<String> all = CoreLayoutPreset.list();
      // Clássicos
      expect(all, contains('classic_feed'));
      expect(all, contains('hero_list'));
      expect(all, contains('dashboard_grid'));
      expect(all, contains('sidebar_content'));
      expect(all, contains('master_detail'));
      // Role-first
      expect(all, contains('wizard_flow'));
      expect(all, contains('content_with_state'));
      expect(all, contains('tabbed_layout'));
      expect(all, contains('search_results'));
      expect(all, contains('modal_sheet'));
    });
  });
}
