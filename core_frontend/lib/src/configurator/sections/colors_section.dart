library;

import 'package:flutter/material.dart';

import '../../app/state.dart';
import '../../design_tokens/color_tokens.dart';
import '../../theme/background_palette.dart';
import '../../theme/contrast.dart';
import '../../theme/theme_resolver.dart';
import '../../util/app_colors.dart';
import '../../util/app_strings.dart';
import '../core_configurator_state.dart';
import 'section_label.dart';

const List<Color> _kBasicCustomColors = <Color>[
  AppColors.black,
  AppColors.white,
  AppColors.redPicker,
  AppColors.blueMaterial,
  AppColors.greenMaterial,
  AppColors.orangeMaterial,
  AppColors.purpleMaterial,
  AppColors.blueGray,
];

class ColorsSection extends StatelessWidget {
  const ColorsSection({
    super.key,
    required this.controller,
    required this.curatedPaletteByPreset,
  });

  final CoreConfiguratorStateController controller;
  final Map<String, List<Color>>? curatedPaletteByPreset;

  @override
  Widget build(BuildContext context) {
    final Brightness platformBrightness =
        MediaQuery.platformBrightnessOf(context);
    final String activePresetName = resolveActivePresetName(
      controller.state,
      platformBrightness,
    );

    final List<Color> palette = curatedPaletteByPreset == null
        ? BackgroundPalette.byPreset[activePresetName] ?? const <Color>[]
        : curatedPaletteByPreset![activePresetName] ?? const <Color>[];

    final bool customAllowed = curatedPaletteByPreset == null;
    final List<CoreContrastWarning> warnings = controller.contrastWarnings;
    final bool useCustomTheme = controller.state.useCustomTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (warnings.isNotEmpty) _ContrastWarningBanner(warnings: warnings),
        if (palette.isNotEmpty && !useCustomTheme) ...<Widget>[
          const SectionLabel(text: AppStrings.backgroundColorLabel),
          SizedBox(
            height: 56.0,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: palette.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (BuildContext context, int index) {
                final Color color = palette[index];
                final bool selected =
                    controller.state.backgroundColor == color;
                return _ColorSwatch(
                  color: color,
                  selected: selected,
                  onTap: () => controller.setBackgroundColor(color),
                );
              },
            ),
          ),
        ],
        if (customAllowed) ...<Widget>[
          const SizedBox(height: 16.0),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(AppStrings.useCustomThemeLabel),
            subtitle: const Text(AppStrings.useCustomThemeHint),
            value: useCustomTheme,
            onChanged: (bool enabled) {
              controller.setUseCustomTheme(enabled: enabled);
            },
          ),
          if (useCustomTheme) ...<Widget>[
            const SizedBox(height: 8.0),
            for (final ({String label, CoreCustomThemeColorField field}) row
                in const <({String label, CoreCustomThemeColorField field})>[
              (
                label: AppStrings.customColorPrimary,
                field: CoreCustomThemeColorField.primary,
              ),
              (
                label: AppStrings.customColorSecondary,
                field: CoreCustomThemeColorField.secondary,
              ),
              (
                label: AppStrings.customColorSurface,
                field: CoreCustomThemeColorField.surface,
              ),
              (
                label: AppStrings.customColorBackground,
                field: CoreCustomThemeColorField.background,
              ),
            ])
              _CustomColorRow(
                label: row.label,
                field: row.field,
                controller: controller,
                isCustomized:
                    controller.state.customizedFields.contains(row.field),
              ),
          ],
        ],
      ],
    );
  }
}

class _ContrastWarningBanner extends StatelessWidget {
  const _ContrastWarningBanner({required this.warnings});

  final List<CoreContrastWarning> warnings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: 12.0),
      color: scheme.errorContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(color: scheme.error),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12.0,
          vertical: 8.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppStrings.contrastWarningTitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              AppStrings.contrastWarningHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 6.0),
            for (final CoreContrastWarning warning in warnings)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 2.0),
                child: Text(
                  '• ${AppStrings.contrastPairLabel(warning.pair.name)} '
                  '(${AppStrings.contrastRatioValue(warning.ratio)})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        width: 48.0,
        height: 48.0,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline,
            width: selected ? 2.5 : 1.0,
          ),
        ),
      ),
    );
  }
}

class _CustomColorRow extends StatelessWidget {
  const _CustomColorRow({
    required this.label,
    required this.field,
    required this.controller,
    required this.isCustomized,
  });

  final String label;
  final CoreCustomThemeColorField field;
  final CoreConfiguratorStateController controller;
  final bool isCustomized;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      onTap: () => _openPicker(context),
      trailing: Container(
        width: 48.0,
        height: 48.0,
        decoration: BoxDecoration(
          color: isCustomized ? _resolveCurrentColor(context) : null,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: scheme.outline,
            width: isCustomized ? 1.0 : 1.5,
          ),
        ),
        child: isCustomized
            ? null
            : Icon(
                Icons.add,
                size: 20,
                color: scheme.onSurface.withValues(alpha: 0.5),
              ),
      ),
    );
  }

  Color _resolveCurrentColor(BuildContext context) {
    final ColorTokens? customColors = controller.state.customTheme?.colors;
    if (customColors == null) {
      return Theme.of(context).colorScheme.surface;
    }
    return switch (field) {
      CoreCustomThemeColorField.primary => customColors.primary,
      CoreCustomThemeColorField.secondary => customColors.secondary,
      CoreCustomThemeColorField.surface => customColors.surface,
      CoreCustomThemeColorField.background => customColors.background,
    };
  }

  Future<void> _openPicker(BuildContext context) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color? picked = await showDialog<Color>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: Text(label),
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: <Widget>[
                  for (final Color color in _kBasicCustomColors)
                    InkWell(
                      onTap: () => Navigator.of(dialogContext).pop(color),
                      borderRadius: BorderRadius.circular(8.0),
                      child: Container(
                        width: 48.0,
                        height: 48.0,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: scheme.outline),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
    if (picked != null) {
      controller.setCustomThemeColor(field, picked);
    }
  }
}
