library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart' show Theme, ThemeExtension;
import 'package:flutter/widgets.dart';

import 'border_tokens.dart';
import 'color_tokens.dart';
import 'elevation_tokens.dart';
import 'motion_tokens.dart';
import 'radius_tokens.dart';
import 'spacing_tokens.dart';
import 'typography_tokens.dart';

@immutable
class CoreDesignTokens extends ThemeExtension<CoreDesignTokens> {

  const CoreDesignTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radius,
    required this.elevation,
    required this.border,
    required this.motion,
  });

  final ColorTokens colors;

  final TypographyTokens typography;

  final SpacingTokens spacing;

  final RadiusTokens radius;

  final ElevationTokens elevation;

  final BorderTokens border;

  final MotionTokens motion;

  static CoreDesignTokens of(BuildContext context) {
    final CoreDesignTokens? tokens =
        Theme.of(context).extension<CoreDesignTokens>();
    if (tokens == null) {
      throw FlutterError(
        'CoreDesignTokens.of() was called from a context that does not '
        'contain a CoreApp ancestor.\n'
        'CoreDesignTokens is registered in ThemeData.extensions by CoreApp. '
        'Wrap your application root with CoreApp so that descendants can '
        'resolve design tokens via CoreDesignTokens.of(context).',
      );
    }
    return tokens;
  }

  @override
  CoreDesignTokens copyWith({
    ColorTokens? colors,
    TypographyTokens? typography,
    SpacingTokens? spacing,
    RadiusTokens? radius,
    ElevationTokens? elevation,
    BorderTokens? border,
    MotionTokens? motion,
  }) {
    return CoreDesignTokens(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      radius: radius ?? this.radius,
      elevation: elevation ?? this.elevation,
      border: border ?? this.border,
      motion: motion ?? this.motion,
    );
  }

  @override
  CoreDesignTokens lerp(ThemeExtension<CoreDesignTokens>? other, double t) {
    if (other is! CoreDesignTokens) {
      return this;
    }
    return CoreDesignTokens(
      colors: _lerpColorTokens(colors, other.colors, t),
      typography: _lerpTypographyTokens(typography, other.typography, t),
      spacing: _lerpSpacingTokens(spacing, other.spacing, t),
      radius: _lerpRadiusTokens(radius, other.radius, t),
      elevation: _lerpElevationTokens(elevation, other.elevation, t),
      border: _lerpBorderTokens(border, other.border, t),
      motion: t < 0.5 ? motion : other.motion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CoreDesignTokens &&
        other.colors == colors &&
        other.typography == typography &&
        other.spacing == spacing &&
        other.radius == radius &&
        other.elevation == elevation &&
        other.border == border &&
        other.motion == motion;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        colors,
        typography,
        spacing,
        radius,
        elevation,
        border,
        motion,
      ]);

  @override
  String toString() {
    return 'CoreDesignTokens('
        'colors: $colors, '
        'typography: $typography, '
        'spacing: $spacing, '
        'radius: $radius, '
        'elevation: $elevation, '
        'border: $border, '
        'motion: $motion)';
  }
}

ColorTokens _lerpColorTokens(ColorTokens a, ColorTokens b, double t) {
  return ColorTokens(
    primary: Color.lerp(a.primary, b.primary, t)!,
    onPrimary: Color.lerp(a.onPrimary, b.onPrimary, t)!,
    secondary: Color.lerp(a.secondary, b.secondary, t)!,
    onSecondary: Color.lerp(a.onSecondary, b.onSecondary, t)!,
    surface: Color.lerp(a.surface, b.surface, t)!,
    onSurface: Color.lerp(a.onSurface, b.onSurface, t)!,
    background: Color.lerp(a.background, b.background, t)!,
    onBackground: Color.lerp(a.onBackground, b.onBackground, t)!,
    error: Color.lerp(a.error, b.error, t)!,
    onError: Color.lerp(a.onError, b.onError, t)!,
    success: Color.lerp(a.success, b.success, t)!,
    onSuccess: Color.lerp(a.onSuccess, b.onSuccess, t)!,
    warning: Color.lerp(a.warning, b.warning, t)!,
    onWarning: Color.lerp(a.onWarning, b.onWarning, t)!,
    outline: Color.lerp(a.outline, b.outline, t)!,
    disabled: Color.lerp(a.disabled, b.disabled, t)!,
  );
}

