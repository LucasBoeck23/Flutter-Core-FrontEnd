library;

import 'package:flutter/foundation.dart';

import '../design_tokens/border_tokens.dart';
import '../design_tokens/color_tokens.dart';
import '../design_tokens/core_design_tokens.dart';
import '../design_tokens/elevation_tokens.dart';
import '../design_tokens/motion_tokens.dart';
import '../design_tokens/radius_tokens.dart';
import '../design_tokens/spacing_tokens.dart';
import '../design_tokens/typography_tokens.dart';
import 'presets.dart';

@immutable
class CoreThemePreset {

  const CoreThemePreset({required this.name, required this.tokens});

  final String name;

  final CoreDesignTokens tokens;

  static final Map<String, CoreThemePreset> _registered =
      <String, CoreThemePreset>{
    'light': CoreThemePreset(
      name: 'light',
      tokens: buildLightDesignTokens(),
    ),
    'dark': CoreThemePreset(
      name: 'dark',
      tokens: buildDarkDesignTokens(),
    ),
    'high_contrast': CoreThemePreset(
      name: 'high_contrast',
      tokens: buildHighContrastDesignTokens(),
    ),
  };

  static CoreThemePreset byName(String name) {
    final CoreThemePreset? preset = _registered[name];
    if (preset == null) {
      throw ArgumentError.value(
        name,
        'name',
        'Unknown CoreThemePreset. Registered presets: '
            '${_registered.keys.toList()}.',
      );
    }
    return preset;
  }

  static List<String> list() => _registered.keys.toList();

  static void register(CoreThemePreset preset) {
    _registered[preset.name] = preset;
  }

  CoreDesignTokens copyWith({
    ColorTokens? colors,
    TypographyTokens? typography,
    SpacingTokens? spacing,
    RadiusTokens? radius,
    ElevationTokens? elevation,
    BorderTokens? border,
    MotionTokens? motion,
  }) {
    return tokens.copyWith(
      colors: colors,
      typography: typography,
      spacing: spacing,
      radius: radius,
      elevation: elevation,
      border: border,
      motion: motion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CoreThemePreset &&
        other.name == name &&
        other.tokens == tokens;
  }

  @override
  int get hashCode => Object.hash(name, tokens);

  @override
  String toString() => 'CoreThemePreset(name: $name, tokens: $tokens)';
}
