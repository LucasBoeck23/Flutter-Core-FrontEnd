library;

import 'package:flutter/widgets.dart';

import 'core_layout_context.dart';
import 'layout_presets.dart';
import 'role_presets/content_with_state_preset.dart';
import 'role_presets/modal_sheet_preset.dart';
import 'role_presets/search_results_preset.dart';
import 'role_presets/tabbed_layout_preset.dart';
import 'role_presets/wizard_flow_preset.dart';

@immutable
abstract class CoreLayoutPreset {

  const CoreLayoutPreset({required this.name});

  final String name;

  Widget render(BuildContext context, CoreLayoutContext layoutCtx);

  static const Map<String, CoreLayoutPreset> _registered =
      <String, CoreLayoutPreset>{
    'classic_feed': ClassicFeedLayoutPreset(),
    'hero_list': HeroListLayoutPreset(),
    'dashboard_grid': DashboardGridLayoutPreset(),
    'sidebar_content': SidebarContentLayoutPreset(),
    'master_detail': MasterDetailLayoutPreset(),
    'wizard_flow': WizardFlowLayoutPreset(),
    'content_with_state': ContentWithStateLayoutPreset(),
    'tabbed_layout': TabbedLayoutPreset(),
    'search_results': SearchResultsLayoutPreset(),
    'modal_sheet': ModalSheetLayoutPreset(),
  };

  static CoreLayoutPreset byName(String name) {
    final CoreLayoutPreset? preset = _registered[name];
    if (preset == null) {
      throw ArgumentError.value(
        name,
        'name',
        'Unknown CoreLayoutPreset. Registered presets: '
            '${_registered.keys.toList()}.',
      );
    }
    return preset;
  }

  static List<String> list() => _registered.keys.toList();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CoreLayoutPreset &&
        other.runtimeType == runtimeType &&
        other.name == name; // coverage:ignore-line
  }

  @override
  int get hashCode => Object.hash(runtimeType, name);

  @override
  String toString() => '$runtimeType(name: $name)';
}
