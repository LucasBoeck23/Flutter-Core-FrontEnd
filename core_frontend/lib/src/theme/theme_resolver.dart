library;

import 'package:flutter/material.dart';

import '../configurator/core_configurator_state.dart';
import '../design_tokens/color_tokens.dart';
import '../design_tokens/core_design_tokens.dart';
import '../design_tokens/typography_tokens.dart';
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
  final CoreDesignTokens baseTokens = _selectBaseTokens(
    state,
    activePresetName,
  );

  // Quando o usuário liga a paleta personalizada, o customTheme manda:
  // background e surface vêm dele, não do swatch. Caso contrário, o
  // swatch (state.backgroundColor) ganha — desde que a cor seja válida
  // pra alguma palette registrada.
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

  // Deriva cores de texto a partir da luminância do fundo escolhido.
  // Garante que `onBackground`/`onSurface` sempre tenham contraste >= 4.5
  // contra o fundo, independente do preset base ou de cores custom.
  final Color onResolvedBackground =
      _readableTextOn(resolvedBackground, baseTokens.colors);
  final Color onResolvedSurface =
      _readableTextOn(resolvedSurface, baseTokens.colors);

  final ColorTokens personalizedColors = baseTokens.colors.copyWith(
    background: resolvedBackground,
    surface: resolvedSurface,
    onBackground: onResolvedBackground,
    onSurface: onResolvedSurface,
  );
  final CoreDesignTokens resolvedTokens = baseTokens.copyWith(
    colors: personalizedColors,
  );

  final Brightness brightness =
      _brightnessForBackground(resolvedTokens.colors.background);
  final ThemeData themeData = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: _colorSchemeFromTokens(resolvedTokens.colors, brightness),
    textTheme: _textThemeFromTokens(resolvedTokens.typography),
    extensions: <ThemeExtension<dynamic>>[resolvedTokens],
  );

  return (themeData: themeData, tokens: resolvedTokens);
}

/// Escolhe a cor de texto que vai sobre [bg]: prefere o `onBackground` do
/// preset base se ele já tiver contraste suficiente; caso contrário, cai
/// para preto/branco puro conforme a luminância do fundo. Garante mínimo
/// 4.5 (WCAG AA texto normal) sempre que possível.
Color _readableTextOn(Color bg, ColorTokens base) {
  const double minRatio = 4.5;
  if (contrastRatio(bg, base.onBackground) >= minRatio) {
    return base.onBackground;
  }
  if (contrastRatio(bg, base.onSurface) >= minRatio) {
    return base.onSurface;
  }
  // Fallback final: preto se fundo claro, branco se fundo escuro.
  return relativeLuminance(bg) > 0.5
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
}

String resolveActivePresetName(
  CoreConfiguratorState state,
  Brightness platformBrightness,
) {
  if (state.themePresetName == 'high_contrast') {
    return 'high_contrast';
  }
  switch (state.themeMode) {
    case CoreThemeMode.light:
      return 'light';
    case CoreThemeMode.dark:
      return 'dark';
    case CoreThemeMode.system:
      return platformBrightness == Brightness.dark ? 'dark' : 'light';
    case CoreThemeMode.custom:
      return state.themePresetName;
  }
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
  // Custom theme só vale quando o end user explicitamente o ligou.
  // Permite mexer nas cores no picker e desligar a aplicação sem perder
  // os ajustes (eles ficam guardados em state.customTheme).
  if (state.useCustomTheme && state.customTheme != null) {
    return state.customTheme!;
  }
  return CoreThemePreset.byName(activePresetName).tokens;
}

Brightness _brightnessForBackground(Color background) {
  return relativeLuminance(background) > 0.5
      ? Brightness.light
      : Brightness.dark;
}

ColorScheme _colorSchemeFromTokens(ColorTokens colors, Brightness brightness) {
  return ColorScheme(
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    secondary: colors.secondary,
    onSecondary: colors.onSecondary,
    surface: colors.surface,
    onSurface: colors.onSurface,
    error: colors.error,
    onError: colors.onError,
    outline: colors.outline,
  );
}

TextTheme _textThemeFromTokens(TypographyTokens typography) {
  return TextTheme(
    displayLarge: typography.displayLarge,
    displayMedium: typography.displayMedium,
    headlineLarge: typography.headlineLarge,
    headlineMedium: typography.headlineMedium,
    titleLarge: typography.titleLarge,
    titleMedium: typography.titleMedium,
    bodyLarge: typography.bodyLarge,
    bodyMedium: typography.bodyMedium,
    bodySmall: typography.bodySmall,
    labelLarge: typography.labelLarge,
    labelSmall: typography.labelSmall,
  );
}
