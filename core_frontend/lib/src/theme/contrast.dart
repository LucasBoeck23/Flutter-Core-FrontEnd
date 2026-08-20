library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

import '../design_tokens/color_tokens.dart';

enum CoreContrastPair {
  primary,
  surface,
  background,
  error,
}

@immutable
class CoreContrastWarning {
  const CoreContrastWarning({
    required this.pair,
    required this.ratio,
  });

  final CoreContrastPair pair;
  final double ratio;
}

const double coreContrastWarningThreshold = 4.5;

const double coreContrastBlockThreshold = 3.0;

double relativeLuminance(Color color) {
  final int argb = color.toARGB32();
  final int r8 = (argb >> 16) & 0xFF;
  final int g8 = (argb >> 8) & 0xFF;
  final int b8 = argb & 0xFF;

  final double r = _linearizeChannel(r8 / 255.0);
  final double g = _linearizeChannel(g8 / 255.0);
  final double b = _linearizeChannel(b8 / 255.0);

  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double contrastRatio(Color a, Color b) {
  final double la = relativeLuminance(a);
  final double lb = relativeLuminance(b);
  final double lighter = la >= lb ? la : lb;
  final double darker = la >= lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Color readableTextOn(Color background) {
  return relativeLuminance(background) > 0.5
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
}

List<CoreContrastWarning> computeContrastWarnings(ColorTokens colors) {
  final List<({CoreContrastPair pair, Color color, Color onColor})> pairs =
      <({CoreContrastPair pair, Color color, Color onColor})>[
    (
      pair: CoreContrastPair.primary,
      color: colors.primary,
      onColor: colors.onPrimary,
    ),
    (
      pair: CoreContrastPair.surface,
      color: colors.surface,
      onColor: colors.onSurface,
    ),
    (
      pair: CoreContrastPair.background,
      color: colors.background,
      onColor: colors.onBackground,
    ),
    (
      pair: CoreContrastPair.error,
      color: colors.error,
      onColor: colors.onError,
    ),
  ];
  final List<CoreContrastWarning> warnings = <CoreContrastWarning>[];
  for (final ({CoreContrastPair pair, Color color, Color onColor}) p
      in pairs) {
    final double ratio = contrastRatio(p.color, p.onColor);
    if (ratio < coreContrastWarningThreshold) {
      warnings.add(CoreContrastWarning(pair: p.pair, ratio: ratio));
    }
  }
  return warnings;
}

double _linearizeChannel(double srgb) {
  if (srgb <= 0.03928) {
    return srgb / 12.92;
  }
  return math.pow((srgb + 0.055) / 1.055, 2.4).toDouble();
}
