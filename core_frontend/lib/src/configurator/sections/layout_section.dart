library;

import 'package:flutter/material.dart';

import '../../app/state.dart';
import '../../layout/core_layout_mode.dart';
import '../../layout/core_layout_preset.dart';
import '../../util/app_strings.dart';
import 'section_label.dart';

class LayoutSection extends StatelessWidget {
  const LayoutSection({
    super.key,
    required this.controller,
    required this.curatedPresets,
  });

  final CoreConfiguratorStateController controller;
  final List<String>? curatedPresets;

  @override
  Widget build(BuildContext context) {
    final List<String> presets = curatedPresets ?? CoreLayoutPreset.list();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel(text: AppStrings.layoutModeLabel),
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
        const SectionLabel(text: AppStrings.layoutPresetLabel),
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
