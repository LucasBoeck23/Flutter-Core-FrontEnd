library;

import 'package:flutter/widgets.dart';

import 'core_layout_context.dart';
import 'layout_presets.dart';

@immutable
abstract class CoreLayoutPreset {

  const CoreLayoutPreset({required this.name});

  final String name;

  Widget render(BuildContext context, CoreLayoutContext layoutCtx);

  static final Map<String, CoreLayoutPreset> _registered =
      <String, CoreLayoutPreset>{
    'classic_feed': const ClassicFeedLayoutPreset(),
    'hero_list': const HeroListLayoutPreset(),
    'dashboard_grid': const DashboardGridLayoutPreset(),
    'sidebar_content': const SidebarContentLayoutPreset(),
    'master_detail': const MasterDetailLayoutPreset(),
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

  static void register(CoreLayoutPreset preset) {
    _registered[preset.name] = preset;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CoreLayoutPreset &&
        other.runtimeType == runtimeType &&
        other.name == name;
  }

  @override
  int get hashCode => Object.hash(runtimeType, name);

  @override
  String toString() => '$runtimeType(name: $name)';
}
