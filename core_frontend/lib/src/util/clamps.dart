library;

import 'package:flutter/painting.dart' show Color;

import '../configurator/core_configurator_state.dart';
import '../layout/core_layout_preset.dart';
import '../theme/background_palette.dart';
import '../theme/core_theme_preset.dart';

// ---------------------------------------------------------------------
// Font scale
// ---------------------------------------------------------------------

const double fontScaleMin = 0.85;
const double fontScaleMax = 1.50;
const double fontScaleDefault = 1.00;

/// Clamps an arbitrary [x] into the allowed font scale range. Handles
/// NaN, +∞, -∞ as edge cases. Pure function.
double clampFontScale(double x) {
  if (x.isNaN) return fontScaleDefault;
  if (x == double.infinity) return fontScaleMax;
  if (x == double.negativeInfinity) return fontScaleMin;
  if (x < fontScaleMin) return fontScaleMin;
  if (x > fontScaleMax) return fontScaleMax;
  return x;
}

/// Mantido por compat com a API anterior. Agora é apenas um alias para
/// [clampFontScale]: substituições silenciosas, sem reportar via
/// `FlutterError.reportError`. A correção do valor é decisão da lib;
/// o desenvolvedor consumer não precisa de log a cada arrasto de slider.
double clampFontScaleReporting(double x) => clampFontScale(x);

// ---------------------------------------------------------------------
// Background, theme preset, layout preset
// ---------------------------------------------------------------------

Color clampBackgroundColor(CoreConfiguratorState state, Color color) {
  // Aceita a cor se ela estiver em qualquer paleta registrada. Caso
  // contrário, devolve o padrão do preset declarado. `resolveTheme` é
  // quem decide se a cor salva é coerente no momento de pintar.
  for (final List<Color> palette in BackgroundPalette.byPreset.values) {
    if (palette.contains(color)) {
      return color;
    }
  }
  return BackgroundPalette.defaultFor(state.themePresetName);
}

String clampThemePreset(String name) {
  if (CoreThemePreset.list().contains(name)) {
    return name;
  }
  return 'light';
}

String clampLayoutPreset(String name) {
  if (CoreLayoutPreset.list().contains(name)) {
    return name;
  }
  return 'classic_feed';
}
