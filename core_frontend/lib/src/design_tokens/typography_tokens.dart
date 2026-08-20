library;

import 'package:flutter/material.dart' show TextTheme;
import 'package:flutter/painting.dart' show TextStyle;
import 'package:meta/meta.dart';

@immutable
class TypographyTokens {
  const TypographyTokens({
    required this.displayLarge,
    required this.displayMedium,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.titleLarge,
    required this.titleMedium,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelSmall,
  });
  final TextStyle displayLarge;

  final TextStyle displayMedium;

  final TextStyle headlineLarge;

  final TextStyle headlineMedium;

  final TextStyle titleLarge;

  final TextStyle titleMedium;

  final TextStyle bodyLarge;

  final TextStyle bodyMedium;

  final TextStyle bodySmall;

  final TextStyle labelLarge;

  final TextStyle labelSmall;

  TypographyTokens copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelSmall,
  }) {
    return TypographyTokens(
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      headlineLarge: headlineLarge ?? this.headlineLarge,
      headlineMedium: headlineMedium ?? this.headlineMedium,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelSmall: labelSmall ?? this.labelSmall,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is TypographyTokens &&
        other.displayLarge == displayLarge &&
        other.displayMedium == displayMedium &&
        other.headlineLarge == headlineLarge &&
        other.headlineMedium == headlineMedium &&
        other.titleLarge == titleLarge &&
        other.titleMedium == titleMedium &&
        other.bodyLarge == bodyLarge &&
        other.bodyMedium == bodyMedium &&
        other.bodySmall == bodySmall &&
        other.labelLarge == labelLarge &&
        other.labelSmall == labelSmall;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        displayLarge,
        displayMedium,
        headlineLarge,
        headlineMedium,
        titleLarge,
        titleMedium,
        bodyLarge,
        bodyMedium,
        bodySmall,
        labelLarge,
        labelSmall,
      ]);

  TextTheme toTextTheme() => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelSmall: labelSmall,
      );

  TypographyTokens lerp(TypographyTokens other, double t) => TypographyTokens(
        displayLarge: TextStyle.lerp(displayLarge, other.displayLarge, t)!,
        displayMedium: TextStyle.lerp(displayMedium, other.displayMedium, t)!,
        headlineLarge: TextStyle.lerp(headlineLarge, other.headlineLarge, t)!,
        headlineMedium:
            TextStyle.lerp(headlineMedium, other.headlineMedium, t)!,
        titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t)!,
        titleMedium: TextStyle.lerp(titleMedium, other.titleMedium, t)!,
        bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
        bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
        bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
        labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t)!,
        labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t)!,
      );
}
