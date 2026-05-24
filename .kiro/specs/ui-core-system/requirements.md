# Requirements Document

## Introduction

Este documento descreve os requisitos do **UI Core System** da biblioteca Flutter `core_frontend`: um conjunto coeso de capacidades de camada de apresentação que ajuda o Consumer_Developer a montar telas para celular, tablet e telas grandes (web/desktop) de forma consistente, responsiva, acessível e personalizável pelo End_User.

O UI Core System é organizado em sete pilares interdependentes:

1. **Design_Tokens** — fonte única e tipada de cores, tipografia, espaçamentos, raios, sombras e durações de animação, expostos via `ThemeExtension`.
2. **Theme_System** — Theme_Presets fixos (`light`, `dark`, `high_contrast`) que respeitam o Material 3 Window Size Classes, suporte a Theme_Mode `system` e Custom_Theme construído pelo End_User a partir de um Theme_Preset.
3. **Configurator** — ponto central (`CoreConfigurator`) onde o Consumer_Developer pluga uma vez no Consumer_App e o End_User altera tema, fonte, cor de fundo e layout em tempo de execução.
4. **End_User_Personalization** — preferências do End_User com clamps de segurança (Font_Scale, Background_Color, Theme_Mode, Layout_Mode) que evitam configurações capazes de quebrar a UI.
5. **Responsive_System** — Breakpoints derivados da largura lógica da tela e Responsive_Widgets que se adaptam automaticamente ao Breakpoint atual.
6. **Component_Library** — Generic_Components base (Card, List, Carousel, Grid, AppShell) com Component_Variants e Slots para composição.
7. **Layout_System** — Layout_Presets opinionados que seguem padrões modernos de UX/UI mobile e Custom_Layout livre via builders, ambos respeitando Breakpoints e Design_Tokens.

O UI Core System NÃO cobre integração com backend, gerenciamento de estado de domínio, identidade visual de marca específica de cliente, nem CI/CD ou publicação no `pub.dev` (já cobertos pelo spec `flutter-cicd-deploy`).

## Glossary

- **Library**: Pacote Flutter `core_frontend` cujo código-fonte reside em `core_frontend/lib/`.
- **Consumer_Developer**: Pessoa desenvolvedora que adiciona a Library como dependência em um aplicativo Flutter.
- **Consumer_App**: Aplicativo Flutter que declara a Library como dependência em seu `pubspec.yaml`.
- **End_User**: Pessoa que utiliza o Consumer_App em um dispositivo (celular, tablet, web, desktop).
- **Public_API**: Conjunto de classes, funções e símbolos exportados pelo arquivo `lib/core_frontend.dart`.
- **Semantic_Version**: Versão da Library no formato `X.Y.Z` declarada em `core_frontend/pubspec.yaml`, conforme `https://semver.org`.
- **Flutter_SDK**: Distribuição do Flutter usada para compilar a Library, na versão estável compatível com `environment.sdk: ^3.10.7` declarado em `core_frontend/pubspec.yaml`.
- **Design_Tokens**: Conjunto tipado de tokens de design exposto via `ThemeExtension<CoreDesignTokens>`, contendo Color_Tokens, Typography_Tokens, Spacing_Tokens, Radius_Tokens, Elevation_Tokens, Border_Tokens e Motion_Tokens.
- **Color_Tokens**: Subconjunto de Design_Tokens com os campos `primary`, `onPrimary`, `secondary`, `onSecondary`, `surface`, `onSurface`, `background`, `onBackground`, `error`, `onError`, `success`, `onSuccess`, `warning`, `onWarning`, `outline` e `disabled`.
- **Typography_Tokens**: Subconjunto de Design_Tokens com os campos `displayLarge`, `displayMedium`, `headlineLarge`, `headlineMedium`, `titleLarge`, `titleMedium`, `bodyLarge`, `bodyMedium`, `bodySmall`, `labelLarge` e `labelSmall`, cada um do tipo `TextStyle`.
- **Spacing_Tokens**: Subconjunto de Design_Tokens com os campos `spacingXS` (`4` dp), `spacingS` (`8` dp), `spacingM` (`16` dp), `spacingL` (`24` dp), `spacingXL` (`32` dp) e `spacingXXL` (`48` dp).
- **Radius_Tokens**: Subconjunto de Design_Tokens com os campos `radiusS` (`4` dp), `radiusM` (`8` dp), `radiusL` (`16` dp) e `radiusFull` (valor que produz cantos perfeitamente circulares para uma altura conhecida).
- **Elevation_Tokens**: Subconjunto de Design_Tokens com os campos `elevationNone` (`0`), `elevationLow` (`1`), `elevationMedium` (`3`), `elevationHigh` (`6`) e `elevationOverlay` (`12`), em unidades lógicas de elevação Material.
- **Border_Tokens**: Subconjunto de Design_Tokens com os campos `borderWidthThin` (`1` dp), `borderWidthMedium` (`2` dp) e `borderWidthThick` (`4` dp).
- **Motion_Tokens**: Subconjunto de Design_Tokens com os campos `durationFast` (`150` ms), `durationMedium` (`250` ms), `durationSlow` (`400` ms) e `curveStandard` (`Curves.easeInOut`).
- **Theme_Preset**: Tema pré-pronto enviado pela Library, identificado por um nome único e composto por um conjunto completo de Design_Tokens. A Library SHALL fornecer no mínimo os Theme_Presets `light`, `dark` e `high_contrast`.
- **Custom_Theme**: Design_Tokens construído pelo End_User a partir de um Theme_Preset, com sobrescrita parcial de cores, tipografia, espaçamentos, raios, elevações, bordas ou motion.
- **Theme_Mode**: Modo de seleção do tema entre `system`, `light`, `dark` e `custom`.
- **Theme_Variant**: Variação de um Theme_Preset gerada por sobrescrita parcial dos Color_Tokens, mantendo Typography_Tokens, Spacing_Tokens e Radius_Tokens originais.
- **Background_Color**: Cor selecionada pelo End_User para o campo `background` de Color_Tokens, dentro de um conjunto seguro definido por Background_Color_Palette.
- **Background_Color_Palette**: Conjunto de cores pré-aprovadas pela Library, garantidas para satisfazer os requisitos mínimos de contraste do Requirement 4.
- **Font_Scale**: Multiplicador aplicado a `MediaQuery.textScaler` para escalar tipografia, com valor decimal entre `Font_Scale_Min` (`0.85`) e `Font_Scale_Max` (`1.50`) inclusivos.
- **Font_Family**: Identificador de família tipográfica que o End_User pode escolher dentre as Font_Family_Options fornecidas pela Library.
- **Font_Family_Options**: Conjunto de famílias tipográficas oferecidas pela Library no Configurator, contendo no mínimo `system`, `serif` e `mono`.
- **Breakpoint**: Faixa de largura lógica de tela usada para classificar o dispositivo. A Library define quatro Breakpoints: `Compact` (`< 600` dp), `Medium` (`>= 600` e `< 905` dp), `Expanded` (`>= 905` e `< 1240` dp) e `Large` (`>= 1240` dp), conforme `https://m3.material.io/foundations/layout/applying-layout/window-size-classes`.
- **Responsive_Value**: Estrutura genérica `CoreResponsive<T>` que armazena um valor por Breakpoint e expõe `resolve(BuildContext)` para selecionar o valor do Breakpoint atual.
- **Responsive_Widget**: Widget exposto pela Library que aceita Responsive_Value para um ou mais parâmetros e seleciona, em tempo de build, o valor correspondente ao Breakpoint atual.
- **Generic_Component**: Subconjunto de Responsive_Widgets fornecidos pela Library: `CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid` e `CoreAppShell`.
- **Component_Variant**: Variação visual de um Generic_Component identificada por um nome único (ex.: `CoreCard` aceita as Component_Variants `elevated`, `filled` e `outlined`).
- **Slot**: Região nomeada de um Generic_Component ou Layout_Preset onde o Consumer_Developer pode colocar widgets filhos pelo nome do Slot (ex.: `leading`, `title`, `trailing`, `content`, `actions`).
- **Layout_Mode**: Modo de seleção do layout entre `preset` (Layout_Preset selecionado por nome) e `custom` (Custom_Layout definido pelo End_User).
- **Layout_Preset**: Composição opinionada de Slots fornecida pela Library, identificada por um nome único, que segue um padrão moderno de UX/UI mobile. A Library SHALL fornecer no mínimo os Layout_Presets `classic_feed`, `hero_list`, `dashboard_grid`, `sidebar_content` e `master_detail`.
- **Custom_Layout**: Composição de Slots definida pelo End_User no Configurator ou pelo Consumer_Developer via builder, mapeando cada Slot a um Generic_Component ou widget filho.
- **Layout_Builder_Function**: Função pública `Widget Function(BuildContext context, CoreLayoutContext layout)` aceita por `CoreLayout` quando Layout_Mode é igual a `custom` e o Consumer_Developer deseja construir o layout programaticamente.
- **Configurator**: Widget público da Library, denominado `CoreConfigurator`, que o Consumer_Developer insere uma vez no Consumer_App para que o End_User configure Theme_Mode, Custom_Theme, Background_Color, Font_Scale, Font_Family e Layout_Mode em tempo de execução.
- **Configurator_State**: Conjunto serializável de preferências do End_User contendo Theme_Mode, identificador do Theme_Preset selecionado, Custom_Theme atual (quando aplicável), Background_Color, Font_Scale, Font_Family, Layout_Mode e Layout_Preset ou Custom_Layout.
- **Configurator_Section**: Identificador de uma seção de controles dentro do Configurator. Os Configurator_Sections válidos são `theme`, `colors`, `font`, `layout` e `accessibility`.
- **CoreApp**: Widget público da Library que envolve o Consumer_App, aplica Design_Tokens, Font_Scale, Font_Family e Layout_Mode atuais à árvore descendente e injeta `MaterialApp`.
- **Storage_Adapter**: Interface da Library responsável por ler e gravar o Configurator_State. A Library fornece uma implementação padrão baseada em `shared_preferences`.
- **Default_Configurator_State**: Configurator_State inicial com `Theme_Mode: system`, `Theme_Preset: light`, `Background_Color: surface`, `Font_Scale: 1.00`, `Font_Family: system`, `Layout_Mode: preset` e `Layout_Preset: classic_feed`.
- **Hit_Target**: Área tocável mínima de um controle interativo, expressa em dp.
- **Contrast_Ratio**: Razão de contraste calculada conforme `https://www.w3.org/TR/WCAG21/#dfn-contrast-ratio`.
- **Relative_Luminance**: Luminância relativa calculada conforme `https://www.w3.org/TR/WCAG21/#dfn-relative-luminance`.

