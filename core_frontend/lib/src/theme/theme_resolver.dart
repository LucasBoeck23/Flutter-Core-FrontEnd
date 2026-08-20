library;

import 'package:flutter/material.dart';

import '../configurator/core_configurator_state.dart';
import '../design_tokens/color_tokens.dart';
import '../design_tokens/core_design_tokens.dart';
import 'background_palette.dart';
import 'contrast.dart';
import 'core_theme_mode.dart';
import 'core_theme_preset.dart';

typedef ResolvedTheme = ({ThemeData themeData, CoreDesignTokens tokens});

ResolvedTheme resolveTheme(
  CoreConfiguratorState state,
  Brightness platformBrightness,
) {
  final String activePresetName =
      resolveActivePresetName(state, platformBrightness);
  final CoreDesignTokens baseTokens =
      _selectBaseTokens(state, activePresetName);

  final Color resolvedBackground;
  final Color resolvedSurface;
  if (state.useCustomTheme && state.customTheme != null) {
    resolvedBackground = baseTokens.colors.background;
    resolvedSurface = baseTokens.colors.surface;
  } else {
    final bool swatchValid = BackgroundPalette.isAllowed(
      activePresetName,
      state.backgroundColor,
    );
    resolvedBackground =
        swatchValid ? state.backgroundColor : baseTokens.colors.background;
    resolvedSurface = resolvedBackground;
  }

  final ColorTokens personalizedColors = baseTokens.colors.copyWith(
    background: resolvedBackground,
    surface: resolvedSurface,
    onBackground: _readableTextOn(resolvedBackground, baseTokens.colors),
    onSurface: _readableTextOn(resolvedSurface, baseTokens.colors),
  );
  final CoreDesignTokens resolvedTokens =
      baseTokens.copyWith(colors: personalizedColors);

  final Brightness brightness =
      relativeLuminance(resolvedTokens.colors.background) > 0.5
          ? Brightness.light
          : Brightness.dark;
  final ColorTokens c = resolvedTokens.colors;
  final ThemeData themeData = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      surface: c.surface,
      onSurface: c.onSurface,
      error: c.error,
      onError: c.onError,
      outline: c.outline,
    ),
    textTheme: resolvedTokens.typography.toTextTheme(),
    extensions: <ThemeExtension<dynamic>>[resolvedTokens],
  );

  return (themeData: themeData, tokens: resolvedTokens);
}

Color _readableTextOn(Color bg, ColorTokens base) {
  const double minRatio = 4.5;
  if (contrastRatio(bg, base.onBackground) >= minRatio) {
    return base.onBackground;
  }
  if (contrastRatio(bg, base.onSurface) >= minRatio) {
    return base.onSurface;
  }
  return readableTextOn(bg);
}

String resolveActivePresetName(
  CoreConfiguratorState state,
  Brightness platformBrightness,
) {
  if (state.themePresetName == 'high_contrast') {
    return 'high_contrast';
  }
  return switch (state.themeMode) {
    CoreThemeMode.light => 'light',
    CoreThemeMode.dark => 'dark',
    CoreThemeMode.system =>
      platformBrightness == Brightness.dark ? 'dark' : 'light',
    CoreThemeMode.custom => state.themePresetName,
  };
}

CoreConfiguratorState syncBackgroundWithActivePreset(
  CoreConfiguratorState state,
) {
  final String paletteName = resolveActivePresetName(state, Brightness.light);
  if (BackgroundPalette.isAllowed(paletteName, state.backgroundColor)) {
    return state;
  }
  return state.copyWith(
    backgroundColor: BackgroundPalette.defaultFor(paletteName),
  );
}

CoreDesignTokens _selectBaseTokens(
  CoreConfiguratorState state,
  String activePresetName,
) {
  if (state.useCustomTheme && state.customTheme != null) {
    return state.customTheme!;
  }
  return CoreThemePreset.byName(activePresetName).tokens;
}