TypographyTokens _lerpTypographyTokens(
  TypographyTokens a,
  TypographyTokens b,
  double t,
) {
  return TypographyTokens(
    displayLarge: TextStyle.lerp(a.displayLarge, b.displayLarge, t)!,
    displayMedium: TextStyle.lerp(a.displayMedium, b.displayMedium, t)!,
    headlineLarge: TextStyle.lerp(a.headlineLarge, b.headlineLarge, t)!,
    headlineMedium: TextStyle.lerp(a.headlineMedium, b.headlineMedium, t)!,
    titleLarge: TextStyle.lerp(a.titleLarge, b.titleLarge, t)!,
    titleMedium: TextStyle.lerp(a.titleMedium, b.titleMedium, t)!,
    bodyLarge: TextStyle.lerp(a.bodyLarge, b.bodyLarge, t)!,
    bodyMedium: TextStyle.lerp(a.bodyMedium, b.bodyMedium, t)!,
    bodySmall: TextStyle.lerp(a.bodySmall, b.bodySmall, t)!,
    labelLarge: TextStyle.lerp(a.labelLarge, b.labelLarge, t)!,
    labelSmall: TextStyle.lerp(a.labelSmall, b.labelSmall, t)!,
  );
}

SpacingTokens _lerpSpacingTokens(SpacingTokens a, SpacingTokens b, double t) {
  return SpacingTokens(
    spacingXS: lerpDouble(a.spacingXS, b.spacingXS, t)!,
    spacingS: lerpDouble(a.spacingS, b.spacingS, t)!,
    spacingM: lerpDouble(a.spacingM, b.spacingM, t)!,
    spacingL: lerpDouble(a.spacingL, b.spacingL, t)!,
    spacingXL: lerpDouble(a.spacingXL, b.spacingXL, t)!,
    spacingXXL: lerpDouble(a.spacingXXL, b.spacingXXL, t)!,
  );
}

RadiusTokens _lerpRadiusTokens(RadiusTokens a, RadiusTokens b, double t) {
  return RadiusTokens(
    radiusS: lerpDouble(a.radiusS, b.radiusS, t)!,
    radiusM: lerpDouble(a.radiusM, b.radiusM, t)!,
    radiusL: lerpDouble(a.radiusL, b.radiusL, t)!,
    radiusFull: lerpDouble(a.radiusFull, b.radiusFull, t)!,
  );
}

ElevationTokens _lerpElevationTokens(
  ElevationTokens a,
  ElevationTokens b,
  double t,
) {
  return ElevationTokens(
    elevationNone: lerpDouble(a.elevationNone, b.elevationNone, t)!,
    elevationLow: lerpDouble(a.elevationLow, b.elevationLow, t)!,
    elevationMedium: lerpDouble(a.elevationMedium, b.elevationMedium, t)!,
    elevationHigh: lerpDouble(a.elevationHigh, b.elevationHigh, t)!,
    elevationOverlay: lerpDouble(a.elevationOverlay, b.elevationOverlay, t)!,
  );
}

BorderTokens _lerpBorderTokens(BorderTokens a, BorderTokens b, double t) {
  return BorderTokens(
    borderWidthThin: lerpDouble(a.borderWidthThin, b.borderWidthThin, t)!,
    borderWidthMedium:
        lerpDouble(a.borderWidthMedium, b.borderWidthMedium, t)!,
    borderWidthThick: lerpDouble(a.borderWidthThick, b.borderWidthThick, t)!,
  );
}