## Requirements

### Requirement 1: API Pública e Empacotamento da Library

**User Story:** Como Consumer_Developer, eu quero importar todo o UI Core System a partir de um único arquivo, para que eu acesse os símbolos públicos sem conhecer a estrutura interna de pastas.

#### Acceptance Criteria

1. THE Library SHALL expor um arquivo `lib/core_frontend.dart` que reexporta todos os símbolos da Public_API.
2. THE Public_API SHALL incluir, no mínimo, os símbolos `CoreApp`, `CoreConfigurator`, `CoreDesignTokens`, `CoreThemePreset`, `CoreThemeMode`, `CoreLayout`, `CoreLayoutPreset`, `CoreCustomLayout`, `CoreBreakpoint`, `CoreResponsive`, `CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`, `CoreStorageAdapter` e `CoreConfiguratorState`.
3. THE Library SHALL declarar `environment.sdk: ^3.10.7` em `core_frontend/pubspec.yaml`.
4. THE Library SHALL declarar `environment.flutter` apontando para a versão estável mínima do Flutter_SDK compatível com `environment.sdk: ^3.10.7`.
5. THE Library SHALL versionar sua Public_API conforme Semantic_Version.
6. WHEN a Public_API sofre alteração incompatível com a versão anterior, THE Library SHALL incrementar o componente MAJOR de Semantic_Version.
7. THE Library SHALL declarar suporte explícito para as plataformas `android`, `ios`, `web`, `windows`, `macos` e `linux` em `flutter.plugin.platforms` ou em metadados equivalentes do `pubspec.yaml`.

### Requirement 2: Design_Tokens

**User Story:** Como Consumer_Developer, eu quero acessar uma fonte única e tipada de tokens de design, para que cores, tipografia, espaçamentos e demais propriedades visuais permaneçam consistentes em todo o Consumer_App.

#### Acceptance Criteria

