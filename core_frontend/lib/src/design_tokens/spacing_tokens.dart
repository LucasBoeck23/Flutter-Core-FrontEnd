library;

import 'dart:ui' show lerpDouble;

import 'package:meta/meta.dart';

@immutable
class SpacingTokens {

  const SpacingTokens({
    this.spacingXS = 4,
    this.spacingS = 8,
    this.spacingM = 16,
    this.spacingL = 24,
    this.spacingXL = 32,
    this.spacingXXL = 48,
  });

  final double spacingXS;

  final double spacingS;

  final double spacingM;

  final double spacingL;

  final double spacingXL;

  final double spacingXXL;

  SpacingTokens copyWith({
    double? spacingXS,
    double? spacingS,
    double? spacingM,
    double? spacingL,
    double? spacingXL,
    double? spacingXXL,
  }) {
    return SpacingTokens(
      spacingXS: spacingXS ?? this.spacingXS,
      spacingS: spacingS ?? this.spacingS,
      spacingM: spacingM ?? this.spacingM,
      spacingL: spacingL ?? this.spacingL,
      spacingXL: spacingXL ?? this.spacingXL,
      spacingXXL: spacingXXL ?? this.spacingXXL,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SpacingTokens &&
        other.spacingXS == spacingXS &&
        other.spacingS == spacingS &&
        other.spacingM == spacingM &&
        other.spacingL == spacingL &&
        other.spacingXL == spacingXL &&
        other.spacingXXL == spacingXXL;
  }

  @override
  int get hashCode => Object.hash(
        spacingXS,
        spacingS,
        spacingM,
        spacingL,
        spacingXL,
        spacingXXL,
      );

  SpacingTokens lerp(SpacingTokens other, double t) => SpacingTokens(
        spacingXS: lerpDouble(spacingXS, other.spacingXS, t)!,
        spacingS: lerpDouble(spacingS, other.spacingS, t)!,
        spacingM: lerpDouble(spacingM, other.spacingM, t)!,
        spacingL: lerpDouble(spacingL, other.spacingL, t)!,
        spacingXL: lerpDouble(spacingXL, other.spacingXL, t)!,
        spacingXXL: lerpDouble(spacingXXL, other.spacingXXL, t)!,
      );
}
