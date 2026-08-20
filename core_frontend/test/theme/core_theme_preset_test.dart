import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreThemePreset', () {
    test('list contém os 3 presets canônicos', () {
      final List<String> presets = CoreThemePreset.list();
      expect(presets, containsAll(<String>['light', 'dark', 'high_contrast']));
    });

    test('byName lookup válido retorna preset', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      expect(light.name, 'light');
      expect(light.tokens, isA<CoreDesignTokens>());
    });

    test('byName com nome inválido lança ArgumentError', () {
      expect(
        () => CoreThemePreset.byName('inexistente'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('==/hashCode coerentes para mesma entrada', () {
      final CoreThemePreset a = CoreThemePreset.byName('light');
      final CoreThemePreset b = CoreThemePreset.byName('light');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('!= entre presets diferentes', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      final CoreThemePreset dark = CoreThemePreset.byName('dark');
      expect(light == dark, false);
    });

    test('copyWith aplica overrides nos tokens', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      final CoreDesignTokens overridden = light.copyWith(
        spacing: const SpacingTokens(spacingXS: 99),
      );
      expect(overridden.spacing.spacingXS, 99);
    });

    test('copyWith aceita todos os tipos de tokens', () {
      final CoreThemePreset light = CoreThemePreset.byName('light');
      final CoreDesignTokens result = light.copyWith(
        colors: light.tokens.colors.copyWith(primary: const Color(0xFF000001)),
        typography: light.tokens.typography,
        radius: const RadiusTokens(),
        elevation: const ElevationTokens(),
        border: const BorderTokens(),
        motion: const MotionTokens(),
      );
      expect(result.colors.primary, const Color(0xFF000001));
    });
  });
}
