library;

import 'package:flutter/material.dart';

import '../app/state.dart';
import '../design_tokens/color_tokens.dart';
import '../layout/core_layout_mode.dart';
import '../layout/core_layout_preset.dart';
import '../theme/background_palette.dart';
import '../theme/contrast.dart';
import '../theme/core_theme_mode.dart';
import '../theme/theme_resolver.dart';
import '../util/app_colors.dart';
import '../util/app_strings.dart';
import '../util/clamps.dart';
import 'core_configurator_state.dart';
import 'visual_config.dart';

// =====================================================================
// Theme section
// =====================================================================

class ThemeSection extends StatelessWidget {
  const ThemeSection({
    super.key,
    required this.controller,
    required this.curatedPresets,
  });

  final CoreConfiguratorStateController controller;

  /// `null` = sem restrição. Lista não-vazia = só esses presets.
  final List<String>? curatedPresets;

  @override
  Widget build(BuildContext context) {
    final bool highContrastAvailable =
        curatedPresets == null || curatedPresets!.contains('high_contrast');

    final CoreThemeMode mode = controller.state.themeMode;
    final bool highContrastOn =
        controller.state.themePresetName == 'high_contrast';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Label(text: AppStrings.themeModeLabel),
        SegmentedButton<CoreThemeMode>(
          segments: const <ButtonSegment<CoreThemeMode>>[
            ButtonSegment<CoreThemeMode>(
              value: CoreThemeMode.system,
              icon: Icon(Icons.brightness_auto),
              label: Text(AppStrings.themeModeSystem),
            ),
            ButtonSegment<CoreThemeMode>(
              value: CoreThemeMode.light,
              icon: Icon(Icons.light_mode),
              label: Text(AppStrings.themeModeLight),
            ),
            ButtonSegment<CoreThemeMode>(
              value: CoreThemeMode.dark,
              icon: Icon(Icons.dark_mode),
              label: Text(AppStrings.themeModeDark),
            ),
          ],
          selected: <CoreThemeMode>{
            mode == CoreThemeMode.custom ? CoreThemeMode.system : mode,
          },
          onSelectionChanged: (Set<CoreThemeMode> selection) {
            controller.setThemeMode(selection.first);
          },
        ),
        if (highContrastAvailable) ...<Widget>[
          const SizedBox(height: 12.0),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(AppStrings.themePresetHighContrast),
            value: highContrastOn,
            onChanged: (bool enabled) {
              controller.setHighContrast(enabled: enabled);
            },
          ),
        ],
        const SizedBox(height: 8.0),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            TextButton(
              onPressed: controller.resetTheme,
              child: const Text(AppStrings.resetThemeButton),
            ),
            FilledButton.tonal(
              onPressed: () => _confirmAndResetAll(context),
              child: const Text(AppStrings.resetAllButton),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmAndResetAll(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AppStrings.resetAllConfirmTitle),
          content: const Text(AppStrings.resetAllConfirmMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelButton),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.confirmButton),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) {
      controller.resetAll();
    }
  }
}

