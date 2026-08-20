library;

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
    if (other is! CoreDesignTokens) return this;
    return CoreDesignTokens(
      colors: colors.lerp(other.colors, t),
      typography: typography.lerp(other.typography, t),
      spacing: spacing.lerp(other.spacing, t),
      radius: radius.lerp(other.radius, t),
      elevation: elevation.lerp(other.elevation, t),
      border: border.lerp(other.border, t),
      motion: t < 0.5 ? motion : other.motion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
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
}
