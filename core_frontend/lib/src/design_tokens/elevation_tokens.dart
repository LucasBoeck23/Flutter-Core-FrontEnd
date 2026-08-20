library;

import 'dart:ui' show lerpDouble;

import 'package:meta/meta.dart';

@immutable
class ElevationTokens {

  const ElevationTokens({
    this.elevationNone = 0,
    this.elevationLow = 1,
    this.elevationMedium = 3,
    this.elevationHigh = 6,
    this.elevationOverlay = 12,
  });

  final double elevationNone;

  final double elevationLow;

  final double elevationMedium;

  final double elevationHigh;

  final double elevationOverlay;

  ElevationTokens copyWith({
    double? elevationNone,
    double? elevationLow,
    double? elevationMedium,
    double? elevationHigh,
    double? elevationOverlay,
  }) {
    return ElevationTokens(
      elevationNone: elevationNone ?? this.elevationNone,
      elevationLow: elevationLow ?? this.elevationLow,
      elevationMedium: elevationMedium ?? this.elevationMedium,
      elevationHigh: elevationHigh ?? this.elevationHigh,
      elevationOverlay: elevationOverlay ?? this.elevationOverlay,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ElevationTokens &&
        other.elevationNone == elevationNone &&
        other.elevationLow == elevationLow &&
        other.elevationMedium == elevationMedium &&
        other.elevationHigh == elevationHigh &&
        other.elevationOverlay == elevationOverlay;
  }

  @override
  int get hashCode => Object.hash(
        elevationNone,
        elevationLow,
        elevationMedium,
        elevationHigh,
        elevationOverlay,
      );

  ElevationTokens lerp(ElevationTokens other, double t) => ElevationTokens(
        elevationNone: lerpDouble(elevationNone, other.elevationNone, t)!,
        elevationLow: lerpDouble(elevationLow, other.elevationLow, t)!,
        elevationMedium:
            lerpDouble(elevationMedium, other.elevationMedium, t)!,
        elevationHigh: lerpDouble(elevationHigh, other.elevationHigh, t)!,
        elevationOverlay:
            lerpDouble(elevationOverlay, other.elevationOverlay, t)!,
      );
}
