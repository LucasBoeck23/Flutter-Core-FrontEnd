library;

import 'package:flutter/painting.dart' show Color;
import 'package:meta/meta.dart';

@immutable
class ColorTokens {

  const ColorTokens({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.surface,
    required this.onSurface,
    required this.background,
    required this.onBackground,
    required this.error,
    required this.onError,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.outline,
    required this.disabled,
  });

  final Color primary;

  final Color onPrimary;

  final Color secondary;

  final Color onSecondary;

  final Color surface;

  final Color onSurface;

  final Color background;

  final Color onBackground;

  final Color error;

  final Color onError;

  final Color success;

  final Color onSuccess;

  final Color warning;

  final Color onWarning;

  final Color outline;

  final Color disabled;

  ColorTokens copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? surface,
    Color? onSurface,
    Color? background,
    Color? onBackground,
    Color? error,
    Color? onError,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? outline,
    Color? disabled,
  }) {
    return ColorTokens(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      outline: outline ?? this.outline,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ColorTokens &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.secondary == secondary &&
        other.onSecondary == onSecondary &&
        other.surface == surface &&
        other.onSurface == onSurface &&
        other.background == background &&
        other.onBackground == onBackground &&
        other.error == error &&
        other.onError == onError &&
        other.success == success &&
        other.onSuccess == onSuccess &&
        other.warning == warning &&
        other.onWarning == onWarning &&
        other.outline == outline &&
        other.disabled == disabled;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        primary,
        onPrimary,
        secondary,
        onSecondary,
        surface,
        onSurface,
        background,
        onBackground,
        error,
        onError,
        success,
        onSuccess,
        warning,
        onWarning,
        outline,
        disabled,
      ]);

  @override
  String toString() {
    return 'ColorTokens('
        'primary: $primary, onPrimary: $onPrimary, '
        'secondary: $secondary, onSecondary: $onSecondary, '
        'surface: $surface, onSurface: $onSurface, '
        'background: $background, onBackground: $onBackground, '
        'error: $error, onError: $onError, '
        'success: $success, onSuccess: $onSuccess, '
        'warning: $warning, onWarning: $onWarning, '
        'outline: $outline, disabled: $disabled)';
  }
}
