library;

abstract final class AppStrings {

  static const String configuratorTitle = 'Configurações';
  static const String resetAllButton = 'Redefinir tudo';
  static const String resetAllConfirmTitle = 'Redefinir todas as configurações?';
  static const String resetAllConfirmMessage =
      'Isso restaura tema, cores, fonte e layout aos valores padrão. '
      'A ação não pode ser desfeita.';
  static const String confirmButton = 'Confirmar';
  static const String cancelButton = 'Cancelar';

  static const String themeSectionTitle = 'Tema';
  static const String colorsSectionTitle = 'Cores';
  static const String fontSectionTitle = 'Fonte';
  static const String layoutSectionTitle = 'Layout';

  static const String themeModeLabel = 'Modo de tema';
  static const String themeModeSystem = 'Sistema';
  static const String themeModeLight = 'Claro';
  static const String themeModeDark = 'Escuro';
  static const String themePresetHighContrast = 'Alto contraste';
  static const String resetThemeButton = 'Redefinir tema';

  static const String backgroundColorLabel = 'Cor de fundo';
  static const String useCustomThemeLabel = 'Usar paleta personalizada';
  static const String useCustomThemeHint =
      'Quando ligado, as cores escolhidas abaixo são aplicadas. '
      'Quando desligado, o tema atual é usado sem alterações.';
  static const String customColorPrimary = 'Primária';
  static const String customColorSecondary = 'Secundária';
  static const String customColorSurface = 'Superfície';
  static const String customColorBackground = 'Fundo';

  static const String contrastWarningTitle =
      'Algumas combinações estão difíceis de ler';
  static const String contrastWarningHelp =
      'O ideal é manter contraste maior ou igual a 4,5 entre cor e texto. '
      'Você pode continuar mesmo assim.';

  static String contrastPairLabel(String pair) {
    switch (pair) {
      case 'primary':
        return 'Cor primária com seu texto';
      case 'surface':
        return 'Superfície dos cartões com seu texto';
      case 'background':
        return 'Fundo da tela com seu texto';
      case 'error':
        return 'Cor de erro com seu texto';
    }
    return pair;
  }

  static String contrastRatioValue(double ratio) {
    final String formatted = ratio.toStringAsFixed(1).replaceAll('.', ',');
    return 'contraste $formatted (mínimo 4,5)';
  }

  static const String fontScaleLabel = 'Tamanho da fonte';

  static String fontScaleValue(double scale) =>
      '${scale.toStringAsFixed(2).replaceAll('.', ',')}x';

  static const String layoutModeLabel = 'Modo de layout';
  static const String layoutModePreset = 'Predefinido';
  static const String layoutModeCustom = 'Personalizado';
  static const String layoutPresetLabel = 'Layout predefinido';
  static const String layoutPresetClassicFeed = 'Feed clássico';
  static const String layoutPresetHeroList = 'Lista com destaque';
  static const String layoutPresetDashboardGrid = 'Painel em grade';
  static const String layoutPresetSidebarContent = 'Barra lateral + conteúdo';
  static const String layoutPresetMasterDetail = 'Mestre + detalhe';

  static const String tabPrefix = 'Aba';
  static const String emptyStateTitle = 'Nada por aqui ainda';
  static const String emptyStateMessage =
      'Quando houver conteúdo, ele aparecerá nesta seção.';
  static const String searchEmptyTitle = 'Sem resultados';

  static String tabLabelForRole(Object role) {
    final String name = role.toString().split('.').last;
    switch (name) {
      case 'header':
        return 'Cabeçalho';
      case 'hero':
        return 'Destaque';
      case 'body':
        return 'Conteúdo';
      case 'carousel':
        return 'Carrossel';
      case 'grid':
        return 'Grade';
      case 'list':
        return 'Lista';
      case 'card':
        return 'Cartão';
    }
    return name;
  }
}