1. THE Library SHALL expor uma classe `CoreDesignTokens` que estende `ThemeExtension<CoreDesignTokens>` e contém os campos Color_Tokens, Typography_Tokens, Spacing_Tokens, Radius_Tokens, Elevation_Tokens, Border_Tokens e Motion_Tokens.
2. THE Library SHALL registrar `CoreDesignTokens` em `ThemeData.extensions` no `MaterialApp` injetado por `CoreApp`.
3. THE Library SHALL expor uma função pública `CoreDesignTokens.of(BuildContext context)` que retorna `Theme.of(context).extension<CoreDesignTokens>()`.
4. IF `CoreDesignTokens.of(BuildContext context)` é chamado em um contexto sem `CoreDesignTokens` registrado, THEN THE Library SHALL lançar `FlutterError` com mensagem identificando o widget ancestral ausente (`CoreApp`).
5. THE Library SHALL prover valores padrão para cada campo de Design_Tokens definidos no Glossary (`spacingXS = 4 dp`, `spacingS = 8 dp`, `spacingM = 16 dp`, `spacingL = 24 dp`, `spacingXL = 32 dp`, `spacingXXL = 48 dp`, `radiusS = 4 dp`, `radiusM = 8 dp`, `radiusL = 16 dp`, `borderWidthThin = 1 dp`, `borderWidthMedium = 2 dp`, `borderWidthThick = 4 dp`, `durationFast = 150 ms`, `durationMedium = 250 ms`, `durationSlow = 400 ms`).
6. THE Library SHALL expor um método `CoreDesignTokens.copyWith` que aceita sobrescritas opcionais para cada campo e retorna uma nova instância imutável de `CoreDesignTokens`.
7. THE Library SHALL declarar `CoreDesignTokens` como `@immutable` e implementar `lerp`, `==` e `hashCode` conforme contrato de `ThemeExtension`.
8. THE Library SHALL ler todas as cores aplicadas a Generic_Components a partir de `CoreDesignTokens.of(context).colors`.
9. THE Library SHALL NOT aceitar valores de cor passados diretamente como parâmetros nos construtores públicos de Generic_Components.

### Requirement 3: Theme_Presets Fixos

**User Story:** Como End_User, eu quero escolher entre temas prontos fornecidos pela Library, para que eu adapte o app à minha preferência sem configurar cada token individualmente.

#### Acceptance Criteria

1. THE Library SHALL fornecer no mínimo três Theme_Presets nomeados `light`, `dark` e `high_contrast`.
2. THE Library SHALL expor uma função pública `CoreThemePreset.byName(String name)` que retorna o Theme_Preset correspondente.
3. IF `CoreThemePreset.byName` é chamada com um nome não registrado, THEN THE Library SHALL lançar `ArgumentError` com mensagem contendo a lista de Theme_Presets disponíveis.
4. THE Theme_Preset `light` SHALL produzir Color_Tokens cuja cor `background` tenha Relative_Luminance maior ou igual a `0.7`.
5. THE Theme_Preset `dark` SHALL produzir Color_Tokens cuja cor `background` tenha Relative_Luminance menor ou igual a `0.2`.
6. THE Theme_Preset `high_contrast` SHALL produzir Color_Tokens cuja Contrast_Ratio entre `background` e `onBackground` seja maior ou igual a `7.0`.
7. WHEN o End_User seleciona um Theme_Preset no Configurator, THE Library SHALL aplicar o Theme_Preset selecionado ao `MaterialApp` injetado por `CoreApp` e recompor a árvore descendente dentro do mesmo frame.
8. THE Library SHALL expor uma função pública `CoreThemePreset.list()` que retorna a lista de identificadores de Theme_Presets disponíveis.

### Requirement 4: Garantias de Contraste em Theme_Presets

**User Story:** Como End_User com necessidades de acessibilidade visual, eu quero que os Theme_Presets fornecidos pela Library tenham contraste suficiente para leitura confortável, para que eu utilize o app sem dificuldades.

#### Acceptance Criteria

1. FOR cada Theme_Preset fornecido pela Library, THE Contrast_Ratio entre `primary` e `onPrimary` em Color_Tokens SHALL ser maior ou igual a `4.5`.
2. FOR cada Theme_Preset fornecido pela Library, THE Contrast_Ratio entre `surface` e `onSurface` em Color_Tokens SHALL ser maior ou igual a `4.5`.
3. FOR cada Theme_Preset fornecido pela Library, THE Contrast_Ratio entre `background` e `onBackground` em Color_Tokens SHALL ser maior ou igual a `4.5`.
4. FOR cada Theme_Preset fornecido pela Library, THE Contrast_Ratio entre `error` e `onError` em Color_Tokens SHALL ser maior ou igual a `4.5`.
5. FOR o Theme_Preset `high_contrast`, THE Contrast_Ratio entre cada par `(color, onColor)` definido em 4.1, 4.2, 4.3 e 4.4 SHALL ser maior ou igual a `7.0`.
6. THE Library SHALL fornecer testes automatizados que verificam os critérios 4.1 a 4.5 para cada Theme_Preset registrado.

### Requirement 5: Custom_Theme

**User Story:** Como End_User, eu quero personalizar cores e tipografia a partir de um Theme_Preset existente, para que eu adapte a aparência do app sem reescrever um tema do zero.

#### Acceptance Criteria

1. THE Library SHALL expor um método `CoreThemePreset.copyWith` que aceita sobrescritas opcionais para cada campo de Color_Tokens, Typography_Tokens, Spacing_Tokens, Radius_Tokens, Elevation_Tokens, Border_Tokens e Motion_Tokens, e retorna um Custom_Theme.
2. WHEN o End_User altera uma cor no Configurator para um campo de Color_Tokens, THE Library SHALL atualizar o Custom_Theme atual com a cor selecionada e recompor a árvore descendente de `CoreApp` dentro do mesmo frame.
3. IF um Custom_Theme produz Contrast_Ratio menor que `4.5` para algum par `(color, onColor)` definido nos critérios 4.1 a 4.4, THEN THE Configurator SHALL exibir um aviso visual identificando o par com contraste insuficiente.
4. IF um Custom_Theme produz Contrast_Ratio menor que `3.0` para algum par `(color, onColor)` definido nos critérios 4.1 a 4.4, THEN THE Library SHALL recusar a aplicação do Custom_Theme, manter os Design_Tokens anteriores e registrar a recusa via `FlutterError.reportError`.
5. WHEN o End_User aciona a ação "redefinir tema" no Configurator, THE Library SHALL descartar o Custom_Theme atual e reaplicar o Theme_Preset previamente selecionado.
6. WHEN o End_User confirma alterações em um Custom_Theme no Configurator, THE Library SHALL persistir o Custom_Theme via Storage_Adapter dentro de até `500` ms a partir da confirmação.

