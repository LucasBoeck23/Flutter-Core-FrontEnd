library;

import 'package:flutter/material.dart';

import '../../app/state.dart';
import '../../util/app_strings.dart';
import '../../util/clamps.dart';
import '../visual_config.dart';
import 'section_label.dart';

class FontSection extends StatelessWidget {
  const FontSection({
    super.key,
    required this.controller,
    required this.range,
  });

  final CoreConfiguratorStateController controller;
  final ScaleRange? range;

  @override
  Widget build(BuildContext context) {
    final ({double min, double max, double step}) effective = range == null
        ? (min: fontScaleMin, max: fontScaleMax, step: 0.05)
        : (min: range!.min, max: range!.max, step: range!.step);

    final int divisions =
        ((effective.max - effective.min) / effective.step).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel(text: AppStrings.fontScaleLabel),
        Row(
          children: <Widget>[
            Expanded(
              child: Slider(
                min: effective.min,
                max: effective.max,
                divisions: divisions > 0 ? divisions : 1,
                value: controller.state.fontScale
                    .clamp(effective.min, effective.max),
                label: AppStrings.fontScaleValue(controller.state.fontScale),
                onChanged: divisions > 0 ? controller.setFontScale : null,
              ),
            ),
            SizedBox(
              width: 64.0,
              child: Text(
                AppStrings.fontScaleValue(controller.state.fontScale),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
