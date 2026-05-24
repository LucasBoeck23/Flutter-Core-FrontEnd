library;

import 'package:flutter/painting.dart' show Color;

import '../util/app_colors.dart';

abstract class BackgroundPalette {
  static const Map<String, List<Color>> byPreset = <String, List<Color>>{
    'light': <Color>[
      AppColors.white,
      AppColors.grayLightest,
      AppColors.paperBeige,
      AppColors.skyTint,
      AppColors.leafTint,
      AppColors.roseTint,
      AppColors.sandTint,
      AppColors.lavenderTint,
    ],
    'dark': <Color>[
      AppColors.grayDarkest,
      AppColors.grayDark,
      AppColors.skyDeep,
      AppColors.leafDeep,
      AppColors.magentaDeep,
      AppColors.sandDeep,
      AppColors.grayDarker,
      AppColors.grayBlackish,
    ],
    'high_contrast': <Color>[
      AppColors.black,
    ],
  };

  static bool isAllowed(String presetName, Color color) {
    return byPreset[presetName]?.contains(color) ?? false;
  }

  static Color defaultFor(String presetName) {
    final List<Color>? palette = byPreset[presetName];
    if (palette != null && palette.isNotEmpty) {
      return palette.first;
    }
    return byPreset['light']!.first;
  }
}