### Requirement 6: Theme_Mode e Acompanhamento do Sistema

**User Story:** Como End_User, eu quero alternar entre tema claro, escuro, automático e personalizado, para que o app respeite minha preferência ou a do sistema operacional.

#### Acceptance Criteria

1. THE Library SHALL expor o Theme_Mode com os valores `system`, `light`, `dark` e `custom`.
2. WHEN Theme_Mode é igual a `system`, THE Library SHALL aplicar o Theme_Preset `light` quando `MediaQuery.platformBrightnessOf(context)` é `Brightness.light` e o Theme_Preset `dark` quando é `Brightness.dark`.
3. WHEN Theme_Mode é igual a `light`, THE Library SHALL aplicar o Theme_Preset `light`.
4. WHEN Theme_Mode é igual a `dark`, THE Library SHALL aplicar o Theme_Preset `dark`.
5. WHEN Theme_Mode é igual a `custom`, THE Library SHALL aplicar o Custom_Theme atual armazenado no Configurator_State.
6. WHEN Theme_Mode é igual a `system` e a `Brightness` da plataforma muda em tempo de execução, THE Library SHALL recompor a árvore descendente de `CoreApp` com o Theme_Preset correspondente à nova `Brightness` no frame seguinte ao recebimento da mudança.
7. WHEN o End_User altera Theme_Mode no Configurator, THE Library SHALL persistir o novo Theme_Mode via Storage_Adapter dentro de até `500` ms a partir da confirmação.

### Requirement 7: Personalização de Background_Color pelo End_User

**User Story:** Como End_User, eu quero escolher a cor de fundo do app dentre opções seguras, para que eu personalize a aparência sem comprometer a legibilidade.

#### Acceptance Criteria

1. THE Library SHALL expor uma Background_Color_Palette com no mínimo `8` cores pré-aprovadas para o Theme_Preset `light` e no mínimo `8` cores pré-aprovadas para o Theme_Preset `dark`.
2. FOR cada cor da Background_Color_Palette do Theme_Preset `light`, THE Contrast_Ratio entre a cor e a cor `onBackground` do Theme_Preset `light` SHALL ser maior ou igual a `4.5`.
3. FOR cada cor da Background_Color_Palette do Theme_Preset `dark`, THE Contrast_Ratio entre a cor e a cor `onBackground` do Theme_Preset `dark` SHALL ser maior ou igual a `4.5`.
4. WHEN o End_User seleciona uma Background_Color no Configurator, THE Library SHALL atualizar o campo `background` de Color_Tokens no Custom_Theme atual e definir Theme_Mode como `custom`.
5. WHEN o End_User seleciona uma Background_Color no Configurator, THE Library SHALL persistir a Background_Color via Storage_Adapter dentro de até `500` ms a partir da confirmação.
6. THE Library SHALL exibir no Configurator apenas as cores da Background_Color_Palette correspondente ao Theme_Preset atualmente selecionado.

### Requirement 8: Personalização de Font_Scale pelo End_User

**User Story:** Como End_User, eu quero ajustar o tamanho da fonte com limites seguros, para que eu leia o conteúdo confortavelmente sem quebrar o layout do app.

#### Acceptance Criteria

1. THE Library SHALL expor um Font_Scale com valor decimal contínuo entre `Font_Scale_Min` igual a `0.85` e `Font_Scale_Max` igual a `1.50`, ambos inclusivos.
2. WHEN o End_User ajusta Font_Scale no Configurator, THE Library SHALL aplicar o novo Font_Scale via `MediaQuery.textScalerOf(context)` em todos os descendentes de `CoreApp`.
3. IF um Font_Scale solicitado é menor que `Font_Scale_Min`, THEN THE Library SHALL aplicar o valor `Font_Scale_Min`.
4. IF um Font_Scale solicitado é maior que `Font_Scale_Max`, THEN THE Library SHALL aplicar o valor `Font_Scale_Max`.
5. WHEN um Generic_Component contém texto e o Font_Scale aplicado faz o texto exceder a largura do componente, THE Library SHALL truncar o texto com reticências (`TextOverflow.ellipsis`) em vez de permitir overflow visual.
6. WHEN o End_User altera Font_Scale no Configurator, THE Library SHALL persistir o novo Font_Scale via Storage_Adapter dentro de até `500` ms a partir da confirmação.
7. THE Configurator SHALL exibir o Font_Scale atual com `2` casas decimais e oferecer um controle deslizante com passos de `0.05`.

### Requirement 9: Personalização de Font_Family pelo End_User

**User Story:** Como End_User, eu quero escolher a família tipográfica do app dentre opções seguras, para que eu adapte a aparência sem instalar fontes externas.

#### Acceptance Criteria

1. THE Library SHALL expor uma Font_Family_Options contendo no mínimo `system`, `serif` e `mono`.
2. WHEN Font_Family é igual a `system`, THE Library SHALL aplicar `null` em `TextStyle.fontFamily` para que o sistema operacional escolha a fonte padrão.
3. WHEN Font_Family é igual a `serif`, THE Library SHALL aplicar uma família com serifa empacotada na Library ou disponível no sistema operacional sem requerer download.
4. WHEN Font_Family é igual a `mono`, THE Library SHALL aplicar uma família monoespaçada empacotada na Library ou disponível no sistema operacional sem requerer download.
5. WHEN o End_User altera Font_Family no Configurator, THE Library SHALL atualizar Typography_Tokens em Design_Tokens substituindo `TextStyle.fontFamily` em todos os campos de Typography_Tokens.
6. WHEN o End_User altera Font_Family no Configurator, THE Library SHALL persistir o novo Font_Family via Storage_Adapter dentro de até `500` ms a partir da confirmação.

### Requirement 10: Detecção de Breakpoints

**User Story:** Como Consumer_Developer, eu quero que a Library classifique automaticamente a largura da tela em um Breakpoint, para que eu forneça configurações distintas por tamanho de tela sem ler `MediaQuery` manualmente.

#### Acceptance Criteria

