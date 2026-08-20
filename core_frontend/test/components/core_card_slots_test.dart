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

Future<void> _pumpCard(
  WidgetTester tester, {
  Widget? leading,
  Widget? title,
  Widget? subtitle,
  Widget? content,
  Widget? trailing,
  List<Widget>? actions,
}) async {
  await tester.pumpWidget(
    CoreApp(
      storage: const _NoopStorage(),
      home: Scaffold(
        body: SizedBox(
          width: 360,
          child: CoreCard(
            key: const Key('subject'),
            leading: leading,
            title: title,
            subtitle: subtitle,
            content: content,
            trailing: trailing,
            actions: actions,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'CoreCard renderiza apenas os slots fornecidos (leading + title)',
    (WidgetTester tester) async {
      await _pumpCard(
        tester,
        leading: const Icon(Icons.star, key: Key('leading')),
        title: const Text('título', key: Key('title')),
      );

      expect(find.byKey(const Key('leading')), findsOneWidget);
      expect(find.byKey(const Key('title')), findsOneWidget);
    },
  );

  testWidgets(
    'CoreCard com TODOS os slots renderiza cada um separadamente',
    (WidgetTester tester) async {
      await _pumpCard(
        tester,
        leading: const Icon(Icons.star, key: Key('leading')),
        title: const Text('título', key: Key('title')),
        subtitle: const Text('subtítulo', key: Key('subtitle')),
        content: const Text('corpo', key: Key('content')),
        trailing: const Icon(Icons.info, key: Key('trailing')),
        actions: const <Widget>[
          Icon(Icons.more_vert, key: Key('actions')),
        ],
      );

      for (final String k in <String>[
        'leading',
        'title',
        'subtitle',
        'content',
        'trailing',
        'actions',
      ]) {
        expect(
          find.byKey(Key(k)),
          findsOneWidget,
          reason: 'slot $k deve ser renderizado quando fornecido',
        );
      }
    },
  );

  testWidgets(
    'CoreCard sem nenhum slot ainda renderiza a surface (Material)',
    (WidgetTester tester) async {
      await _pumpCard(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('subject')),
          matching: find.byType(Material),
        ),
        findsAtLeastNWidgets(1),
      );
    },
  );

  testWidgets(
    'CoreCard.onTap dispara InkWell tap',
    (WidgetTester tester) async {
      int taps = 0;

      await tester.pumpWidget(
        CoreApp(
          storage: const _NoopStorage(),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: CoreCard(
                key: const Key('subject'),
                title: const Text('tap me', key: Key('title')),
                onTap: () => taps++,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('subject')));
      await tester.pump();

      expect(taps, 1);
    },
  );
}
