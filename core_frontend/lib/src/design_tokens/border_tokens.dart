library;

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

  @override
  String toString() {
    return 'BorderTokens('
        'borderWidthThin: $borderWidthThin, '
        'borderWidthMedium: $borderWidthMedium, '
        'borderWidthThick: $borderWidthThick)';
  }
}
