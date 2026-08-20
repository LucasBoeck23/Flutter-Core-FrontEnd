library;

import 'dart:ui' show lerpDouble;

import 'package:meta/meta.dart';

@immutable
class BorderTokens {

  const BorderTokens({
    this.borderWidthThin = 1,
    this.borderWidthMedium = 2,
    this.borderWidthThick = 4,
  });

  final double borderWidthThin;

  final double borderWidthMedium;

  final double borderWidthThick;

  BorderTokens copyWith({
    double? borderWidthThin,
    double? borderWidthMedium,
    double? borderWidthThick,
  }) {
    return BorderTokens(
      borderWidthThin: borderWidthThin ?? this.borderWidthThin,
      borderWidthMedium: borderWidthMedium ?? this.borderWidthMedium,
      borderWidthThick: borderWidthThick ?? this.borderWidthThick,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is BorderTokens &&
        other.borderWidthThin == borderWidthThin &&
        other.borderWidthMedium == borderWidthMedium &&
        other.borderWidthThick == borderWidthThick;
  }

  @override
  int get hashCode =>
      Object.hash(borderWidthThin, borderWidthMedium, borderWidthThick);

  BorderTokens lerp(BorderTokens other, double t) => BorderTokens(
        borderWidthThin:
            lerpDouble(borderWidthThin, other.borderWidthThin, t)!,
        borderWidthMedium:
            lerpDouble(borderWidthMedium, other.borderWidthMedium, t)!,
        borderWidthThick:
            lerpDouble(borderWidthThick, other.borderWidthThick, t)!,
      );
}
