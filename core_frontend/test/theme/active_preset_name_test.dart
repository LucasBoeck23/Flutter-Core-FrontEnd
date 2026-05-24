import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CoreConfiguratorState stateWith({
    required CoreThemeMode themeMode,
    String themePresetName = 'light',
    CoreDesignTokens? customTheme,
  }) {
    return CoreConfiguratorState.defaults.copyWith(
      themeMode: themeMode,
      themePresetName: themePresetName,
      customTheme: customTheme,
    );
  }

  group('resolveActivePresetName: palette-source resolution', () {
    test('mode=light → light', () {
      expect(
        resolveActivePresetName(
          stateWith(themeMode: CoreThemeMode.light),
          Brightness.dark,
        ),
        'light',
      );
    });

    test('mode=dark → dark (independent of platform)', () {
      expect(
        resolveActivePresetName(
          stateWith(themeMode: CoreThemeMode.dark),
          Brightness.light,
        ),
        'dark',
      );
    });

    test('mode=system + brightness=dark → dark', () {
      expect(
        resolveActivePresetName(
          stateWith(themeMode: CoreThemeMode.system),
          Brightness.dark,
        ),
        'dark',
      );
    });

    test('mode=system + brightness=light → light', () {
      expect(
        resolveActivePresetName(
          stateWith(themeMode: CoreThemeMode.system),
          Brightness.light,
        ),
        'light',
      );
    });

    test('high_contrast preset overrides any mode', () {
      for (final CoreThemeMode m in CoreThemeMode.values) {
        for (final Brightness b in Brightness.values) {
          expect(
            resolveActivePresetName(
              stateWith(themeMode: m, themePresetName: 'high_contrast'),
              b,
            ),
            'high_contrast',
            reason: 'mode=$m brightness=$b should resolve to high_contrast',
          );
        }
      }
    });

    test('mode=custom keeps stored themePresetName', () {
      expect(
        resolveActivePresetName(
          stateWith(themeMode: CoreThemeMode.custom, themePresetName: 'dark'),
          Brightness.light,
        ),
        'dark',
      );
    });
  });
}
