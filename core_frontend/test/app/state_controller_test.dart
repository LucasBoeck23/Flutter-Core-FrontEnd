import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CoreConfiguratorStateController makeController({
    CoreConfiguratorState? initial,
  }) {
    return CoreConfiguratorStateController(
      initialState: initial ?? CoreConfiguratorState.defaults,
    );
  }

  group('setThemeMode', () {
    test('changes themeMode without touching preset when not in HC', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.dark);
      expect(c.state.themeMode, CoreThemeMode.dark);
      expect(c.state.themePresetName, 'light');
    });

    test('keeps high_contrast preset across mode changes', () {
      final c = makeController();
      c.setHighContrast(enabled: true);
      expect(c.state.themePresetName, 'high_contrast');

      c.setThemeMode(CoreThemeMode.dark);
      expect(c.state.themePresetName, 'high_contrast');

      c.setThemeMode(CoreThemeMode.light);
      expect(c.state.themePresetName, 'high_contrast');

      c.setThemeMode(CoreThemeMode.system);
      expect(c.state.themePresetName, 'high_contrast');
    });
  });

  group('setHighContrast', () {
    test('enable then disable returns preset to baseline (light)', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.light);
      c.setHighContrast(enabled: true);
      expect(c.state.themePresetName, 'high_contrast');

      c.setHighContrast(enabled: false);
      expect(c.state.themePresetName, 'light');
    });

    test('enable then disable returns preset to baseline (dark)', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.dark);
      c.setHighContrast(enabled: true);
      expect(c.state.themePresetName, 'high_contrast');

      c.setHighContrast(enabled: false);
      expect(c.state.themePresetName, 'dark');
    });

    test('disabling baseline (system mode) → light preset', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.system);
      c.setHighContrast(enabled: true);
      c.setHighContrast(enabled: false);
      expect(c.state.themePresetName, 'light');
    });

    test('idempotent when already in target state', () {
      final c = makeController();
      c.setHighContrast(enabled: false);
      expect(c.state.themePresetName, 'light');
    });

    test('updates background to belong to current preset palette', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.dark);
      c.setHighContrast(enabled: true);
      // After enabling HC, backgroundColor must be in HC palette.
      expect(
        BackgroundPalette.byPreset['high_contrast'],
        contains(c.state.backgroundColor),
      );
    });
  });

  group('background sync on theme switches', () {
    test('switching mode swaps to a color of the new palette', () {
      final c = makeController();
      // Start in dark mode (background defaults to dark[0]).
      c.setThemeMode(CoreThemeMode.dark);
      expect(
        BackgroundPalette.byPreset['dark'],
        contains(c.state.backgroundColor),
      );

      // Switch to light: backgroundColor must now be in the light palette.
      c.setThemeMode(CoreThemeMode.light);
      expect(
        BackgroundPalette.byPreset['light'],
        contains(c.state.backgroundColor),
      );
    });

    test('toggling HC moves backgroundColor into HC palette', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.dark);
      c.setHighContrast(enabled: true);
      expect(
        BackgroundPalette.byPreset['high_contrast'],
        contains(c.state.backgroundColor),
      );
    });
  });

  group('setCustomThemeColor', () {
    test('liga useCustomTheme automaticamente sem trocar themeMode', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.light);
      expect(c.state.themeMode, CoreThemeMode.light);
      expect(c.state.useCustomTheme, isFalse);

      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFF112233),
      );
      // O modo de tema declarado fica intacto. O toggle de custom liga.
      expect(c.state.themeMode, CoreThemeMode.light);
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme?.colors.primary, const Color(0xFF112233));
    });
  });

  group('setUseCustomTheme', () {
    test('toggle liga/desliga sem destruir customTheme', () {
      final c = makeController();
      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFF112233),
      );
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme, isNotNull);

      c.setUseCustomTheme(enabled: false);
      // customTheme fica preservado para reativação posterior.
      expect(c.state.useCustomTheme, isFalse);
      expect(c.state.customTheme, isNotNull);

      c.setUseCustomTheme(enabled: true);
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme, isNotNull);
    });
  });

  group('resetTheme', () {
    test('limpa customTheme e desliga useCustomTheme', () {
      final c = makeController();
      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFF112233),
      );
      expect(c.state.useCustomTheme, isTrue);
      expect(c.state.customTheme, isNotNull);

      c.resetTheme();
      expect(c.state.customTheme, isNull);
      expect(c.state.useCustomTheme, isFalse);
    });

    test('preserves themeMode when not in custom', () {
      final c = makeController();
      c.setThemeMode(CoreThemeMode.dark);
      c.resetTheme();
      expect(c.state.themeMode, CoreThemeMode.dark);
    });
  });
}
