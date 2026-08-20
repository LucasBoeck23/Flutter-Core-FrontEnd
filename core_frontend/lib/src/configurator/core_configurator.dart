library;

import 'package:flutter/material.dart';

import '../app/state.dart';
import '../util/app_strings.dart';
import 'sections/colors_section.dart';
import 'sections/font_section.dart';
import 'sections/layout_section.dart';
import 'sections/theme_section.dart';
import 'visual_config.dart';

enum CoreConfiguratorSection {
  theme,
  colors,
  font,
  layout,
}

class CoreConfigurator extends StatelessWidget {
  const CoreConfigurator({super.key, this.sections});

  final List<CoreConfiguratorSection>? sections;

  @override
  Widget build(BuildContext context) {
    final CoreConfiguratorStateController controller =
        CoreInheritedState.of(context);
    final VisualConfig visual = CoreInheritedVisualConfig.of(context);

    final List<CoreConfiguratorSection> visibleSections =
        sections ?? CoreConfiguratorSection.values;

    final List<Widget> children = <Widget>[
      const _ConfiguratorHeader(title: AppStrings.configuratorTitle),
    ];
    bool firstAdded = false;
    for (final CoreConfiguratorSection section in visibleSections) {
      final Widget? frame = _buildSection(controller, visual, section);
      if (frame == null) {
        continue;
      }
      if (firstAdded) {
        children.add(const Divider(height: 1));
      }
      children.add(frame);
      firstAdded = true;
    }

    return Material(
      type: MaterialType.transparency,
      child: ListView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8.0),
        children: children,
      ),
    );
  }

  Widget? _buildSection(
    CoreConfiguratorStateController controller,
    VisualConfig visual,
    CoreConfiguratorSection section,
  ) {
    switch (section) {
      case CoreConfiguratorSection.theme:
        if (visual.themePresets?.isEmpty ?? false) {
          return null;
        }
        return _SectionFrame(
          title: AppStrings.themeSectionTitle,
          child: ThemeSection(
            controller: controller,
            curatedPresets: visual.themePresets,
          ),
        );
      case CoreConfiguratorSection.colors:
        if (visual.colorPaletteByPreset?.isEmpty ?? false) {
          return null;
        }
        return _SectionFrame(
          title: AppStrings.colorsSectionTitle,
          child: ColorsSection(
            controller: controller,
            curatedPaletteByPreset: visual.colorPaletteByPreset,
          ),
        );
      case CoreConfiguratorSection.font:
        return _SectionFrame(
          title: AppStrings.fontSectionTitle,
          child: FontSection(
            controller: controller,
            range: visual.fontScaleRange,
          ),
        );
      case CoreConfiguratorSection.layout:
        if (visual.layoutPresets?.isEmpty ?? false) {
          return null;
        }
        return _SectionFrame(
          title: AppStrings.layoutSectionTitle,
          child: LayoutSection(
            controller: controller,
            curatedPresets: visual.layoutPresets,
          ),
        );
    }
  }
}

class _ConfiguratorHeader extends StatelessWidget {
  const _ConfiguratorHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16.0, 16.0, 16.0, 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

class _SectionFrame extends StatelessWidget {
  const _SectionFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16.0, 12.0, 16.0, 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8.0),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