1. THE Library SHALL expor uma função pública `CoreBreakpoint.of(BuildContext context)` que retorna o Breakpoint atual com base na largura lógica obtida de `MediaQuery.sizeOf(context).width`.
2. WHEN a largura lógica é menor que `600` dp, THE Library SHALL classificar o Breakpoint como `Compact`.
3. WHEN a largura lógica é maior ou igual a `600` dp e menor que `905` dp, THE Library SHALL classificar o Breakpoint como `Medium`.
4. WHEN a largura lógica é maior ou igual a `905` dp e menor que `1240` dp, THE Library SHALL classificar o Breakpoint como `Expanded`.
5. WHEN a largura lógica é maior ou igual a `1240` dp, THE Library SHALL classificar o Breakpoint como `Large`.
6. WHEN a largura lógica da janela do Consumer_App muda em tempo de execução cruzando uma fronteira de Breakpoint, THE Library SHALL recompor os Responsive_Widgets descendentes com a configuração do novo Breakpoint dentro do mesmo frame em que `MediaQuery` é atualizado.
7. THE Library SHALL expor um enum público `CoreBreakpoint` com os valores `compact`, `medium`, `expanded` e `large`.

### Requirement 11: Responsive_Value

**User Story:** Como Consumer_Developer, eu quero declarar valores distintos por Breakpoint em uma única estrutura, para que eu evite escrever lógica condicional por tamanho de tela em cada widget.

#### Acceptance Criteria

1. THE Library SHALL expor uma classe genérica `CoreResponsive<T>` com construtor que aceita parâmetros nomeados opcionais `compact`, `medium`, `expanded` e `large` e um parâmetro nomeado obrigatório `defaultValue` do tipo `T`.
2. THE Library SHALL expor um método `CoreResponsive<T>.resolve(BuildContext context)` que retorna o valor correspondente ao Breakpoint atual ou `defaultValue` quando o valor para o Breakpoint atual é nulo.
3. WHEN um Responsive_Widget recebe um Responsive_Value como parâmetro, THE Library SHALL invocar `resolve(context)` no momento do `build` para obter o valor aplicado.
4. THE `CoreResponsive<T>` SHALL implementar `==` e `hashCode` baseando-se nos valores armazenados em `compact`, `medium`, `expanded`, `large` e `defaultValue`.
5. THE Library SHALL expor um construtor de fábrica `CoreResponsive.all(T value)` que retorna um `CoreResponsive<T>` com o mesmo valor para todos os Breakpoints.

### Requirement 12: Componentes Genéricos Responsivos

**User Story:** Como Consumer_Developer, eu quero usar componentes genéricos que se adaptam ao Breakpoint atual, para que eu não escreva lógica condicional por tamanho de tela.

#### Acceptance Criteria

1. THE Library SHALL expor `CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid` e `CoreAppShell` como Generic_Components na Public_API.
2. WHEN um Generic_Component é construído sob um Breakpoint `Compact`, THE Library SHALL aplicar padding interno igual a `Spacing_Tokens.spacingS`.
3. WHEN um Generic_Component é construído sob um Breakpoint `Medium`, THE Library SHALL aplicar padding interno igual a `Spacing_Tokens.spacingM`.
4. WHEN um Generic_Component é construído sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL aplicar padding interno igual a `Spacing_Tokens.spacingL`.
5. WHEN `CoreList` é construído sob um Breakpoint `Compact` e seu parâmetro `axis` é igual a `auto`, THE Library SHALL renderizar a lista em uma única coluna no eixo vertical.
6. WHEN `CoreList` é construído sob um Breakpoint `Medium` e seu parâmetro `axis` é igual a `auto`, THE Library SHALL renderizar a lista em duas colunas.
7. WHEN `CoreList` é construído sob um Breakpoint `Expanded` e seu parâmetro `axis` é igual a `auto`, THE Library SHALL renderizar a lista em três colunas.
8. WHEN `CoreList` é construído sob um Breakpoint `Large` e seu parâmetro `axis` é igual a `auto`, THE Library SHALL renderizar a lista em quatro colunas.
9. WHEN `CoreCarousel` é construído sob um Breakpoint `Compact`, THE Library SHALL exibir um item por vez ocupando `100%` da largura disponível.
10. WHEN `CoreCarousel` é construído sob um Breakpoint `Medium`, THE Library SHALL exibir dois itens visíveis simultaneamente.
11. WHEN `CoreCarousel` é construído sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL exibir três itens visíveis simultaneamente.
12. WHEN `CoreGrid` é construído, THE Library SHALL definir o número de colunas conforme o Breakpoint atual: `2` em `Compact`, `4` em `Medium`, `8` em `Expanded` e `12` em `Large`.
13. WHEN `CoreAppShell` é construído sob um Breakpoint `Compact`, THE Library SHALL renderizar a navegação principal como `BottomNavigationBar`.
14. WHEN `CoreAppShell` é construído sob um Breakpoint `Medium`, THE Library SHALL renderizar a navegação principal como `NavigationRail` recolhido (somente ícones).
15. WHEN `CoreAppShell` é construído sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL renderizar a navegação principal como `NavigationDrawer` permanentemente expandido.

### Requirement 13: Component_Variants

**User Story:** Como Consumer_Developer, eu quero escolher variações visuais dos componentes sem alterar suas APIs, para que eu adeque a aparência ao contexto da tela.

#### Acceptance Criteria

1. THE `CoreCard` SHALL aceitar um parâmetro nomeado `variant` do tipo enum `CoreCardVariant` com os valores `elevated`, `filled` e `outlined`.
2. WHEN `CoreCardVariant` é igual a `elevated`, THE Library SHALL aplicar elevação igual a `Elevation_Tokens.elevationLow` e cor de fundo igual a `Color_Tokens.surface`.
3. WHEN `CoreCardVariant` é igual a `filled`, THE Library SHALL aplicar elevação igual a `Elevation_Tokens.elevationNone` e cor de fundo igual a `Color_Tokens.surface`.
4. WHEN `CoreCardVariant` é igual a `outlined`, THE Library SHALL aplicar elevação igual a `Elevation_Tokens.elevationNone`, cor de fundo igual a `Color_Tokens.surface` e borda de largura `Border_Tokens.borderWidthThin` na cor `Color_Tokens.outline`.
5. THE `CoreList` SHALL aceitar um parâmetro nomeado `variant` do tipo enum `CoreListVariant` com os valores `divided`, `cards` e `plain`.
6. WHEN `CoreListVariant` é igual a `divided`, THE Library SHALL inserir um divisor de cor `Color_Tokens.outline` e altura `Border_Tokens.borderWidthThin` entre itens consecutivos.
7. WHEN `CoreListVariant` é igual a `cards`, THE Library SHALL envolver cada item com um `CoreCard` de `CoreCardVariant` igual a `elevated`.
8. WHEN `CoreListVariant` é igual a `plain`, THE Library SHALL renderizar os itens sem divisores nem cartões.
9. THE Library SHALL expor uma Component_Variant padrão para cada Generic_Component que aceita variant.

