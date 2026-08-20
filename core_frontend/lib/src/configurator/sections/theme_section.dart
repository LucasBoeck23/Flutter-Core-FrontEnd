library;

import 'package:flutter/material.dart';

import '../../app/state.dart';
import '../../theme/core_theme_mode.dart';
import '../../util/app_strings.dart';
import 'section_label.dart';

class ThemeSection extends StatelessWidget {
  const ThemeSection({
    super.key,
    required this.controller,
    required this.curatedPresets,
  });

  final CoreConfiguratorStateController controller;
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
        const SectionLabel(text: AppStrings.themeModeLabel),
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
