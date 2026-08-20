library;

import 'dart:ui' show lerpDouble;

import 'package:meta/meta.dart';

@immutable
class RadiusTokens {

  const RadiusTokens({
    this.radiusS = 4,
    this.radiusM = 8,
    this.radiusL = 16,
    this.radiusFull = defaultRadiusFull,
  });

  static const double defaultRadiusFull = 9999;

  final double radiusS;

  final double radiusM;

  final double radiusL;

  final double radiusFull;

  RadiusTokens copyWith({
    double? radiusS,
    double? radiusM,
    double? radiusL,
    double? radiusFull,
  }) {
    return RadiusTokens(
      radiusS: radiusS ?? this.radiusS,
      radiusM: radiusM ?? this.radiusM,
      radiusL: radiusL ?? this.radiusL,
      radiusFull: radiusFull ?? this.radiusFull,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is RadiusTokens &&
        other.radiusS == radiusS &&
        other.radiusM == radiusM &&
        other.radiusL == radiusL &&
        other.radiusFull == radiusFull;
  }

  @override
  int get hashCode => Object.hash(radiusS, radiusM, radiusL, radiusFull);

  RadiusTokens lerp(RadiusTokens other, double t) => RadiusTokens(
        radiusS: lerpDouble(radiusS, other.radiusS, t)!,
        radiusM: lerpDouble(radiusM, other.radiusM, t)!,
        radiusL: lerpDouble(radiusL, other.radiusL, t)!,
        radiusFull: lerpDouble(radiusFull, other.radiusFull, t)!,
      );
}