### Requirement 14: Slots de Composição

**User Story:** Como Consumer_Developer, eu quero compor cada componente usando regiões nomeadas, para que eu insira widgets filhos em posições previsíveis sem subclassificar componentes.

#### Acceptance Criteria

1. THE `CoreCard` SHALL aceitar Slots nomeados `leading`, `title`, `subtitle`, `content`, `trailing` e `actions`.
2. THE `CoreList` SHALL aceitar um Slot nomeado `header` renderizado acima dos itens e um Slot nomeado `footer` renderizado abaixo dos itens.
3. THE `CoreAppShell` SHALL aceitar Slots nomeados `appBar`, `body`, `bottomBar`, `drawer` e `endDrawer`.
4. WHEN um Slot opcional não é fornecido pelo Consumer_Developer, THE Library SHALL omitir a região correspondente do layout sem inserir espaço reservado.
5. THE Library SHALL atribuir `Semantics.label` distinto a cada Slot fornecido para que leitores de tela identifiquem a função da região.

### Requirement 15: Layout_Presets

**User Story:** Como End_User, eu quero escolher entre layouts opinionados prontos, para que o app siga padrões modernos de UX/UI sem que ninguém precise montá-los manualmente.

#### Acceptance Criteria

1. THE Library SHALL fornecer no mínimo cinco Layout_Presets nomeados `classic_feed`, `hero_list`, `dashboard_grid`, `sidebar_content` e `master_detail`.
2. THE Library SHALL expor uma função pública `CoreLayoutPreset.byName(String name)` que retorna o Layout_Preset correspondente.
3. IF `CoreLayoutPreset.byName` é chamada com um nome não registrado, THEN THE Library SHALL lançar `ArgumentError` com mensagem contendo a lista de Layout_Presets disponíveis.
4. THE Layout_Preset `classic_feed` SHALL definir os Slots `header`, `primary` e `footer`.
5. THE Layout_Preset `hero_list` SHALL definir os Slots `header`, `hero`, `primary` e `footer`.
6. THE Layout_Preset `dashboard_grid` SHALL definir os Slots `header`, `primary`, `secondary` e `footer`.
7. THE Layout_Preset `sidebar_content` SHALL definir os Slots `sidebar`, `primary` e `footer`.
8. THE Layout_Preset `master_detail` SHALL definir os Slots `master`, `detail` e `footer`.
9. WHEN um Layout_Preset é renderizado sob um Breakpoint `Compact`, THE Library SHALL empilhar os Slots no eixo vertical na ordem `header`, `hero`, `sidebar`, `master`, `primary`, `secondary`, `detail`, `footer`, omitindo Slots não definidos pelo Layout_Preset.
10. WHEN o Layout_Preset `sidebar_content` é renderizado sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL renderizar `sidebar` à esquerda com largura entre `240` dp e `360` dp e `primary` ocupando o restante da largura disponível.
11. WHEN o Layout_Preset `master_detail` é renderizado sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL renderizar `master` e `detail` lado a lado em proporção `1:2` de largura.
12. WHEN o Layout_Preset `dashboard_grid` é renderizado sob um Breakpoint `Expanded` ou `Large` e os Slots `primary` e `secondary` estão definidos, THE Library SHALL renderizar `primary` e `secondary` lado a lado em proporção `2:1` de largura.
13. THE Library SHALL expor uma função pública `CoreLayoutPreset.list()` que retorna a lista de identificadores de Layout_Presets disponíveis.

### Requirement 16: Custom_Layout via End_User

**User Story:** Como End_User, eu quero compor um layout customizado escolhendo onde cada componente fica, para que o app tenha a aparência que eu preferir.

#### Acceptance Criteria

1. THE Library SHALL expor uma classe `CoreCustomLayout` que representa um Custom_Layout como uma lista ordenada de pares `(Slot, identificador de Generic_Component)`.
2. WHEN Layout_Mode é igual a `custom` e o Custom_Layout atual referencia um identificador de Generic_Component registrado em Public_API, THE Library SHALL renderizar esse Generic_Component no Slot correspondente.
3. IF o Custom_Layout atual referencia um identificador de Generic_Component não registrado em Public_API, THEN THE Library SHALL renderizar um placeholder visível indicando o identificador inválido e SHALL NOT lançar exceção em tempo de build.
4. THE Library SHALL permitir que o End_User adicione, remova e reordene Slots em um Custom_Layout via Configurator.
5. WHEN o End_User confirma alterações em um Custom_Layout no Configurator, THE Library SHALL persistir o Custom_Layout via Storage_Adapter dentro de até `500` ms a partir da confirmação.
6. THE Library SHALL limitar um Custom_Layout a no máximo `12` Slots para evitar layouts excessivamente complexos que comprometam a performance.

### Requirement 17: Custom_Layout via Layout_Builder_Function

**User Story:** Como Consumer_Developer, eu quero construir layouts programaticamente quando os Layout_Presets não atendem ao caso, para que eu mantenha controle total sem abandonar o UI Core System.

#### Acceptance Criteria

1. THE `CoreLayout` SHALL aceitar um parâmetro nomeado opcional `builder` do tipo Layout_Builder_Function.
2. WHEN `CoreLayout.builder` é fornecido, THE Library SHALL invocar `builder(context, layout)` no `build` e usar o widget retornado como conteúdo principal do layout.
3. THE Layout_Builder_Function SHALL receber um `CoreLayoutContext` contendo o Breakpoint atual, os Design_Tokens atuais e os Slots disponíveis.
4. IF tanto `CoreLayout.preset` quanto `CoreLayout.builder` são fornecidos simultaneamente, THEN THE Library SHALL lançar `AssertionError` em tempo de construção com mensagem identificando o conflito.
5. WHEN `CoreLayout.builder` retorna `null` ou um widget de tamanho zero, THE Library SHALL renderizar um placeholder visível em modo debug e um widget vazio em modo release.

### Requirement 18: Configurator

**User Story:** Como Consumer_Developer, eu quero inserir um único `CoreConfigurator` no Consumer_App, para que o End_User configure tema, fonte, cor de fundo e layout em tempo de execução sem que eu precise montar uma tela de configurações.

