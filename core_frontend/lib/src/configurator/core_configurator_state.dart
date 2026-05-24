library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

import '../design_tokens/core_design_tokens.dart';
import '../layout/core_layout_mode.dart';
import '../theme/core_theme_mode.dart';
import '../util/app_colors.dart';

/// Identifica qual slot do [ColorTokens] ativo o end user está editando
/// pelo color picker do `CoreConfigurator`.
enum CoreCustomThemeColorField {
  primary,
  secondary,
  surface,
  background,
}

@immutable
class CoreConfiguratorState {
  const CoreConfiguratorState({
    required this.themeMode,
    required this.themePresetName,
    required this.backgroundColor,
    required this.fontScale,
    required this.layoutMode,
    required this.layoutPresetName,
    this.customTheme,
    this.useCustomTheme = false,
    this.customizedFields = const <CoreCustomThemeColorField>{},
  });

  final CoreThemeMode themeMode;
  final String themePresetName;

  /// Tokens com sobrescritas escolhidas pelo end user (color picker).
  /// Ficam guardados mesmo quando [useCustomTheme] é falso, para que
  /// o usuário possa religar a paleta sem perder os ajustes.
  final CoreDesignTokens? customTheme;

  /// Quando `true` e [customTheme] não é nulo, o tema final usa as
  /// cores customizadas. Quando `false`, o preset declarado em
  /// [themePresetName] (ou o resolvido por sistema) é usado mesmo
  /// se [customTheme] estiver definido.
  final bool useCustomTheme;

  /// Conjunto de campos que o end user **explicitamente** escolheu via
  /// picker. Os demais fields em [customTheme] são herdados do preset
  /// base (servem como ponto de partida quando o usuário começa a
  /// customizar). A UI usa este set para mostrar o estado "vazio" nos
  /// rows que ainda não foram tocados.
  final Set<CoreCustomThemeColorField> customizedFields;

  final Color backgroundColor;
  final double fontScale;
  final CoreLayoutMode layoutMode;
  final String layoutPresetName;

  static const CoreConfiguratorState defaults = CoreConfiguratorState(
    themeMode: CoreThemeMode.system,
    themePresetName: 'light',
    backgroundColor: AppColors.white,
    fontScale: 1.00,
    layoutMode: CoreLayoutMode.preset,
    layoutPresetName: 'classic_feed',
  );

  CoreConfiguratorState copyWith({
    CoreThemeMode? themeMode,
    String? themePresetName,
    CoreDesignTokens? customTheme,
    bool? useCustomTheme,
    Set<CoreCustomThemeColorField>? customizedFields,
    Color? backgroundColor,
    double? fontScale,
    CoreLayoutMode? layoutMode,
    String? layoutPresetName,
  }) {
    return CoreConfiguratorState(
      themeMode: themeMode ?? this.themeMode,
      themePresetName: themePresetName ?? this.themePresetName,
      customTheme: customTheme ?? this.customTheme,
      useCustomTheme: useCustomTheme ?? this.useCustomTheme,
      customizedFields: customizedFields ?? this.customizedFields,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontScale: fontScale ?? this.fontScale,
      layoutMode: layoutMode ?? this.layoutMode,
      layoutPresetName: layoutPresetName ?? this.layoutPresetName,
    );
  }

  CoreConfiguratorState clearCustomTheme() {
    return CoreConfiguratorState(
      themeMode: themeMode,
      themePresetName: themePresetName,
      backgroundColor: backgroundColor,
      fontScale: fontScale,
      layoutMode: layoutMode,
      layoutPresetName: layoutPresetName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CoreConfiguratorState &&
        other.themeMode == themeMode &&
        other.themePresetName == themePresetName &&
        other.customTheme == customTheme &&
        other.useCustomTheme == useCustomTheme &&
        _setEquals(other.customizedFields, customizedFields) &&
        other.backgroundColor == backgroundColor &&
        other.fontScale == fontScale &&
        other.layoutMode == layoutMode &&
        other.layoutPresetName == layoutPresetName;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        themeMode,
        themePresetName,
        customTheme,
        useCustomTheme,
        Object.hashAllUnordered(customizedFields),
        backgroundColor,
        fontScale,
        layoutMode,
        layoutPresetName,
      ]);

  @override
  String toString() {
    return 'CoreConfiguratorState('
        'themeMode: $themeMode, '
        'themePresetName: $themePresetName, '
        'customTheme: $customTheme, '
        'useCustomTheme: $useCustomTheme, '
        'customizedFields: $customizedFields, '
        'backgroundColor: $backgroundColor, '
        'fontScale: $fontScale, '
        'layoutMode: $layoutMode, '
        'layoutPresetName: $layoutPresetName)';
  }
}

bool _setEquals(
  Set<CoreCustomThemeColorField> a,
  Set<CoreCustomThemeColorField> b,
) {
  if (a.length != b.length) return false;
  for (final CoreCustomThemeColorField f in a) {
    if (!b.contains(f)) return false;
  }
  return true;
}
