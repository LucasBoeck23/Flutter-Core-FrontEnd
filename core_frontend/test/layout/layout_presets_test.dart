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

Future<void> _pumpLayout(
  WidgetTester tester, {
  required Size viewSize,
  required CoreLayoutPreset preset,
  required Map<String, Widget> slots,
}) async {
  tester.view.physicalSize = viewSize;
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
          child: CoreLayout(preset: preset, slots: slots),
        ),
      ),
    ),
  );
  await tester.pump();
}

const Size _compact = Size(400, 800);
const Size _medium = Size(720, 900);
const Size _expanded = Size(1100, 900);
const Size _large = Size(1440, 900);

Widget _slot(String label) => Container(
      key: ValueKey<String>('slot-$label'),
      height: 80,
      color: const Color(0xFF000000),
      alignment: Alignment.center,
      child: Text(label),
    );

Widget _heroSlot(String label) => Container(
      key: ValueKey<String>('slot-$label'),
      height: 320,
      color: const Color(0xFF000000),
      alignment: Alignment.center,
      child: Text(label),
    );

void main() {
  // ===================================================================
  // classic_feed: stacks everything in canonical order on every breakpoint
  // ===================================================================
  group('classic_feed', () {
    testWidgets('compact: header → primary → footer (top to bottom)', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _compact,
        preset: CoreLayoutPreset.byName('classic_feed'),
        slots: <String, Widget>{
          'header': _slot('H'),
          'primary': _slot('P'),
          'footer': _slot('F'),
        },
      );
      final double h = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-H'))).dy;
      final double p = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-P'))).dy;
      final double f = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-F'))).dy;
      expect(h, lessThan(p));
      expect(p, lessThan(f));
    });

    testWidgets('large: still stacks (no split)', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _large,
        preset: CoreLayoutPreset.byName('classic_feed'),
        slots: <String, Widget>{
          'primary': _slot('P'),
          'footer': _slot('F'),
        },
      );
      final double p = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-P'))).dy;
      final double f = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-F'))).dy;
      expect(p, lessThan(f));
    });
  });

  // ===================================================================
  // hero_list: hero on top + primary below at any breakpoint
  // ===================================================================
  group('hero_list', () {
    testWidgets('compact: hero above primary', (WidgetTester tester) async {
      await _pumpLayout(
        tester,
        viewSize: _compact,
        preset: CoreLayoutPreset.byName('hero_list'),
        slots: <String, Widget>{
          'hero': _heroSlot('HERO'),
          'primary': _slot('LIST'),
        },
      );
      final double h = tester.getBottomLeft(find.byKey(const ValueKey<String>('slot-HERO'))).dy;
      final double l = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-LIST'))).dy;
      expect(h, lessThanOrEqualTo(l));
    });

    testWidgets('large: hero above primary (still vertical)', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _large,
        preset: CoreLayoutPreset.byName('hero_list'),
        slots: <String, Widget>{
          'hero': _heroSlot('HERO'),
          'primary': _slot('LIST'),
        },
      );
      final double h = tester.getBottomLeft(find.byKey(const ValueKey<String>('slot-HERO'))).dy;
      final double l = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-LIST'))).dy;
      expect(h, lessThanOrEqualTo(l));

      // Hero spans (almost) full screen width
      final Size heroSize = tester.getSize(find.byKey(const ValueKey<String>('slot-HERO')));
      expect(heroSize.width, greaterThan(_large.width * 0.85));

      // Primary is constrained narrower than the hero (max-width applied)
      final Size listSize = tester.getSize(find.byKey(const ValueKey<String>('slot-LIST')));
      expect(listSize.width, lessThanOrEqualTo(1080));
      expect(listSize.width, lessThan(heroSize.width));
    });
  });

  // ===================================================================
  // dashboard_grid: stacks in compact, splits primary 2 + secondary 1 in wide
  // ===================================================================
  group('dashboard_grid', () {
    testWidgets('compact: primary above secondary', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _compact,
        preset: CoreLayoutPreset.byName('dashboard_grid'),
        slots: <String, Widget>{
          'primary': _slot('P'),
          'secondary': _slot('S'),
        },
      );
      final double p = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-P'))).dy;
      final double s = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-S'))).dy;
      expect(p, lessThan(s));
    });

    testWidgets('expanded: primary left + secondary right with 2:1 ratio', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('dashboard_grid'),
        slots: <String, Widget>{
          'primary': _slot('P'),
          'secondary': _slot('S'),
        },
      );
      final Rect pRect = tester.getRect(find.byKey(const ValueKey<String>('slot-P')));
      final Rect sRect = tester.getRect(find.byKey(const ValueKey<String>('slot-S')));
      // Side-by-side: P is to the left of S
      expect(pRect.right, lessThanOrEqualTo(sRect.left));
      // 2:1 width ratio (primary twice as wide as secondary)
      expect(pRect.width / sRect.width, closeTo(2.0, 0.15));
    });

    testWidgets('expanded with header: header rendered above the row', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('dashboard_grid'),
        slots: <String, Widget>{
          'header': _slot('H'),
          'primary': _slot('P'),
          'secondary': _slot('S'),
        },
      );
      final double h = tester.getBottomLeft(find.byKey(const ValueKey<String>('slot-H'))).dy;
      final double p = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-P'))).dy;
      expect(h, lessThanOrEqualTo(p));
    });
  });

  // ===================================================================
  // sidebar_content
  // ===================================================================
  group('sidebar_content', () {
    testWidgets('compact: sidebar above primary', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _compact,
        preset: CoreLayoutPreset.byName('sidebar_content'),
        slots: <String, Widget>{
          'sidebar': _slot('SB'),
          'primary': _slot('P'),
        },
      );
      final double sb = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-SB'))).dy;
      final double p = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-P'))).dy;
      expect(sb, lessThan(p));
    });

    testWidgets('expanded: sidebar left of primary', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('sidebar_content'),
        slots: <String, Widget>{
          'sidebar': _slot('SB'),
          'primary': _slot('P'),
        },
      );
      final Rect sbRect = tester.getRect(find.byKey(const ValueKey<String>('slot-SB')));
      final Rect pRect = tester.getRect(find.byKey(const ValueKey<String>('slot-P')));
      expect(sbRect.right, lessThanOrEqualTo(pRect.left));
      // Sidebar has fixed width in [240, 360]
      expect(sbRect.width, greaterThanOrEqualTo(240));
      expect(sbRect.width, lessThanOrEqualTo(360));
    });

    testWidgets('expanded with header: header above the row', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('sidebar_content'),
        slots: <String, Widget>{
          'header': _slot('H'),
          'sidebar': _slot('SB'),
          'primary': _slot('P'),
        },
      );
      final double h = tester.getBottomLeft(find.byKey(const ValueKey<String>('slot-H'))).dy;
      final double sb = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-SB'))).dy;
      expect(h, lessThanOrEqualTo(sb));
    });
  });

  // ===================================================================
  // master_detail: only master in compact/medium, side-by-side in wide
  // ===================================================================
  group('master_detail', () {
    testWidgets('compact: only master is rendered', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _compact,
        preset: CoreLayoutPreset.byName('master_detail'),
        slots: <String, Widget>{
          'master': _slot('M'),
          'detail': _slot('D'),
        },
      );
      expect(find.byKey(const ValueKey<String>('slot-M')), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('slot-D')),
        findsNothing,
        reason: 'detail must NOT render in compact: navigation is the '
            'consumer app responsibility',
      );
    });

    testWidgets('medium: only master is rendered', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _medium,
        preset: CoreLayoutPreset.byName('master_detail'),
        slots: <String, Widget>{
          'master': _slot('M'),
          'detail': _slot('D'),
        },
      );
      expect(find.byKey(const ValueKey<String>('slot-M')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('slot-D')), findsNothing);
    });

    testWidgets('expanded: master left + detail right with 1:2 ratio', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('master_detail'),
        slots: <String, Widget>{
          'master': _slot('M'),
          'detail': _slot('D'),
        },
      );
      final Rect mRect = tester.getRect(find.byKey(const ValueKey<String>('slot-M')));
      final Rect dRect = tester.getRect(find.byKey(const ValueKey<String>('slot-D')));
      expect(mRect.right, lessThanOrEqualTo(dRect.left));
      expect(dRect.width / mRect.width, closeTo(2.0, 0.15));
    });

    testWidgets('expanded with header: header above the row', (
      WidgetTester tester,
    ) async {
      await _pumpLayout(
        tester,
        viewSize: _expanded,
        preset: CoreLayoutPreset.byName('master_detail'),
        slots: <String, Widget>{
          'header': _slot('H'),
          'master': _slot('M'),
          'detail': _slot('D'),
        },
      );
      final double h = tester.getBottomLeft(find.byKey(const ValueKey<String>('slot-H'))).dy;
      final double m = tester.getTopLeft(find.byKey(const ValueKey<String>('slot-M'))).dy;
      expect(h, lessThanOrEqualTo(m));
    });
  });
}
