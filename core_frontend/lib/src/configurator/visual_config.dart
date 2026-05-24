library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

@immutable
class ScaleRange {
  const ScaleRange({
    required this.min,
    required this.max,
    this.step = 0.05,
  })  : assert(min > 0, 'ScaleRange.min must be > 0'),
        assert(max >= min, 'ScaleRange.max must be >= min'),
        assert(step > 0, 'ScaleRange.step must be > 0');

  final double min;
  final double max;
  final double step;
}

@immutable
class VisualConfig {
  const VisualConfig({
    this.themePresets,
    this.colorPaletteByPreset,
    this.fontScaleRange,
    this.layoutPresets,
  });

  static const VisualConfig open = VisualConfig();

  final List<String>? themePresets;
  final Map<String, List<Color>>? colorPaletteByPreset;
  final ScaleRange? fontScaleRange;
  final List<String>? layoutPresets;
}
