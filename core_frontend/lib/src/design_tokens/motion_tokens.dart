library;

import 'package:flutter/animation.dart' show Curve, Curves;
import 'package:meta/meta.dart';

@immutable
class MotionTokens {

  const MotionTokens({
    this.durationFast = const Duration(milliseconds: 150),
    this.durationMedium = const Duration(milliseconds: 250),
    this.durationSlow = const Duration(milliseconds: 400),
    this.curveStandard = Curves.easeInOut,
  });

  final Duration durationFast;

  final Duration durationMedium;

  final Duration durationSlow;

  final Curve curveStandard;

  MotionTokens copyWith({
    Duration? durationFast,
    Duration? durationMedium,
    Duration? durationSlow,
    Curve? curveStandard,
  }) {
    return MotionTokens(
      durationFast: durationFast ?? this.durationFast,
      durationMedium: durationMedium ?? this.durationMedium,
      durationSlow: durationSlow ?? this.durationSlow,
      curveStandard: curveStandard ?? this.curveStandard,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is MotionTokens &&
        other.durationFast == durationFast &&
        other.durationMedium == durationMedium &&
        other.durationSlow == durationSlow &&
        other.curveStandard == curveStandard;
  }

  @override
  int get hashCode => Object.hash(
        durationFast,
        durationMedium,
        durationSlow,
        curveStandard,
      );

  @override
  String toString() {
    return 'MotionTokens('
        'durationFast: $durationFast, '
        'durationMedium: $durationMedium, '
        'durationSlow: $durationSlow, '
        'curveStandard: $curveStandard)';
  }
}
