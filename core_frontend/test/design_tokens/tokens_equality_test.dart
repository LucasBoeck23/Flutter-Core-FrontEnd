import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BorderTokens', () {
    test('default constructor', () {
      const BorderTokens b = BorderTokens();
      expect(b.borderWidthThin, 1);
      expect(b.borderWidthMedium, 2);
      expect(b.borderWidthThick, 4);
    });

    test('== e hashCode coerentes', () {
      const BorderTokens a = BorderTokens();
      const BorderTokens b = BorderTokens();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('copyWith altera só o campo passado', () {
      const BorderTokens a = BorderTokens();
      final BorderTokens b = a.copyWith(borderWidthThin: 10);
      expect(b.borderWidthThin, 10);
      expect(b.borderWidthMedium, a.borderWidthMedium);
      expect(b.borderWidthThick, a.borderWidthThick);
      expect(b == a, false);
    });
  });

  group('SpacingTokens', () {
    test('default constructor', () {
      const SpacingTokens s = SpacingTokens();
      expect(s.spacingXS, 4);
      expect(s.spacingS, 8);
      expect(s.spacingM, 16);
      expect(s.spacingL, 24);
      expect(s.spacingXL, 32);
      expect(s.spacingXXL, 48);
    });

    test('== e hashCode', () {
      const SpacingTokens a = SpacingTokens();
      const SpacingTokens b = SpacingTokens();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('copyWith independente por campo', () {
      const SpacingTokens a = SpacingTokens();
      expect(a.copyWith(spacingXS: 1).spacingXS, 1);
      expect(a.copyWith(spacingS: 2).spacingS, 2);
      expect(a.copyWith(spacingM: 3).spacingM, 3);
      expect(a.copyWith(spacingL: 4).spacingL, 4);
      expect(a.copyWith(spacingXL: 5).spacingXL, 5);
      expect(a.copyWith(spacingXXL: 6).spacingXXL, 6);
    });
  });

  group('RadiusTokens', () {
    test('default constructor', () {
      const RadiusTokens r = RadiusTokens();
      expect(r.radiusS, 4);
      expect(r.radiusM, 8);
      expect(r.radiusL, 16);
      expect(r.radiusFull, RadiusTokens.defaultRadiusFull);
    });

    test('copyWith e ==', () {
      const RadiusTokens a = RadiusTokens();
      final RadiusTokens b = a.copyWith(radiusS: 99);
      expect(b.radiusS, 99);
      expect(b == a, false);
      expect(a, const RadiusTokens());
      expect(a.hashCode, const RadiusTokens().hashCode);
    });
  });

  group('ElevationTokens', () {
    test('default constructor', () {
      const ElevationTokens e = ElevationTokens();
      expect(e.elevationNone, 0);
      expect(e.elevationLow, 1);
      expect(e.elevationMedium, 3);
      expect(e.elevationHigh, 6);
      expect(e.elevationOverlay, 12);
    });

    test('copyWith e ==', () {
      const ElevationTokens a = ElevationTokens();
      expect(a.copyWith(elevationNone: 1).elevationNone, 1);
      expect(a.copyWith(elevationLow: 2).elevationLow, 2);
      expect(a.copyWith(elevationMedium: 4).elevationMedium, 4);
      expect(a.copyWith(elevationHigh: 9).elevationHigh, 9);
      expect(a.copyWith(elevationOverlay: 24).elevationOverlay, 24);
      expect(a, const ElevationTokens());
    });
  });

  group('MotionTokens', () {
    test('default constructor', () {
      const MotionTokens m = MotionTokens();
      expect(m.durationFast, const Duration(milliseconds: 150));
      expect(m.durationMedium, const Duration(milliseconds: 250));
      expect(m.durationSlow, const Duration(milliseconds: 400));
      expect(m.curveStandard, Curves.easeInOut);
    });

    test('copyWith e ==', () {
      const MotionTokens a = MotionTokens();
      final MotionTokens b = a.copyWith(curveStandard: Curves.linear);
      expect(b.curveStandard, Curves.linear);
      expect(b == a, false);
      expect(a, const MotionTokens());
      expect(a.hashCode, const MotionTokens().hashCode);
    });
  });

  group('TypographyTokens', () {
    const TypographyTokens base = TypographyTokens(
      displayLarge: TextStyle(fontSize: 1),
      displayMedium: TextStyle(fontSize: 2),
      headlineLarge: TextStyle(fontSize: 3),
      headlineMedium: TextStyle(fontSize: 4),
      titleLarge: TextStyle(fontSize: 5),
      titleMedium: TextStyle(fontSize: 6),
      bodyLarge: TextStyle(fontSize: 7),
      bodyMedium: TextStyle(fontSize: 8),
      bodySmall: TextStyle(fontSize: 9),
      labelLarge: TextStyle(fontSize: 10),
      labelSmall: TextStyle(fontSize: 11),
    );

    test('copyWith preserva campos não-passados', () {
      final TypographyTokens b = base.copyWith(
        displayLarge: const TextStyle(fontSize: 99),
      );
      expect(b.displayLarge.fontSize, 99);
      expect(b.displayMedium, base.displayMedium);
    });

    test('==/hashCode', () {
      const TypographyTokens copy = TypographyTokens(
        displayLarge: TextStyle(fontSize: 1),
        displayMedium: TextStyle(fontSize: 2),
        headlineLarge: TextStyle(fontSize: 3),
        headlineMedium: TextStyle(fontSize: 4),
        titleLarge: TextStyle(fontSize: 5),
        titleMedium: TextStyle(fontSize: 6),
        bodyLarge: TextStyle(fontSize: 7),
        bodyMedium: TextStyle(fontSize: 8),
        bodySmall: TextStyle(fontSize: 9),
        labelLarge: TextStyle(fontSize: 10),
        labelSmall: TextStyle(fontSize: 11),
      );
      expect(base, copy);
      expect(base.hashCode, copy.hashCode);
    });
  });

  group('ColorTokens', () {
    final ColorTokens base = CoreThemePreset.byName('light').tokens.colors;

    test('copyWith preserva campos não-passados', () {
      final ColorTokens b = base.copyWith(primary: const Color(0xFF000001));
      expect(b.primary, const Color(0xFF000001));
      expect(b.secondary, base.secondary);
      expect(b.background, base.background);
    });

    test('todos os campos cobertos por copyWith independente', () {
      final ColorTokens b = base.copyWith(
        primary: const Color(0xFF000001),
        onPrimary: const Color(0xFF000002),
        secondary: const Color(0xFF000003),
        onSecondary: const Color(0xFF000004),
        surface: const Color(0xFF000005),
        onSurface: const Color(0xFF000006),
        background: const Color(0xFF000007),
        onBackground: const Color(0xFF000008),
        error: const Color(0xFF000009),
        onError: const Color(0xFF00000A),
        success: const Color(0xFF00000B),
        onSuccess: const Color(0xFF00000C),
        warning: const Color(0xFF00000D),
        onWarning: const Color(0xFF00000E),
        outline: const Color(0xFF00000F),
        disabled: const Color(0xFF000010),
      );
      expect(b == base, false);
    });

    test('==/hashCode coerentes para mesma instância', () {
      expect(base, base);
      expect(base.hashCode, base.hashCode);
    });
  });

  group('CoreDesignTokens', () {
    final CoreDesignTokens light = CoreThemePreset.byName('light').tokens;

    test('copyWith preserva campos', () {
      final CoreDesignTokens b = light.copyWith(
        spacing: const SpacingTokens(spacingXS: 99),
      );
      expect(b.spacing.spacingXS, 99);
      expect(b.colors, light.colors);
    });

    test('==/hashCode', () {
      final CoreDesignTokens copy = light.copyWith();
      expect(light, copy);
      expect(light.hashCode, copy.hashCode);
    });

    test('lerp entre tokens iguais retorna instância equivalente', () {
      final CoreDesignTokens result = light.lerp(light, 0.5);
      expect(result, light);
    });

    test('lerp entre tokens diferentes interpola colors', () {
      final CoreDesignTokens dark = CoreThemePreset.byName('dark').tokens;
      final CoreDesignTokens mid = light.lerp(dark, 0.5);
      expect(mid.colors.primary, isNot(light.colors.primary));
      expect(mid.colors.primary, isNot(dark.colors.primary));
    });

    test('lerp com other inválido retorna this', () {
      final CoreDesignTokens result = light.lerp(null, 0.5);
      expect(result, light);
    });
  });
}