#### Acceptance Criteria

1. THE Library SHALL expor `CoreConfigurator` como widget público com construtor `const CoreConfigurator({Key? key, List<CoreConfiguratorSection>? sections})`.
2. WHEN `CoreConfigurator` é montado dentro de uma subárvore de `CoreApp`, THE Library SHALL exibir controles para alterar Theme_Mode, Theme_Preset, Custom_Theme, Background_Color, Font_Scale, Font_Family e Layout_Mode.
3. WHEN o End_User altera qualquer campo do Configurator_State no `CoreConfigurator`, THE Library SHALL atualizar o Configurator_State em memória e persisti-lo via Storage_Adapter dentro de até `500` ms a partir da confirmação.
4. IF `CoreConfigurator` é montado fora de uma subárvore de `CoreApp`, THEN THE Library SHALL lançar `FlutterError` na primeira chamada de `build` com mensagem identificando o widget ancestral ausente.
5. THE `CoreConfigurator` SHALL aceitar um parâmetro nomeado `sections` do tipo `List<CoreConfiguratorSection>` que controla quais Configurator_Sections são exibidos.
6. WHEN `CoreConfigurator.sections` é omitido ou nulo, THE Library SHALL exibir todos os Configurator_Sections (`theme`, `colors`, `font`, `layout` e `accessibility`).
7. THE `CoreConfigurator` SHALL renderizar uma ação "redefinir tudo" que reaplica o Default_Configurator_State quando acionada pelo End_User.

### Requirement 19: Storage_Adapter

**User Story:** Como Consumer_Developer, eu quero substituir a forma como o Configurator_State é persistido, para que o app possa salvar preferências em backends como armazenamento seguro, nuvem ou banco local.

#### Acceptance Criteria

1. THE Library SHALL expor uma classe abstrata `CoreStorageAdapter` com os métodos `Future<Map<String, Object?>> read()` e `Future<void> write(Map<String, Object?> state)`.
2. THE Library SHALL fornecer uma implementação padrão `CoreSharedPreferencesStorageAdapter` que persiste o Configurator_State usando o pacote `shared_preferences`.
3. WHEN `CoreApp` é construído sem um Storage_Adapter explícito, THE Library SHALL usar `CoreSharedPreferencesStorageAdapter` como Storage_Adapter padrão.
4. WHEN o Storage_Adapter é fornecido explicitamente para `CoreApp`, THE Library SHALL usar a instância fornecida em vez do Storage_Adapter padrão.
5. IF `CoreStorageAdapter.read` lança uma exceção, THEN THE Library SHALL inicializar o Configurator_State com Default_Configurator_State e registrar a exceção via `FlutterError.reportError`.
6. IF `CoreStorageAdapter.write` lança uma exceção, THEN THE Library SHALL manter o Configurator_State em memória, registrar a exceção via `FlutterError.reportError` e não interromper a renderização da árvore.
7. THE Configurator_State SHALL conter exclusivamente valores serializáveis em JSON (`String`, `num`, `bool`, `null`, `List` e `Map<String, Object?>` desses tipos).

### Requirement 20: Round-Trip de Configurator_State

**User Story:** Como Consumer_Developer, eu quero garantir que o Configurator_State possa ser serializado e desserializado sem perda, para que as preferências do End_User sobrevivam a reinicializações do app.

#### Acceptance Criteria

1. THE Library SHALL expor as funções `Map<String, Object?> coreSerializeConfiguratorState(CoreConfiguratorState state)` e `CoreConfiguratorState coreDeserializeConfiguratorState(Map<String, Object?> json)`.
2. FOR todo Configurator_State `s` produzido pela Library a partir de Default_Configurator_State e operações públicas do Configurator, THE expressão `coreDeserializeConfiguratorState(coreSerializeConfiguratorState(s))` SHALL retornar um Configurator_State estruturalmente igual a `s` segundo `operator ==` definido em `CoreConfiguratorState`.
3. IF `coreDeserializeConfiguratorState` recebe um `Map` cujo conteúdo não corresponde ao formato produzido por `coreSerializeConfiguratorState`, THEN THE Library SHALL lançar `FormatException` com mensagem identificando o campo inválido.
4. WHEN a Library lê um Configurator_State persistido por uma versão anterior cujo Semantic_Version `MAJOR` é igual ao atual, THE Library SHALL aceitar o Configurator_State, completando campos ausentes com valores de Default_Configurator_State.
5. IF a Library lê um Configurator_State persistido por uma versão cujo Semantic_Version `MAJOR` é diferente do atual, THEN THE Library SHALL descartar o Configurator_State persistido, inicializar o Configurator_State com Default_Configurator_State e registrar a ocorrência via `FlutterError.reportError`.

### Requirement 21: Limites de Segurança e Clamps

**User Story:** Como Consumer_Developer, eu quero garantir que personalizações do End_User não quebrem a UI, para que o Consumer_App permaneça utilizável mesmo com configurações extremas.

#### Acceptance Criteria

1. WHEN o Configurator_State recebe Font_Scale fora do intervalo `[Font_Scale_Min, Font_Scale_Max]`, THE Library SHALL aplicar clamp para o limite mais próximo antes de propagar o valor.
2. WHEN o Configurator_State recebe Background_Color fora da Background_Color_Palette do Theme_Preset atual, THE Library SHALL substituir a Background_Color pela cor `background` padrão do Theme_Preset atual.
3. WHEN o Configurator_State recebe um identificador de Theme_Preset não registrado, THE Library SHALL substituí-lo pelo identificador `light` e registrar a ocorrência via `FlutterError.reportError`.
4. WHEN o Configurator_State recebe um identificador de Layout_Preset não registrado, THE Library SHALL substituí-lo pelo identificador `classic_feed` e registrar a ocorrência via `FlutterError.reportError`.
5. WHEN o Configurator_State recebe um identificador de Font_Family fora de Font_Family_Options, THE Library SHALL substituí-lo pelo identificador `system` e registrar a ocorrência via `FlutterError.reportError`.
6. WHEN um Custom_Layout no Configurator_State excede `12` Slots, THE Library SHALL truncar o Custom_Layout para os primeiros `12` Slots e registrar a ocorrência via `FlutterError.reportError`.

### Requirement 22: Acessibilidade de Componentes

