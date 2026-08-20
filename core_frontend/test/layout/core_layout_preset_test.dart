import 'package:core_frontend/core_frontend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreLayoutPreset', () {
    test('list contém 10 presets registrados', () {
      final List<String> all = CoreLayoutPreset.list();
      expect(all, hasLength(10));
      expect(all, containsAll(<String>[
        'classic_feed',
        'hero_list',
        'dashboard_grid',
        'sidebar_content',
        'master_detail',
        'wizard_flow',
        'content_with_state',
        'tabbed_layout',
        'search_results',
        'modal_sheet',
      ]));
    });

    test('byName válido retorna preset com nome correto', () {
      final CoreLayoutPreset p = CoreLayoutPreset.byName('classic_feed');
      expect(p.name, 'classic_feed');
    });

    test('byName inválido lança ArgumentError', () {
      expect(
        () => CoreLayoutPreset.byName('inexistente'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('==/hashCode/toString', () {
      const ClassicFeedLayoutPreset a = ClassicFeedLayoutPreset();
      const ClassicFeedLayoutPreset b = ClassicFeedLayoutPreset();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.toString(), contains('classic_feed'));
    });

    test('!= entre presets de tipo diferente', () {
      const ClassicFeedLayoutPreset a = ClassicFeedLayoutPreset();
      const HeroListLayoutPreset b = HeroListLayoutPreset();
      expect(a == b, false);
    });
  });
}
