import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreConfiguratorState', () {
    test('defaults expõe valores canônicos', () {
      const CoreConfiguratorState s = CoreConfiguratorState.defaults;
      expect(s.themeMode, CoreThemeMode.system);
      expect(s.themePresetName, 'light');
      expect(s.fontScale, 1.0);
      expect(s.layoutPresetName, 'classic_feed');
      expect(s.useCustomTheme, false);
      expect(s.customizedFields, isEmpty);
    });

    test('copyWith preserva campos não-passados', () {
      const CoreConfiguratorState s = CoreConfiguratorState.defaults;
      final CoreConfiguratorState mod = s.copyWith(fontScale: 1.2);
      expect(mod.fontScale, 1.2);
      expect(mod.themeMode, s.themeMode);
      expect(mod.themePresetName, s.themePresetName);
    });

    test('copyWith aceita todos os campos', () {
      final CoreDesignTokens custom = CoreThemePreset.byName('dark').tokens;
      final CoreConfiguratorState mod =
          CoreConfiguratorState.defaults.copyWith(
        themeMode: CoreThemeMode.dark,
        themePresetName: 'dark',
        customTheme: custom,
        useCustomTheme: true,
        customizedFields: <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
        },
        backgroundColor: const Color(0xFF101010),
        fontScale: 1.4,
        layoutMode: CoreLayoutMode.builder,
        layoutPresetName: 'dashboard_grid',
      );
      expect(mod.themeMode, CoreThemeMode.dark);
      expect(mod.layoutMode, CoreLayoutMode.builder);
      expect(mod.layoutPresetName, 'dashboard_grid');
      expect(mod.useCustomTheme, true);
    });

    test('clearCustomTheme zera customTheme e flags', () {
      final CoreDesignTokens custom = CoreThemePreset.byName('dark').tokens;
      final CoreConfiguratorState withCustom =
          CoreConfiguratorState.defaults.copyWith(
        customTheme: custom,
        useCustomTheme: true,
        customizedFields: <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
        },
      );
      final CoreConfiguratorState cleared = withCustom.clearCustomTheme();
      expect(cleared.customTheme, isNull);
      expect(cleared.useCustomTheme, false);
      expect(cleared.customizedFields, isEmpty);
      expect(cleared.themeMode, withCustom.themeMode);
      expect(cleared.themePresetName, withCustom.themePresetName);
    });

    test('==/hashCode coerentes para estados equivalentes', () {
      const CoreConfiguratorState a = CoreConfiguratorState.defaults;
      const CoreConfiguratorState b = CoreConfiguratorState.defaults;
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('!= quando customizedFields diverge', () {
      const CoreConfiguratorState a = CoreConfiguratorState.defaults;
      final CoreConfiguratorState b = a.copyWith(
        customizedFields: <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
        },
      );
      expect(a == b, false);
    });

    test('toString inclui nome de campos', () {
      final String s = CoreConfiguratorState.defaults.toString();
      expect(s, contains('themeMode'));
      expect(s, contains('themePresetName'));
      expect(s, contains('fontScale'));
    });
  });
}
