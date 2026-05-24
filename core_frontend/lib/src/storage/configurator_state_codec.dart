library;

import 'package:flutter/painting.dart' show Color;

import '../configurator/core_configurator_state.dart';
import '../design_tokens/color_tokens.dart';
import '../design_tokens/core_design_tokens.dart';
import '../layout/core_layout_mode.dart';
import '../theme/core_theme_mode.dart';
import '../theme/core_theme_preset.dart';
import '../util/clamps.dart';

Map<String, Object?> coreSerializeConfiguratorState(
  CoreConfiguratorState state,
) {
  return <String, Object?>{
    'themeMode': state.themeMode.name,
    'themePresetName': state.themePresetName,
    'customTheme': state.customTheme == null
        ? null
        : <String, Object?>{
            'colors': _serializeColors(state.customTheme!.colors),
            'typography': null,
          },
    'useCustomTheme': state.useCustomTheme,
    'customizedFields':
        state.customizedFields.map((f) => f.name).toList(growable: false),
    'backgroundColor': _colorToHex(state.backgroundColor),
    'fontScale': state.fontScale,
    'layoutMode': state.layoutMode.name,
    'layoutPresetName': state.layoutPresetName,
  };
}

CoreConfiguratorState coreDeserializeConfiguratorState(
  Map<String, Object?> json,
) {
  const CoreConfiguratorState defaults = CoreConfiguratorState.defaults;

  final CoreThemeMode themeMode = _enumByName(
    CoreThemeMode.values,
    json['themeMode'],
    defaults.themeMode,
  );
  final CoreLayoutMode layoutMode = _enumByName(
    CoreLayoutMode.values,
    json['layoutMode'],
    defaults.layoutMode,
  );

  final String themePresetName = clampThemePreset(
    (json['themePresetName'] as String?) ?? defaults.themePresetName,
  );
  final String layoutPresetName = clampLayoutPreset(
    (json['layoutPresetName'] as String?) ?? defaults.layoutPresetName,
  );
  final double fontScale = clampFontScaleReporting(
    (json['fontScale'] as num?)?.toDouble() ?? defaults.fontScale,
  );

  final Color backgroundColorRaw = _readHexColor(
        json['backgroundColor'],
        fieldName: 'backgroundColor',
      ) ??
      defaults.backgroundColor;

  final CoreDesignTokens? customTheme = _readCustomTheme(
    json['customTheme'],
    themePresetName,
  );
  final bool useCustomTheme =
      (json['useCustomTheme'] as bool?) ?? defaults.useCustomTheme;

  final Set<CoreCustomThemeColorField> customizedFields =
      _readCustomizedFields(json['customizedFields']);

  final CoreConfiguratorState intermediate = CoreConfiguratorState(
    themeMode: themeMode,
    themePresetName: themePresetName,
    backgroundColor: backgroundColorRaw,
    fontScale: fontScale,
    layoutMode: layoutMode,
    layoutPresetName: layoutPresetName,
    customTheme: customTheme,
    useCustomTheme: useCustomTheme,
    customizedFields: customizedFields,
  );

  return intermediate.copyWith(
    backgroundColor: clampBackgroundColor(intermediate, backgroundColorRaw),
  );
}

Set<CoreCustomThemeColorField> _readCustomizedFields(Object? raw) {
  if (raw is! List) {
    return const <CoreCustomThemeColorField>{};
  }
  final Set<CoreCustomThemeColorField> result =
      <CoreCustomThemeColorField>{};
  for (final Object? entry in raw) {
    if (entry is! String) continue;
    for (final CoreCustomThemeColorField f
        in CoreCustomThemeColorField.values) {
      if (f.name == entry) {
        result.add(f);
        break;
      }
    }
  }
  return result;
}

T _enumByName<T extends Enum>(List<T> values, Object? raw, T fallback) {
  if (raw is! String) {
    return fallback;
  }
  for (final T value in values) {
    if (value.name == raw) {
      return value;
    }
  }
  return fallback;
}

Map<String, Object?> _serializeColors(ColorTokens c) {
  return <String, Object?>{
    'primary': _colorToHex(c.primary),
    'onPrimary': _colorToHex(c.onPrimary),
    'secondary': _colorToHex(c.secondary),
    'onSecondary': _colorToHex(c.onSecondary),
    'surface': _colorToHex(c.surface),
    'onSurface': _colorToHex(c.onSurface),
    'background': _colorToHex(c.background),
    'onBackground': _colorToHex(c.onBackground),
    'error': _colorToHex(c.error),
    'onError': _colorToHex(c.onError),
    'success': _colorToHex(c.success),
    'onSuccess': _colorToHex(c.onSuccess),
    'warning': _colorToHex(c.warning),
    'onWarning': _colorToHex(c.onWarning),
    'outline': _colorToHex(c.outline),
    'disabled': _colorToHex(c.disabled),
  };
}

CoreDesignTokens? _readCustomTheme(Object? raw, String themePresetName) {
  if (raw == null) {
    return null;
  }
  if (raw is! Map) {
    throw FormatException(
      'Field "customTheme" must be a Map, got ${raw.runtimeType}.',
    );
  }
  final CoreDesignTokens base = CoreThemePreset.byName(themePresetName).tokens;

  final Object? colorsRaw = raw['colors'];
  if (colorsRaw == null) {
    return base;
  }
  if (colorsRaw is! Map) {
    throw FormatException(
      'Field "customTheme.colors" must be a Map, got ${colorsRaw.runtimeType}.',
    );
  }

  final ColorTokens b = base.colors;
  Color read(String key, Color fallback) =>
      _readHexColor(colorsRaw[key], fieldName: 'customTheme.colors.$key') ??
      fallback;

  return base.copyWith(
    colors: ColorTokens(
      primary: read('primary', b.primary),
      onPrimary: read('onPrimary', b.onPrimary),
      secondary: read('secondary', b.secondary),
      onSecondary: read('onSecondary', b.onSecondary),
      surface: read('surface', b.surface),
      onSurface: read('onSurface', b.onSurface),
      background: read('background', b.background),
      onBackground: read('onBackground', b.onBackground),
      error: read('error', b.error),
      onError: read('onError', b.onError),
      success: read('success', b.success),
      onSuccess: read('onSuccess', b.onSuccess),
      warning: read('warning', b.warning),
      onWarning: read('onWarning', b.onWarning),
      outline: read('outline', b.outline),
      disabled: read('disabled', b.disabled),
    ),
  );
}

Color? _readHexColor(Object? raw, {required String fieldName}) {
  if (raw == null) {
    return null;
  }
  if (raw is! String) {
    throw FormatException(
      'Field "$fieldName" must be a String, got ${raw.runtimeType}.',
    );
  }
  final String body = raw.startsWith('#') ? raw.substring(1) : raw;
  if (body.length != 8) {
    throw FormatException(
      'Field "$fieldName" must be a #AARRGGBB hex string, got "$raw".',
    );
  }
  final int? parsed = int.tryParse(body, radix: 16);
  if (parsed == null) {
    throw FormatException(
      'Field "$fieldName" must be a valid hex string, got "$raw".',
    );
  }
  return Color(parsed);
}

String _colorToHex(Color color) {
  final String hex =
      color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return '#$hex';
}
