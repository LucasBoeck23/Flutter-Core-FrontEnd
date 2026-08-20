library;

export 'src/app/core_app.dart' show CoreApp;
export 'src/app/state.dart'
    show
        CoreConfiguratorStateController,
        CoreInheritedState,
        CoreInheritedVisualConfig;

export 'src/components/core_app_shell.dart'
    show CoreAppShell, CoreAppShellDestination;
export 'src/components/core_card.dart' show CoreCard, CoreCardVariant;
export 'src/components/core_carousel.dart' show CoreCarousel;
export 'src/components/core_grid.dart' show CoreGrid;
export 'src/components/core_list.dart'
    show CoreList, CoreListAxis, CoreListVariant;
export 'src/components/ui_role.dart'
    show UiRole, UiRoleProvider, UiRoleScope;

export 'src/configurator/core_configurator.dart'
    show CoreConfigurator, CoreConfiguratorSection;
export 'src/configurator/core_configurator_state.dart'
    show CoreConfiguratorState, CoreCustomThemeColorField;
export 'src/configurator/visual_config.dart' show ScaleRange, VisualConfig;

export 'src/design_tokens/border_tokens.dart' show BorderTokens;
export 'src/design_tokens/color_tokens.dart' show ColorTokens;
export 'src/design_tokens/core_design_tokens.dart' show CoreDesignTokens;
export 'src/design_tokens/elevation_tokens.dart' show ElevationTokens;
export 'src/design_tokens/motion_tokens.dart' show MotionTokens;
export 'src/design_tokens/radius_tokens.dart' show RadiusTokens;
export 'src/design_tokens/spacing_tokens.dart' show SpacingTokens;
export 'src/design_tokens/typography_tokens.dart' show TypographyTokens;

export 'src/layout/core_layout.dart' show CoreLayout, CoreLayoutBuilder;
export 'src/layout/core_layout_context.dart' show CoreLayoutContext;
export 'src/layout/core_layout_mode.dart' show CoreLayoutMode;
export 'src/layout/core_layout_preset.dart' show CoreLayoutPreset;
export 'src/layout/layout_presets.dart'
    show
        ClassicFeedLayoutPreset,
        DashboardGridLayoutPreset,
        HeroListLayoutPreset,
        MasterDetailLayoutPreset,
        SidebarContentLayoutPreset;
export 'src/layout/role_presets/content_with_state_preset.dart'
    show ContentWithStateLayoutPreset;
export 'src/layout/role_presets/modal_sheet_preset.dart'
    show ModalSheetLayoutPreset;
export 'src/layout/role_presets/search_results_preset.dart'
    show SearchResultsLayoutPreset;
export 'src/layout/role_presets/tabbed_layout_preset.dart'
    show TabbedLayoutPreset;
export 'src/layout/role_presets/wizard_flow_preset.dart'
    show WizardFlowLayoutPreset;

export 'src/theme/background_palette.dart' show BackgroundPalette;

export 'src/responsive/core_breakpoint.dart'
    show CoreBreakpoint, CoreBreakpointX;
export 'src/responsive/core_responsive.dart' show CoreResponsive;

export 'src/storage/configurator_state_codec.dart'
    show coreDeserializeConfiguratorState, coreSerializeConfiguratorState;
export 'src/storage/core_shared_preferences_storage_adapter.dart'
    show CoreSharedPreferencesStorageAdapter;
export 'src/storage/core_storage_adapter.dart' show CoreStorageAdapter;

export 'src/theme/contrast.dart'
    show
        CoreContrastPair,
        CoreContrastWarning,
        computeContrastWarnings,
        contrastRatio,
        coreContrastBlockThreshold,
        coreContrastWarningThreshold,
        relativeLuminance;
export 'src/theme/core_theme_mode.dart' show CoreThemeMode;
export 'src/theme/core_theme_preset.dart' show CoreThemePreset;
export 'src/theme/presets.dart'
    show
        buildDarkDesignTokens,
        buildHighContrastDesignTokens,
        buildLightDesignTokens;
export 'src/theme/theme_resolver.dart'
    show ResolvedTheme, resolveActivePresetName, resolveTheme;

export 'src/util/app_colors.dart' show AppColors;
export 'src/util/app_strings.dart' show AppStrings;
export 'src/util/clamps.dart'
    show
        clampBackgroundColor,
        clampFontScale,
        clampLayoutPreset,
        clampThemePreset,
        fontScaleDefault,
        fontScaleMax,
        fontScaleMin;