**User Story:** Como End_User com necessidades de acessibilidade, eu quero que os componentes da Library tenham contraste mínimo, áreas tocáveis adequadas e rótulos semânticos, para que eu use o app com leitores de tela e em condições de baixa luminosidade.

#### Acceptance Criteria

1. THE Library SHALL declarar atributos `Semantics` para `CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid` e `CoreAppShell` que descrevam a função do componente.
2. THE Library SHALL aceitar um parâmetro nomeado `semanticLabel` opcional em todos os Generic_Components que contenham conteúdo textual primário, e SHALL usá-lo como `Semantics.label` quando fornecido.
3. THE Contrast_Ratio entre o texto principal e seu plano de fundo em qualquer Theme_Preset fornecido pela Library SHALL ser maior ou igual a `4.5`.
4. WHEN um controle interativo dos Generic_Components recebe foco de teclado, THE Library SHALL renderizar um indicador de foco visível com Contrast_Ratio de pelo menos `3.0` em relação ao plano de fundo.
5. WHEN um Generic_Component renderiza um Hit_Target interativo, THE Library SHALL garantir que o Hit_Target tenha pelo menos `48` dp por `48` dp.
6. THE Library SHALL aceitar um parâmetro nomeado `excludeSemantics` em Generic_Components decorativos, permitindo ao Consumer_Developer remover o nó semântico quando o componente for puramente decorativo.

### Requirement 23: Direção de Texto

**User Story:** Como End_User de idiomas RTL, eu quero que os componentes respeitem a direção do texto, para que o app seja utilizável em árabe ou hebraico.

#### Acceptance Criteria

1. WHEN `Directionality.of(context)` é igual a `TextDirection.rtl`, THE Library SHALL espelhar o eixo horizontal de `CoreList` quando renderizada em colunas e de `CoreCarousel`.
2. WHEN `Directionality.of(context)` é igual a `TextDirection.rtl`, THE Library SHALL renderizar `CoreAppShell` com a navegação principal alinhada à direita nos Breakpoints `Medium`, `Expanded` e `Large`.
3. WHEN `Directionality.of(context)` é igual a `TextDirection.rtl` e o Layout_Preset `sidebar_content` é renderizado sob um Breakpoint `Expanded` ou `Large`, THE Library SHALL renderizar o Slot `sidebar` à direita.
4. THE Library SHALL usar `EdgeInsetsDirectional` em todos os paddings e margens internos de Generic_Components.

### Requirement 24: Internacionalização do Configurator

**User Story:** Como End_User, eu quero ler o Configurator no idioma do meu dispositivo, para que eu compreenda os controles de configuração.

#### Acceptance Criteria

1. THE Library SHALL fornecer textos do Configurator em pelo menos dois idiomas: `en` (inglês) e `pt_BR` (português do Brasil).
2. WHEN `Localizations.localeOf(context)` resolve para um idioma fornecido pela Library, THE Library SHALL exibir os textos do Configurator no idioma correspondente.
3. WHEN `Localizations.localeOf(context)` resolve para um idioma não fornecido pela Library, THE Library SHALL exibir os textos do Configurator em `en`.
4. THE Library SHALL expor um delegado `CoreLocalizationsDelegate` registrável em `MaterialApp.localizationsDelegates`.
5. WHEN `CoreApp` é construído sem `localizationsDelegates` explícitos, THE Library SHALL incluir `CoreLocalizationsDelegate` automaticamente nos `localizationsDelegates` do `MaterialApp` injetado.

### Requirement 25: Determinismo da Renderização

**User Story:** Como Consumer_Developer, eu quero que componentes da Library produzam a mesma saída para os mesmos parâmetros e estado, para que o comportamento seja previsível e testável.

#### Acceptance Criteria

1. FOR um mesmo `BuildContext` com mesmo Breakpoint, mesmos Design_Tokens, mesmo Font_Scale e mesmos parâmetros de construção, um Generic_Component SHALL produzir a mesma árvore de widgets em invocações sucessivas de `build`.
2. THE Library SHALL NOT depender de `DateTime.now`, `Random` sem semente fixa nem de identidade de objeto (`identityHashCode`) na lógica que determina aparência ou layout de Generic_Components.
3. THE Library SHALL declarar todos os tipos de Design_Tokens como `@immutable`.

### Requirement 26: Limites de Escopo do UI Core System

**User Story:** Como mantenedor da Library, eu quero limitar explicitamente o escopo da Public_API à camada de apresentação, para que a Library permaneça leve e independente de soluções de domínio.

#### Acceptance Criteria

1. THE Library SHALL NOT incluir clientes HTTP, código de acesso a rede ou clientes de banco de dados.
2. THE Library SHALL NOT incluir gerenciadores de estado de domínio (como Bloc, Riverpod ou Provider) como dependências obrigatórias em `dependencies` de `pubspec.yaml`.
3. THE Library SHALL NOT incluir identidade visual de marca específica de cliente nos Theme_Presets fornecidos por padrão.
4. THE Public_API SHALL NOT expor símbolos relacionados a CI/CD, publicação no `pub.dev` ou hospedagem do Example_App, conforme já cobertos pelo spec `flutter-cicd-deploy`.
5. THE Library SHALL NOT incluir lógica de navegação entre rotas além do que já é oferecido por `MaterialApp`.

### Requirement 27: Documentação Pública

**User Story:** Como Consumer_Developer, eu quero documentação clara para cada símbolo público, para que eu utilize a Library sem ler o código-fonte.

#### Acceptance Criteria

1. THE Library SHALL fornecer comentários de documentação Dart (`///`) para cada símbolo público da Public_API.
2. THE Library SHALL fornecer no diretório `core_frontend/example/` um Example_App executável que demonstre `CoreApp`, `CoreConfigurator`, cada Generic_Component listado no Requirement 12 critério 1, cada Theme_Preset listado no Requirement 3 critério 1 e cada Layout_Preset listado no Requirement 15 critério 1.
3. THE Library SHALL incluir em `core_frontend/README.md` uma seção "Quick Start" com um exemplo Dart compilável de no máximo `30` linhas que importa `package:core_frontend/core_frontend.dart`, instancia `CoreApp` e demonstra um Generic_Component.
4. THE Library SHALL incluir em `core_frontend/README.md` uma tabela mapeando cada Breakpoint ao intervalo de largura definido no Requirement 10.
5. THE Library SHALL incluir em `core_frontend/README.md` uma tabela listando os identificadores de Theme_Preset, Layout_Preset, Configurator_Section e Component_Variant fornecidos pela Library.
