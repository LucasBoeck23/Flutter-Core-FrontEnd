import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CoreConfiguratorState stateWith({
    required CoreThemeMode themeMode,
    String themePresetName = 'light',
    CoreDesignTokens? customTheme,
    bool useCustomTheme = false,
  }) {
    return CoreConfiguratorState.defaults.copyWith(
      themeMode: themeMode,
      themePresetName: themePresetName,
      customTheme: customTheme,
      useCustomTheme: useCustomTheme,
      backgroundColor: customTheme?.colors.background ??
          CoreThemePreset.byName(themePresetName).tokens.colors.background,
    );
  }

  CoreDesignTokens resolveTokens({
    required CoreThemeMode themeMode,
    required Brightness platform,
    String themePresetName = 'light',
    CoreDesignTokens? customTheme,
    bool useCustomTheme = false,
  }) {
    return resolveTheme(
      stateWith(
        themeMode: themeMode,
        themePresetName: themePresetName,
        customTheme: customTheme,
        useCustomTheme: useCustomTheme,
      ),
      platform,
    ).tokens;
  }

  group('preset selection', () {
    test('mode=system + brightness=light → light preset', () {
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.system,
        platform: Brightness.light,
      );
      expect(
        t.colors.onBackground,
        CoreThemePreset.byName('light').tokens.colors.onBackground,
      );
    });

    test('mode=system + brightness=dark → dark preset', () {
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.system,
        platform: Brightness.dark,
      );
      expect(
        t.colors.onBackground,
        CoreThemePreset.byName('dark').tokens.colors.onBackground,
      );
    });

    test(
      'mode=system + preset=high_contrast → high_contrast overrides system',
      () {
        for (final Brightness b in <Brightness>[
          Brightness.light,
          Brightness.dark,
        ]) {
          final CoreDesignTokens t = resolveTokens(
            themeMode: CoreThemeMode.system,
            platform: b,
            themePresetName: 'high_contrast',
          );
          expect(
            t.colors.onBackground,
            CoreThemePreset.byName('high_contrast').tokens.colors.onBackground,
            reason: 'platform=$b should still resolve to high_contrast',
          );
        }
      },
    );

    test('mode=light + preset=light → light preset', () {
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.light,
        platform: Brightness.dark,
      );
      expect(
        t.colors.onBackground,
        CoreThemePreset.byName('light').tokens.colors.onBackground,
      );
    });

    test(
      'mode=light + preset=high_contrast → high_contrast overrides',
      () {
        final CoreDesignTokens t = resolveTokens(
          themeMode: CoreThemeMode.light,
          platform: Brightness.light,
          themePresetName: 'high_contrast',
        );
        expect(
          t.colors.onBackground,
          CoreThemePreset.byName('high_contrast').tokens.colors.onBackground,
        );
      },
    );

    test('mode=dark + preset=dark → dark preset', () {
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.dark,
        platform: Brightness.light,
      );
      expect(
        t.colors.onBackground,
        CoreThemePreset.byName('dark').tokens.colors.onBackground,
      );
    });

    test(
      'mode=dark + preset=high_contrast → high_contrast overrides',
      () {
        final CoreDesignTokens t = resolveTokens(
          themeMode: CoreThemeMode.dark,
          platform: Brightness.dark,
          themePresetName: 'high_contrast',
        );
        expect(
          t.colors.onBackground,
          CoreThemePreset.byName('high_contrast').tokens.colors.onBackground,
        );
      },
    );

    test('mode=custom + customTheme + useCustomTheme=true → uses customTheme',
        () {
      final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
      final CoreDesignTokens customized = base.copyWith(
        colors: base.colors.copyWith(primary: const Color(0xFF112233)),
      );
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.custom,
        platform: Brightness.light,
        themePresetName: 'light',
        customTheme: customized,
        useCustomTheme: true,
      );
      expect(t.colors.primary, const Color(0xFF112233));
    });

    test(
      'customTheme presente mas useCustomTheme=false → usa preset declarado',
      () {
        final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
        final CoreDesignTokens customized = base.copyWith(
          colors: base.colors.copyWith(primary: const Color(0xFF112233)),
        );
        final CoreDesignTokens t = resolveTokens(
          themeMode: CoreThemeMode.light,
          platform: Brightness.light,
          themePresetName: 'light',
          customTheme: customized,
          useCustomTheme: false,
        );
        // O custom fica guardado mas não é aplicado.
        expect(t.colors.primary, base.colors.primary);
        expect(t.colors.primary, isNot(const Color(0xFF112233)));
      },
    );
  });

  group('contrast guarantees on every resolved theme', () {
    final List<({CoreThemeMode mode, String preset, Brightness platform})>
        cases =
        <({CoreThemeMode mode, String preset, Brightness platform})>[
      (mode: CoreThemeMode.system, preset: 'light', platform: Brightness.light),
      (mode: CoreThemeMode.system, preset: 'light', platform: Brightness.dark),
      (
        mode: CoreThemeMode.system,
        preset: 'high_contrast',
        platform: Brightness.light,
      ),
      (
        mode: CoreThemeMode.system,
        preset: 'high_contrast',
        platform: Brightness.dark,
      ),
      (mode: CoreThemeMode.light, preset: 'light', platform: Brightness.light),
      (
        mode: CoreThemeMode.light,
        preset: 'high_contrast',
        platform: Brightness.light,
      ),
      (mode: CoreThemeMode.dark, preset: 'dark', platform: Brightness.dark),
      (
        mode: CoreThemeMode.dark,
        preset: 'high_contrast',
        platform: Brightness.dark,
      ),
    ];

    for (final ({CoreThemeMode mode, String preset, Brightness platform}) c
        in cases) {
      test(
        'mode=${c.mode.name} preset=${c.preset} brightness=${c.platform} '
        '→ surface/onSurface ≥ 4.5',
        () {
          final CoreDesignTokens t = resolveTokens(
            themeMode: c.mode,
            platform: c.platform,
            themePresetName: c.preset,
          );
          final double r = contrastRatio(
            t.colors.surface,
            t.colors.onSurface,
          );
          expect(
            r,
            greaterThanOrEqualTo(4.5),
            reason:
                'surface=${t.colors.surface} onSurface=${t.colors.onSurface} '
                'ratio=$r',
          );
        },
      );

      test(
        'mode=${c.mode.name} preset=${c.preset} brightness=${c.platform} '
        '→ background/onBackground ≥ 4.5',
        () {
          final CoreDesignTokens t = resolveTokens(
            themeMode: c.mode,
            platform: c.platform,
            themePresetName: c.preset,
          );
          final double r = contrastRatio(
            t.colors.background,
            t.colors.onBackground,
          );
          expect(
            r,
            greaterThanOrEqualTo(4.5),
            reason: 'background=${t.colors.background} '
                'onBackground=${t.colors.onBackground} ratio=$r',
          );
        },
      );

      test(
        'mode=${c.mode.name} preset=${c.preset} brightness=${c.platform} '
        '→ primary/onPrimary ≥ 4.5',
        () {
          final CoreDesignTokens t = resolveTokens(
            themeMode: c.mode,
            platform: c.platform,
            themePresetName: c.preset,
          );
          final double r = contrastRatio(
            t.colors.primary,
            t.colors.onPrimary,
          );
          expect(r, greaterThanOrEqualTo(4.5));
        },
      );
    }

    test('high_contrast resolved theme has surface/onSurface ≥ 7.0', () {
      final CoreDesignTokens t = resolveTokens(
        themeMode: CoreThemeMode.dark,
        platform: Brightness.dark,
        themePresetName: 'high_contrast',
      );
      final double r = contrastRatio(t.colors.surface, t.colors.onSurface);
      expect(r, greaterThanOrEqualTo(7.0));
    });
  });
}