// =====================================================================
// Colors section
// =====================================================================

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

  /// `null` = paleta default da lib + picker custom liberado.
  /// Não-null = swatches dessa paleta, sem picker.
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
        // Swatch de fundo só vale enquanto a paleta personalizada está
        // desligada — quando ligada, o picker "Fundo" governa o background.
        if (palette.isNotEmpty && !useCustomTheme) ...<Widget>[
          const _Label(text: AppStrings.backgroundColorLabel),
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
            _CustomColorRow(
              label: AppStrings.customColorPrimary,
              field: CoreCustomThemeColorField.primary,
              controller: controller,
              isCustomized: controller.state.customizedFields
                  .contains(CoreCustomThemeColorField.primary),
            ),
            _CustomColorRow(
              label: AppStrings.customColorSecondary,
              field: CoreCustomThemeColorField.secondary,
              controller: controller,
              isCustomized: controller.state.customizedFields
                  .contains(CoreCustomThemeColorField.secondary),
            ),
            _CustomColorRow(
              label: AppStrings.customColorSurface,
              field: CoreCustomThemeColorField.surface,
              controller: controller,
              isCustomized: controller.state.customizedFields
                  .contains(CoreCustomThemeColorField.surface),
            ),
            _CustomColorRow(
              label: AppStrings.customColorBackground,
              field: CoreCustomThemeColorField.background,
              controller: controller,
              isCustomized: controller.state.customizedFields
                  .contains(CoreCustomThemeColorField.background),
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
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12.0),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12.0,
        vertical: 8.0,
      ),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: scheme.error),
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

  /// Quando `false`, o quadradinho mostra estado "vazio" (sem cor de
  /// preenchimento + ícone de "+") em vez de uma cor herdada do preset.
  /// Evita confundir o usuário com cores que ele não escolheu.
  final bool isCustomized;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          InkWell(
            onTap: () => _openPicker(context),
            borderRadius: BorderRadius.circular(8.0),
            child: Container(
              width: 48.0,
              height: 48.0,
              decoration: BoxDecoration(
                color: isCustomized ? _resolveCurrentColor(context) : null,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(
                  color: scheme.outline,
                  style: isCustomized
                      ? BorderStyle.solid
                      : BorderStyle.solid,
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
          ),
        ],
      ),
    );
  }

  Color _resolveCurrentColor(BuildContext context) {
    final ColorTokens? customColors = controller.state.customTheme?.colors;
    if (customColors == null) {
      return Theme.of(context).colorScheme.surface;
    }
    switch (field) {
      case CoreCustomThemeColorField.primary:
        return customColors.primary;
      case CoreCustomThemeColorField.secondary:
        return customColors.secondary;
      case CoreCustomThemeColorField.surface:
        return customColors.surface;
      case CoreCustomThemeColorField.background:
        return customColors.background;
    }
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

// =====================================================================
// Font section
// =====================================================================

class FontSection extends StatelessWidget {
  const FontSection({
    super.key,
    required this.controller,
    required this.range,
  });

  final CoreConfiguratorStateController controller;

  /// `null` = faixa default da lib (`fontScaleMin..fontScaleMax`).
  /// `min == max` = travado.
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
        const _Label(text: AppStrings.fontScaleLabel),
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

// =====================================================================
// Layout section
// =====================================================================

class LayoutSection extends StatelessWidget {
  const LayoutSection({
    super.key,
    required this.controller,
    required this.curatedPresets,
  });

  final CoreConfiguratorStateController controller;

  /// `null` = todos os presets registrados. Lista não-vazia = só esses.
  final List<String>? curatedPresets;

  @override
  Widget build(BuildContext context) {
    final List<String> presets = curatedPresets ?? CoreLayoutPreset.list();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Label(text: AppStrings.layoutModeLabel),
        DropdownButton<CoreLayoutMode>(
          isExpanded: true,
          value: controller.state.layoutMode,
          onChanged: (CoreLayoutMode? next) {
            if (next != null) {
              controller.setLayoutMode(next);
            }
          },
          items: const <DropdownMenuItem<CoreLayoutMode>>[
            DropdownMenuItem<CoreLayoutMode>(
              value: CoreLayoutMode.preset,
              child: Text(AppStrings.layoutModePreset),
            ),
            DropdownMenuItem<CoreLayoutMode>(
              value: CoreLayoutMode.builder,
              child: Text(AppStrings.layoutModeCustom),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        const _Label(text: AppStrings.layoutPresetLabel),
        DropdownButton<String>(
          isExpanded: true,
          value: controller.state.layoutPresetName,
          onChanged: (String? next) {
            if (next != null) {
              controller.setLayoutPresetName(next);
            }
          },
          items: <DropdownMenuItem<String>>[
            for (final String name in presets)
              DropdownMenuItem<String>(
                value: name,
                child: Text(_localizeLayoutPresetName(name)),
              ),
          ],
        ),
      ],
    );
  }
}

String _localizeLayoutPresetName(String name) {
  switch (name) {
    case 'classic_feed':
      return AppStrings.layoutPresetClassicFeed;
    case 'hero_list':
      return AppStrings.layoutPresetHeroList;
    case 'dashboard_grid':
      return AppStrings.layoutPresetDashboardGrid;
    case 'sidebar_content':
      return AppStrings.layoutPresetSidebarContent;
    case 'master_detail':
      return AppStrings.layoutPresetMasterDetail;
    default:
      return name;
  }
}

// =====================================================================
// Shared bits
// =====================================================================

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 4.0),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}
