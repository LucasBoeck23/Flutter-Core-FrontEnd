import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VisualConfig', () {
    test('open tem todos os campos null (sem restrição)', () {
      const VisualConfig v = VisualConfig.open;
      expect(v.themePresets, isNull);
      expect(v.colorPaletteByPreset, isNull);
      expect(v.fontScaleRange, isNull);
      expect(v.layoutPresets, isNull);
    });

    test('themePresets vazio é distinguível de null', () {
      const VisualConfig v = VisualConfig(themePresets: <String>[]);
      expect(v.themePresets, isEmpty);
      expect(v.themePresets, isNotNull);
    });

    test('preserva mapas e listas passadas', () {
      const VisualConfig v = VisualConfig(
        themePresets: <String>['light', 'dark'],
        layoutPresets: <String>['classic_feed'],
        colorPaletteByPreset: <String, List<Color>>{
          'light': <Color>[Color(0xFFFFFFFF)],
        },
        fontScaleRange: ScaleRange(min: 0.8, max: 1.2),
      );
      expect(v.themePresets, hasLength(2));
      expect(v.layoutPresets, hasLength(1));
      expect(v.colorPaletteByPreset!['light'], hasLength(1));
      expect(v.fontScaleRange!.min, 0.8);
    });
  });

  group('ScaleRange', () {
    test('default step é 0.05', () {
      const ScaleRange r = ScaleRange(min: 0.8, max: 1.5);
      expect(r.step, 0.05);
    });

    test('step custom é preservado', () {
      const ScaleRange r = ScaleRange(min: 0.8, max: 1.5, step: 0.1);
      expect(r.step, 0.1);
    });

    test('asserts em min/max/step inválidos', () {
      expect(() => ScaleRange(min: 0, max: 1), throwsA(isA<AssertionError>()));
      expect(
        () => ScaleRange(min: 1, max: 0.5),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => ScaleRange(min: 0.8, max: 1.5, step: 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
