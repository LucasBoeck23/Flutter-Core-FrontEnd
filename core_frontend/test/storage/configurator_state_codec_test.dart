import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('coreSerializeConfiguratorState', () {
    test('serializa estado default sem customTheme', () {
      final Map<String, Object?> json =
          coreSerializeConfiguratorState(CoreConfiguratorState.defaults);

      expect(json['themeMode'], 'system');
      expect(json['themePresetName'], 'light');
      expect(json['customTheme'], isNull);
      expect(json['useCustomTheme'], false);
      expect(json['customizedFields'], isEmpty);
      expect(json['backgroundColor'], '#FFFFFFFF');
      expect(json['fontScale'], 1.00);
      expect(json['layoutMode'], 'preset');
      expect(json['layoutPresetName'], 'classic_feed');
    });

    test('serializa customTheme com colors quando presente', () {
      final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
      final CoreConfiguratorState state = CoreConfiguratorState.defaults.copyWith(
        customTheme: base,
        useCustomTheme: true,
        customizedFields: <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
          CoreCustomThemeColorField.surface,
        },
      );

      final Map<String, Object?> json = coreSerializeConfiguratorState(state);

      expect(json['useCustomTheme'], true);
      expect(json['customTheme'], isA<Map<String, Object?>>());
      final Map<String, Object?> customTheme =
          json['customTheme']! as Map<String, Object?>;
      expect(customTheme['typography'], isNull);
      expect(customTheme['colors'], isA<Map<String, Object?>>());
      expect(json['customizedFields'], containsAll(<String>['primary', 'surface']));
    });
  });

  group('coreDeserializeConfiguratorState', () {
    test('json vazio retorna defaults', () {
      final CoreConfiguratorState s =
          coreDeserializeConfiguratorState(<String, Object?>{});
      expect(s.themeMode, CoreConfiguratorState.defaults.themeMode);
      expect(s.themePresetName, CoreConfiguratorState.defaults.themePresetName);
      expect(s.fontScale, CoreConfiguratorState.defaults.fontScale);
      expect(s.layoutPresetName, CoreConfiguratorState.defaults.layoutPresetName);
    });

    test('round-trip preserva estado simples', () {
      const CoreConfiguratorState original = CoreConfiguratorState.defaults;
      final Map<String, Object?> json =
          coreSerializeConfiguratorState(original);
      final CoreConfiguratorState restored =
          coreDeserializeConfiguratorState(json);
      expect(restored, original);
    });

    test('round-trip preserva customTheme', () {
      final CoreDesignTokens base = CoreThemePreset.byName('dark').tokens;
      final CoreConfiguratorState original =
          CoreConfiguratorState.defaults.copyWith(
        themeMode: CoreThemeMode.dark,
        themePresetName: 'dark',
        customTheme: base,
        useCustomTheme: true,
        customizedFields: <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
        },
      );
      final Map<String, Object?> json =
          coreSerializeConfiguratorState(original);
      final CoreConfiguratorState restored =
          coreDeserializeConfiguratorState(json);
      expect(restored.useCustomTheme, true);
      expect(restored.customTheme, isNotNull);
      expect(restored.customizedFields,
          contains(CoreCustomThemeColorField.primary));
    });

    test('themeMode inválido cai no fallback default', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'themeMode': 'inexistente'},
      );
      expect(s.themeMode, CoreConfiguratorState.defaults.themeMode);
    });

    test('themeMode não-string cai no fallback default', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'themeMode': 42},
      );
      expect(s.themeMode, CoreConfiguratorState.defaults.themeMode);
    });

    test('themePresetName inválido é clampado', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'themePresetName': 'inexistente'},
      );
      expect(s.themePresetName, 'light');
    });

    test('layoutPresetName inválido é clampado', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'layoutPresetName': 'inexistente'},
      );
      expect(s.layoutPresetName, 'classic_feed');
    });

    test('fontScale fora dos limites é clampado', () {
      final CoreConfiguratorState lo = coreDeserializeConfiguratorState(
        <String, Object?>{'fontScale': 0.1},
      );
      final CoreConfiguratorState hi = coreDeserializeConfiguratorState(
        <String, Object?>{'fontScale': 99.0},
      );
      expect(lo.fontScale, fontScaleMin);
      expect(hi.fontScale, fontScaleMax);
    });

    test('customizedFields aceita lista de nomes válidos', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{
          'customizedFields': <String>['primary', 'surface', 'INEXISTENTE'],
        },
      );
      expect(
        s.customizedFields,
        <CoreCustomThemeColorField>{
          CoreCustomThemeColorField.primary,
          CoreCustomThemeColorField.surface,
        },
      );
    });

    test('customizedFields não-lista vira conjunto vazio', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'customizedFields': 'not-a-list'},
      );
      expect(s.customizedFields, isEmpty);
    });

    test('customTheme não-Map lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(
          <String, Object?>{'customTheme': 'string-invalida'},
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('customTheme com colors não-Map lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(<String, Object?>{
          'customTheme': <String, Object?>{'colors': 'invalido'},
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('customTheme sem colors retorna base do preset', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{
          'themePresetName': 'dark',
          'customTheme': <String, Object?>{'colors': null},
        },
      );
      expect(s.customTheme, isNotNull);
      expect(s.customTheme!.colors,
          CoreThemePreset.byName('dark').tokens.colors);
    });

    test('hex inválido em customTheme.colors lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(<String, Object?>{
          'customTheme': <String, Object?>{
            'colors': <String, Object?>{'primary': 'NOT-HEX'},
          },
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('hex com tamanho errado lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(
          <String, Object?>{'backgroundColor': '#FFF'},
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('hex sem prefixo # também é aceito', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{'backgroundColor': 'FFFFFFFF'},
      );
      expect(s.backgroundColor, const Color(0xFFFFFFFF));
    });

    test('backgroundColor não-string lança FormatException', () {
      expect(
        () => coreDeserializeConfiguratorState(
          <String, Object?>{'backgroundColor': 12345},
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('backgroundColor não permitido cai no default do preset', () {
      final CoreConfiguratorState s = coreDeserializeConfiguratorState(
        <String, Object?>{
          'themePresetName': 'light',
          'backgroundColor': '#FF112233',
        },
      );
      expect(s.backgroundColor, isNot(const Color(0xFF112233)));
    });

    test('hex preserva alpha não-FF', () {
      final CoreDesignTokens base = CoreThemePreset.byName('light').tokens;
      final CoreConfiguratorState state =
          CoreConfiguratorState.defaults.copyWith(
        customTheme: base.copyWith(
          colors: base.colors.copyWith(primary: const Color(0x80123456)),
        ),
        useCustomTheme: true,
      );
      final Map<String, Object?> json = coreSerializeConfiguratorState(state);
      final CoreConfiguratorState restored =
          coreDeserializeConfiguratorState(json);
      expect(restored.customTheme!.colors.primary, const Color(0x80123456));
    });
  });
}
