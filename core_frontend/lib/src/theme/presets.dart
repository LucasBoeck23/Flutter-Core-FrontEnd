library;

import 'package:flutter/painting.dart';

import '../design_tokens/design_tokens.dart';
import '../util/app_colors.dart';

const TypographyTokens _material3TypographyScale = TypographyTokens(
  displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w400),
  displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
  headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w400),
  headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w400),
  titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w400),
  titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
  bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
  bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
  bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
  labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
  labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
);

CoreDesignTokens buildLightDesignTokens() {
  return const CoreDesignTokens(
    colors: ColorTokens(
      background: AppColors.white,
      onBackground: AppColors.black,
      surface: AppColors.white,
      onSurface: AppColors.grayDark,
      primary: AppColors.blueBrand,
      onPrimary: AppColors.white,
      secondary: AppColors.indigo,
      onSecondary: AppColors.white,
      error: AppColors.redError,
      onError: AppColors.white,
      success: AppColors.greenForest,
      onSuccess: AppColors.white,
      warning: AppColors.brownWarning,
      onWarning: AppColors.white,
      outline: AppColors.grayOutline,
      disabled: AppColors.grayDisabledLight,
    ),
    typography: _material3TypographyScale,
    spacing: SpacingTokens(),
    radius: RadiusTokens(),
    elevation: ElevationTokens(),
    border: BorderTokens(),
    motion: MotionTokens(),
  );
}

CoreDesignTokens buildDarkDesignTokens() {
  return const CoreDesignTokens(
    colors: ColorTokens(
      background: AppColors.grayDarkest,
      onBackground: AppColors.grayVeryLight,
      surface: AppColors.grayDark,
      onSurface: AppColors.grayLight,
      primary: AppColors.blueLight,
      onPrimary: AppColors.blueDeep,
      secondary: AppColors.indigoLight,
      onSecondary: AppColors.indigoDeep,
      error: AppColors.redCoral,
      onError: AppColors.redDeep,
      success: AppColors.greenLight,
      onSuccess: AppColors.greenDeep,
      warning: AppColors.orangeLight,
      onWarning: AppColors.orangeDeep,
      outline: AppColors.grayMid,
      disabled: AppColors.grayDarkDisabled,
    ),
    typography: _material3TypographyScale,
    spacing: SpacingTokens(),
    radius: RadiusTokens(),
    elevation: ElevationTokens(),
    border: BorderTokens(),
    motion: MotionTokens(),
  );
}

CoreDesignTokens buildHighContrastDesignTokens() {
  return const CoreDesignTokens(
    colors: ColorTokens(
      background: AppColors.black,
      onBackground: AppColors.white,
      surface: AppColors.black,
      onSurface: AppColors.white,
      primary: AppColors.yellowPure,
      onPrimary: AppColors.black,
      secondary: AppColors.cyanPure,
      onSecondary: AppColors.black,
      error: AppColors.redHighContrast,
      onError: AppColors.black,
      success: AppColors.greenHighContrast,
      onSuccess: AppColors.black,
      warning: AppColors.orangeHighContrast,
      onWarning: AppColors.black,
      outline: AppColors.white,
      disabled: AppColors.grayDisabled,
    ),
    typography: _material3TypographyScale,
    spacing: SpacingTokens(),
    radius: RadiusTokens(),
    elevation: ElevationTokens(),
    border: BorderTokens(),
    motion: MotionTokens(),
  );
}
