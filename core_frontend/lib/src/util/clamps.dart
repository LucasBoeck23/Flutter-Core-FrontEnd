library;

import 'package:flutter/painting.dart' show Color;

import '../configurator/core_configurator_state.dart';
import '../layout/core_layout_preset.dart';
import '../theme/background_palette.dart';
import '../theme/core_theme_preset.dart';

const double fontScaleMin = 0.85;
const double fontScaleMax = 1.50;
const double fontScaleDefault = 1.00;

double clampFontScale(double x) {
  if (x.isNaN) return fontScaleDefault;
  return x.clamp(fontScaleMin, fontScaleMax).toDouble();
}

Color clampBackgroundColor(CoreConfiguratorState state, Color color) {
  final bool isAllowed = BackgroundPalette.byPreset.values
      .any((List<Color> palette) => palette.contains(color));
  return isAllowed
      ? color
      : BackgroundPalette.defaultFor(state.themePresetName);
}

String clampThemePreset(String name) =>
    CoreThemePreset.list().contains(name) ? name : 'light';

String clampLayoutPreset(String name) =>
    CoreLayoutPreset.list().contains(name) ? name : 'classic_feed';
