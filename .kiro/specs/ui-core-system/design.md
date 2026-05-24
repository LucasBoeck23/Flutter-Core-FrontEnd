# Design Document

## Overview

O **UI Core System** é a camada de apresentação da Library Flutter `core_frontend`. Ela é exposta como pacote Flutter publicável a partir da raiz `core_frontend/lib/core_frontend.dart` e organizada em sete pilares interdependentes que cooperam para entregar uma experiência consistente, responsiva, acessível e personalizável:

1. **Design_Tokens** — fonte única e tipada de tokens (`CoreDesignTokens` como `ThemeExtension`).
2. **Theme_System** — Theme_Presets fixos (`light`, `dark`, `high_contrast`), Theme_Mode (`system | light | dark | custom`) e Custom_Theme derivado por `copyWith`.
3. **Configurator** — `CoreConfigurator` que pluga uma vez no Consumer_App e expõe controles de personalização ao End_User em tempo de execução.
4. **End_User_Personalization** — Font_Scale, Font_Family, Background_Color e Layout_Mode com clamps de segurança que impedem configurações capazes de quebrar a UI.
5. **Responsive_System** — Breakpoints Material 3 derivados de `MediaQuery.sizeOf` e `CoreResponsive<T>` para declarar valores por Breakpoint.
6. **Component_Library** — Generic_Components (`CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`) com Component_Variants e Slots.
7. **Layout_System** — Layout_Presets opinionados e Custom_Layout livre (via Configurator ou via `Layout_Builder_Function`).

A Library é projetada como uma fina camada sobre `MaterialApp` que injeta `ThemeData.extensions`, propaga `MediaQuery.textScaler`, lê/grava o `CoreConfiguratorState` por meio de um `CoreStorageAdapter` plugável e garante propriedades universais de contraste, clamping e round-trip de serialização.

### Princípios de Design

- **Token-driven**: cores, tipografia, espaçamentos, raios, elevações, bordas e motion vivem em `CoreDesignTokens`. Nenhum Generic_Component aceita cores cruas em construtores públicos (Requirement 2.9).
- **Plug-and-play**: o Consumer_Developer envolve seu app com `CoreApp` e, opcionalmente, monta um `CoreConfigurator` em qualquer subárvore. Tudo o mais é convenção e defaults seguros.
- **Defesa em profundidade do End_User**: toda entrada do End_User passa por clamps (Requirement 21) antes de afetar a árvore de widgets.
- **Material 3 alinhado**: Breakpoints (Requirement 10), padding por Breakpoint (Requirement 12) e navegação adaptativa (`BottomNavigationBar` → `NavigationRail` → `NavigationDrawer`) seguem as Window Size Classes oficiais.
- **Determinismo**: nenhuma dependência em `DateTime.now`, `Random` sem semente ou `identityHashCode` na lógica de aparência (Requirement 25).
- **Imutabilidade**: todos os modelos de tokens são `@immutable` e implementam `==`, `hashCode`, `copyWith` e (quando necessário) `lerp`.

### Pesquisa e Referências

- **Material 3 Window Size Classes** — fronteiras `600 / 905 / 1240` dp para `Compact / Medium / Expanded / Large` (`https://m3.material.io/foundations/layout/applying-layout/window-size-classes`).
- **WCAG 2.1** — Contrast_Ratio mínimo `4.5:1` para texto normal e `7:1` para AAA; Relative_Luminance via fórmula `(0.2126·R + 0.7152·G + 0.0722·B)` com canais linearizados (`https://www.w3.org/TR/WCAG21/#dfn-contrast-ratio`, `https://www.w3.org/TR/WCAG21/#dfn-relative-luminance`).
- **Flutter `ThemeExtension`** — mecanismo idiomático para tokens custom via `ThemeData.extensions`, com contrato `lerp/copyWith/==/hashCode` (`https://api.flutter.dev/flutter/material/ThemeExtension-class.html`).
- **`shared_preferences`** — backend de persistência leve e cross-platform usado pela implementação default do `CoreStorageAdapter` (`https://pub.dev/packages/shared_preferences`).
- **Property-based testing em Dart** — `glados` (`https://pub.dev/packages/glados`) provê `Generator<T>`, shrinking e integração com `package:test`, sendo a escolha de PBT para esta Library.

## Architecture

### Visão de Alto Nível

```mermaid
flowchart TB
    subgraph PublicAPI["lib/core_frontend.dart (Public_API)"]
        CoreApp
        CoreConfigurator
        CoreLayout
        CoreCard
        CoreList
        CoreCarousel
        CoreGrid
        CoreAppShell
        CoreDesignTokens
        CoreThemePreset
        CoreThemeMode
        CoreLayoutPreset
        CoreCustomLayout
        CoreBreakpoint
        CoreResponsive
        CoreStorageAdapter
        CoreConfiguratorState
    end

    subgraph Pillars["Pilares Internos (lib/src/)"]
        DT["Design_Tokens"]
        TS["Theme_System"]
        CFG["Configurator"]
        EUP["End_User_Personalization"]
        RS["Responsive_System"]
        CL["Component_Library"]
        LS["Layout_System"]
        ST["Storage"]
    end

    PublicAPI --> Pillars
    CoreApp --> TS
    CoreApp --> DT
    CoreApp --> CFG
    CoreApp --> ST
    CoreConfigurator --> CFG
    CoreConfigurator --> EUP
    CL --> RS
    CL --> DT
    LS --> RS
    LS --> CL
    TS --> DT
    EUP --> TS
    EUP --> DT
    CFG --> EUP
    CFG --> TS
    CFG --> LS
    CFG --> ST
```

### Estrutura de Diretórios

```
core_frontend/
  lib/
    core_frontend.dart                # Public_API (apenas reexports)
    src/
      app/
        core_app.dart                 # CoreApp (root widget)
        core_inherited_state.dart     # InheritedNotifier para Configurator_State
      design_tokens/
        core_design_tokens.dart       # CoreDesignTokens (ThemeExtension)
        color_tokens.dart
        typography_tokens.dart
        spacing_tokens.dart
        radius_tokens.dart
        elevation_tokens.dart
        border_tokens.dart
        motion_tokens.dart
      theme/
        core_theme_preset.dart        # CoreThemePreset + registry
        presets/
          light_preset.dart
          dark_preset.dart
          high_contrast_preset.dart
        core_theme_mode.dart
        contrast.dart                 # Relative_Luminance + Contrast_Ratio
      personalization/
        font_scale.dart               # Clamp Font_Scale
        font_family.dart              # Font_Family_Options
        background_palette.dart       # Background_Color_Palette por preset
      responsive/
        core_breakpoint.dart          # CoreBreakpoint enum + of(context)
        core_responsive.dart          # CoreResponsive<T>
      components/
        core_card.dart
        core_list.dart
        core_carousel.dart
        core_grid.dart
        core_app_shell.dart
        slots.dart                    # Slot helpers + Semantics
      layout/
        core_layout.dart              # CoreLayout (entrada única)
        core_layout_preset.dart       # CoreLayoutPreset + registry
        presets/
          classic_feed.dart
          hero_list.dart
          dashboard_grid.dart
          sidebar_content.dart
          master_detail.dart
        core_custom_layout.dart       # CoreCustomLayout (lista de slots)
      configurator/
        core_configurator.dart        # CoreConfigurator widget
        core_configurator_state.dart  # Modelo serializável
        core_configurator_section.dart
        sections/
          theme_section.dart
          colors_section.dart
          font_section.dart
          layout_section.dart
          accessibility_section.dart
        l10n/
          core_localizations.dart
          core_localizations_en.dart
          core_localizations_pt_br.dart
      storage/
        core_storage_adapter.dart     # interface abstrata
        core_shared_preferences_storage_adapter.dart
        configurator_state_codec.dart # serialize/deserialize
      util/
        clamps.dart                   # clamps centralizados
  example/
    lib/main.dart                     # Example_App
  test/
    ...
  pubspec.yaml
  README.md
```

### Fluxo de Dados em Runtime

```mermaid
sequenceDiagram
    participant App as Consumer_App
    participant CoreApp
    participant Storage as CoreStorageAdapter
    participant State as CoreConfiguratorState
    participant Theme as Theme_Resolver
    participant Tree as Subárvore
    participant User as End_User
    participant Cfg as CoreConfigurator

    App->>CoreApp: build()
    CoreApp->>Storage: read()
    Storage-->>CoreApp: Map<String,Object?>
    CoreApp->>State: deserialize + clamps
    State-->>CoreApp: CoreConfiguratorState válido
    CoreApp->>Theme: resolve(state, platformBrightness)
    Theme-->>CoreApp: ThemeData + CoreDesignTokens
    CoreApp->>Tree: MaterialApp(themeExtensions=[tokens], textScaler=fontScale)
    User->>Cfg: altera Font_Scale / Theme_Mode / ...
    Cfg->>State: update + clamps
    State-->>CoreApp: notifyListeners()
    CoreApp->>Tree: rebuild no mesmo frame
    Cfg->>Storage: write(serialize(state)) (debounce <= 500 ms)
```

### Decisões Arquiteturais

- **`InheritedNotifier<CoreConfiguratorStateController>`** propaga o estado vivo para a subárvore. `CoreConfigurator` lê o controller via `of(context)` e dispara `notifyListeners` ao alterar campos. A propagação de mudanças no mesmo frame é exigida por 3.7, 5.2, 6.6, 10.6.
- **Theme_Resolver puro**: a função `resolveTheme(state, platformBrightness) -> (ThemeData, CoreDesignTokens)` é uma função pura testável isoladamente (input: estado + brilho da plataforma; output: tokens já validados). Isso permite testes de propriedade sem montar uma árvore Flutter.
- **Storage_Adapter desacoplado**: a Library não depende de `shared_preferences` no caminho público; apenas a implementação default `CoreSharedPreferencesStorageAdapter` o faz, satisfazendo Requirement 26.2 sem perder a praticidade.
- **Camada de clamps central** (`util/clamps.dart`): toda entrada que cruza a fronteira `Map<String,Object?> -> CoreConfiguratorState` ou `Configurator -> State` passa pelo mesmo conjunto de funções `clampFontScale`, `clampBackgroundColor`, `clampThemePreset`, `clampLayoutPreset`, `clampFontFamily`, `clampCustomLayout` (Requirement 21).
- **Versionamento**: o `Map` serializado inclui chave `__schemaMajor` igual ao `MAJOR` da `Semantic_Version` corrente. Versões diferentes são descartadas (Requirement 20.5).
- **Responsividade sem `LayoutBuilder` global**: a resolução de Breakpoint é feita por `MediaQuery.sizeOf(context)` no `build` de cada Responsive_Widget, evitando rebuilds desnecessários e mantendo determinismo.

## Components and Interfaces

### Public_API (`lib/core_frontend.dart`)

```dart
// Reexports apenas — sem código novo aqui.
export 'src/app/core_app.dart' show CoreApp;
export 'src/configurator/core_configurator.dart'
    show CoreConfigurator, CoreConfiguratorSection;
export 'src/configurator/core_configurator_state.dart'
    show
        CoreConfiguratorState,
        coreSerializeConfiguratorState,
        coreDeserializeConfiguratorState;
export 'src/design_tokens/core_design_tokens.dart' show CoreDesignTokens;
export 'src/theme/core_theme_preset.dart' show CoreThemePreset;
export 'src/theme/core_theme_mode.dart' show CoreThemeMode;
export 'src/layout/core_layout.dart' show CoreLayout, CoreLayoutContext;
export 'src/layout/core_layout_preset.dart' show CoreLayoutPreset;
export 'src/layout/core_custom_layout.dart' show CoreCustomLayout, CoreSlot;
export 'src/responsive/core_breakpoint.dart' show CoreBreakpoint;
export 'src/responsive/core_responsive.dart' show CoreResponsive;
export 'src/components/core_card.dart' show CoreCard, CoreCardVariant;
export 'src/components/core_list.dart' show CoreList, CoreListVariant;
export 'src/components/core_carousel.dart' show CoreCarousel;
export 'src/components/core_grid.dart' show CoreGrid;
export 'src/components/core_app_shell.dart' show CoreAppShell;
export 'src/storage/core_storage_adapter.dart'
    show CoreStorageAdapter, CoreSharedPreferencesStorageAdapter;
export 'src/configurator/l10n/core_localizations.dart'
    show CoreLocalizationsDelegate;
```

### `CoreApp`

```dart
class CoreApp extends StatefulWidget {
  const CoreApp({
    super.key,
    required this.home,
    this.storage,                    // default: CoreSharedPreferencesStorageAdapter
    this.initialState,               // default: Default_Configurator_State
    this.localizationsDelegates,
    this.supportedLocales,
    this.builder,                    // wrap MaterialApp custom
  });

  final Widget home;
  final CoreStorageAdapter? storage;
  final CoreConfiguratorState? initialState;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale>? supportedLocales;
  final TransitionBuilder? builder;
}
```

Responsabilidades:
- Carregar estado persistido via `storage.read()` no `initState` (assíncrono; placeholder durante o load).
- Injetar `MaterialApp` com `ThemeData(extensions: [CoreDesignTokens])` e `MediaQuery(textScaler: fontScale)`.
- Auto-incluir `CoreLocalizationsDelegate` quando `localizationsDelegates` não é fornecido (Requirement 24.5).
- Escutar mudanças de `MediaQuery.platformBrightnessOf` para atualizar Theme_Mode `system` no frame seguinte (Requirement 6.6).

### `CoreDesignTokens`

```dart
@immutable
class CoreDesignTokens extends ThemeExtension<CoreDesignTokens> {
  const CoreDesignTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radius,
    required this.elevation,
    required this.border,
    required this.motion,
  });

  final ColorTokens colors;
  final TypographyTokens typography;
  final SpacingTokens spacing;
  final RadiusTokens radius;
  final ElevationTokens elevation;
  final BorderTokens border;
  final MotionTokens motion;

  static CoreDesignTokens of(BuildContext context) {
    final tokens = Theme.of(context).extension<CoreDesignTokens>();
    if (tokens == null) {
      throw FlutterError(
        'CoreDesignTokens.of() called from a context that does not contain '
        'a CoreApp ancestor. Wrap your app with CoreApp.',
      );
    }
    return tokens;
  }

  @override
  CoreDesignTokens copyWith({ /* todos os subconjuntos opcionais */ });

  @override
  CoreDesignTokens lerp(ThemeExtension<CoreDesignTokens>? other, double t);

  @override
  bool operator ==(Object other) => /* deep equality */;

  @override
  int get hashCode => /* deep hash */;
}
```

Subtipos `ColorTokens`, `TypographyTokens`, `SpacingTokens`, `RadiusTokens`, `ElevationTokens`, `BorderTokens`, `MotionTokens` são também `@immutable` com `copyWith`, `==` e `hashCode`. Defaults exatamente conforme glossário (e.g., `spacingM = 16`, `durationFast = 150 ms`).

### `CoreThemePreset`

```dart
class CoreThemePreset {
  final String name;
  final CoreDesignTokens tokens;

  static CoreThemePreset byName(String name);  // ArgumentError se ausente
  static List<String> list();                  // ['light','dark','high_contrast', ...]
  static void register(CoreThemePreset preset); // extensão futura

  CoreDesignTokens copyWith({ /* todos os subconjuntos */ });
}
```

Theme_Presets registrados no boot da Library: `light`, `dark`, `high_contrast`. As paletas concretas são escolhidas para satisfazer Requirements 3.4–3.6 e 4.1–4.5 e validadas por testes de contraste (ver Testing Strategy).

### `CoreThemeMode`

```dart
enum CoreThemeMode { system, light, dark, custom }
```

Resolução em `Theme_Resolver`:
- `system` → `light` se `Brightness.light`, `dark` se `Brightness.dark`.
- `light` / `dark` → preset homônimo.
- `custom` → `state.customTheme ?? state.activePreset.tokens` aplicando overrides.

### `CoreBreakpoint` e `CoreResponsive<T>`

```dart
enum CoreBreakpoint { compact, medium, expanded, large }

extension CoreBreakpointX on CoreBreakpoint {
  static CoreBreakpoint of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 600) return CoreBreakpoint.compact;
    if (w < 905) return CoreBreakpoint.medium;
    if (w < 1240) return CoreBreakpoint.expanded;
    return CoreBreakpoint.large;
  }
}

@immutable
class CoreResponsive<T> {
  const CoreResponsive({
    this.compact,
    this.medium,
    this.expanded,
    this.large,
    required this.defaultValue,
  });

  factory CoreResponsive.all(T value) =>
      CoreResponsive<T>(defaultValue: value);

  final T? compact;
  final T? medium;
  final T? expanded;
  final T? large;
  final T defaultValue;

  T resolve(BuildContext context) {
    switch (CoreBreakpointX.of(context)) {
      case CoreBreakpoint.compact:  return compact  ?? defaultValue;
      case CoreBreakpoint.medium:   return medium   ?? defaultValue;
      case CoreBreakpoint.expanded: return expanded ?? defaultValue;
      case CoreBreakpoint.large:    return large    ?? defaultValue;
    }
  }
}
```

### Generic_Components

| Componente      | Variants enum                              | Slots                                                  | Resposta a Breakpoint                                  |
|-----------------|--------------------------------------------|--------------------------------------------------------|--------------------------------------------------------|
| `CoreCard`      | `CoreCardVariant{elevated, filled, outlined}` (default `elevated`) | `leading, title, subtitle, content, trailing, actions` | padding S/M/L/L                                        |
| `CoreList`      | `CoreListVariant{divided, cards, plain}` (default `divided`)       | `header, footer`                                       | colunas 1/2/3/4 quando `axis == auto`                   |
| `CoreCarousel`  | —                                          | —                                                      | itens visíveis 1/2/3/3                                 |
| `CoreGrid`      | —                                          | —                                                      | colunas 2/4/8/12                                       |
| `CoreAppShell`  | —                                          | `appBar, body, bottomBar, drawer, endDrawer`           | `BottomNavigationBar` / `NavigationRail` recolhido / `NavigationDrawer` permanente |

Todos os Generic_Components:
- Leem cores via `CoreDesignTokens.of(context).colors` (Requirement 2.8) e **não** aceitam cores como parâmetros (Requirement 2.9).
- Aplicam `EdgeInsetsDirectional` em paddings/margens (Requirement 23.4).
- Truncam texto com `TextOverflow.ellipsis` quando o Font_Scale extrapola a largura (Requirement 8.5).
- Garantem Hit_Target ≥ 48 dp em controles interativos (Requirement 22.5).
- Aceitam `semanticLabel` opcional e `excludeSemantics` opcional (Requirements 22.2, 22.6).

### Layout_System

```dart
class CoreLayout extends StatelessWidget {
  const CoreLayout({
    super.key,
    this.preset,
    this.customLayout,
    this.builder,                  // Layout_Builder_Function
    required this.slots,
  })  : assert(
          (preset != null) ^ (customLayout != null) ^ (builder != null),
          'Exactly one of preset/customLayout/builder must be provided.',
        );

  final CoreLayoutPreset? preset;
  final CoreCustomLayout? customLayout;
  final Widget Function(BuildContext, CoreLayoutContext)? builder;
  final Map<String, Widget> slots;
}

class CoreLayoutContext {
  final CoreBreakpoint breakpoint;
  final CoreDesignTokens tokens;
  final Map<String, Widget> slots;
}
```

`CoreLayoutPreset` é uma classe selada com cinco instâncias registradas (`classic_feed`, `hero_list`, `dashboard_grid`, `sidebar_content`, `master_detail`). Cada uma define:
- A lista canônica de Slots (Requirements 15.4–15.8).
- A função `render(CoreLayoutContext)` que monta o layout em função do Breakpoint (Requirements 15.9–15.12 e 23.3).

`CoreCustomLayout` é uma lista ordenada de pares `(Slot, identificadorDeComponente)`, validada por clamps (Requirements 16.3, 16.6, 21.6).

### Configurator

```dart
enum CoreConfiguratorSection { theme, colors, font, layout, accessibility }

class CoreConfigurator extends StatelessWidget {
  const CoreConfigurator({super.key, this.sections});
  final List<CoreConfiguratorSection>? sections;
}
```

Internamente o `CoreConfigurator`:
- Lê o controller via `CoreApp.of(context)` (`FlutterError` se ausente — Requirement 18.4).
- Renderiza as seções em `sections ?? CoreConfiguratorSection.values`.
- Para cada interação, chama métodos do controller (`setThemeMode`, `setBackgroundColor`, `setFontScale`, ...) que aplicam clamps e disparam `notifyListeners`.
- Debounce de `500 ms` antes de gravar via `storage.write()` (Requirements 5.6, 6.7, 7.5, 8.6, 9.6, 16.5, 18.3).
- Slider de Font_Scale com passo `0.05` e exibição com `2` casas decimais (Requirement 8.7).
- Aviso visual de contraste insuficiente (`< 4.5`) e bloqueio (`< 3.0`) ao editar Custom_Theme (Requirements 5.3, 5.4).
- Botão "redefinir tema" (Requirement 5.5) e "redefinir tudo" (Requirement 18.7).

### `CoreStorageAdapter`

```dart
abstract class CoreStorageAdapter {
  Future<Map<String, Object?>> read();
  Future<void> write(Map<String, Object?> state);
}

class CoreSharedPreferencesStorageAdapter implements CoreStorageAdapter {
  /* persiste como JSON em uma chave única 'core_frontend.configurator_state' */
}
```

Falhas em `read()` retornam ao Default_Configurator_State e são reportadas via `FlutterError.reportError` (Requirement 19.5). Falhas em `write()` mantêm o estado em memória e também reportam (Requirement 19.6).

### `CoreLocalizationsDelegate`

Delegado idiomático de `LocalizationsDelegate<CoreLocalizations>` com suporte mínimo a `en` e `pt_BR` (Requirement 24).

## Data Models

### `CoreConfiguratorState`

```dart
@immutable
class CoreConfiguratorState {
  const CoreConfiguratorState({
    required this.themeMode,
    required this.themePresetName,
    this.customTheme,                 // CoreDesignTokens? quando themeMode == custom
    required this.backgroundColor,    // Color (sempre dentro da palette do preset atual)
    required this.fontScale,          // double em [0.85, 1.50]
    required this.fontFamily,         // 'system' | 'serif' | 'mono' | ...
    required this.layoutMode,         // 'preset' | 'custom'
    required this.layoutPresetName,
    this.customLayout,                // CoreCustomLayout? quando layoutMode == custom
  });

  final CoreThemeMode themeMode;
  final String themePresetName;
  final CoreDesignTokens? customTheme;
  final Color backgroundColor;
  final double fontScale;
  final String fontFamily;
  final String layoutMode;
  final String layoutPresetName;
  final CoreCustomLayout? customLayout;

  static const CoreConfiguratorState defaults = CoreConfiguratorState(
    themeMode: CoreThemeMode.system,
    themePresetName: 'light',
    customTheme: null,
    backgroundColor: /* surface do preset light */,
    fontScale: 1.00,
    fontFamily: 'system',
    layoutMode: 'preset',
    layoutPresetName: 'classic_feed',
    customLayout: null,
  );

  CoreConfiguratorState copyWith({...});
  bool operator ==(Object other) => /* deep equality */;
  int get hashCode => /* deep hash */;
}
```

### Schema de Serialização JSON

Função pública `coreSerializeConfiguratorState`:

```json
{
  "__schemaMajor": 0,
  "themeMode": "system",
  "themePresetName": "light",
  "customTheme": null,
  "backgroundColor": "#FFFFFFFF",
  "fontScale": 1.00,
  "fontFamily": "system",
  "layoutMode": "preset",
  "layoutPresetName": "classic_feed",
  "customLayout": null
}
```

- Cores são `String` no formato `#AARRGGBB` (8 hex chars com prefixo `#`).
- `customTheme`, quando presente, é um `Map<String, Object?>` com sub-mapas `colors`, `typography`, `spacing`, `radius`, `elevation`, `border`, `motion` — apenas campos divergentes do preset base são gravados.
- `customLayout`, quando presente, é um `List<Map<String, Object?>>` de até `12` itens `{"slot": "...", "componentId": "..."}`.
- `__schemaMajor` é igual ao `MAJOR` da `Semantic_Version` corrente.

`coreDeserializeConfiguratorState`:
- Aplica clamps centralizados ao montar o `CoreConfiguratorState` (Requirement 21).
- Lança `FormatException` quando tipos não correspondem ao schema (Requirement 20.3).
- Aceita campos ausentes preenchendo com `defaults` quando `__schemaMajor` é igual ao corrente (Requirement 20.4).
- Descarta o estado e reporta via `FlutterError.reportError` quando `__schemaMajor` diverge (Requirement 20.5).

### Background_Color_Palette

Estrutura interna:

```dart
class BackgroundPalette {
  static const Map<String, List<Color>> byPreset = {
    'light': [/* 8+ cores com Contrast_Ratio >= 4.5 vs onBackground do light */],
    'dark':  [/* 8+ cores com Contrast_Ratio >= 4.5 vs onBackground do dark */],
    'high_contrast': [/* opcional; herda da palette dark/light */],
  };

  static bool isAllowed(String presetName, Color color);
  static Color defaultFor(String presetName); // usado como fallback no clamp
}
```

### Font_Family_Options

```dart
abstract class FontFamilyOptions {
  static const List<String> all = ['system', 'serif', 'mono'];
  static String? resolveFontFamily(String key); // null para 'system'
}
```

### `CoreCustomLayout` e `CoreSlot`

```dart
@immutable
class CoreSlot {
  const CoreSlot({required this.name, required this.componentId});
  final String name;          // 'header', 'primary', 'sidebar', etc.
  final String componentId;   // 'CoreCard', 'CoreList', 'CoreGrid', ...
}

@immutable
class CoreCustomLayout {
  const CoreCustomLayout(this.slots);
  final List<CoreSlot> slots; // tamanho <= 12 após clamp
}
```

### Tabela de Resolução por Breakpoint

| Componente          | Compact         | Medium                | Expanded           | Large              |
|---------------------|-----------------|-----------------------|--------------------|--------------------|
| Padding interno     | `spacingS` (8)  | `spacingM` (16)       | `spacingL` (24)    | `spacingL` (24)    |
| `CoreList` colunas  | 1               | 2                     | 3                  | 4                  |
| `CoreCarousel`      | 1 item / 100%   | 2 itens               | 3 itens            | 3 itens            |
| `CoreGrid` colunas  | 2               | 4                     | 8                  | 12                 |
| `CoreAppShell` nav  | `BottomNavBar`  | `NavigationRail` (icons-only) | `NavigationDrawer` permanente | `NavigationDrawer` permanente |



## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

After classifying every acceptance criterion (see prework) and reflecting on redundancy, the following properties capture the correctness contract of the UI Core System. Each property is universally quantified, testable, and traces back to one or more requirements. Criteria classified as SMOKE/EXAMPLE/INTEGRATION are covered by tests described in the Testing Strategy section but are not listed here.

### Property 1: Theme_Preset contrast guarantees

*For any* registered Theme_Preset `p` and any pair `(color, onColor)` in `{(primary,onPrimary), (surface,onSurface), (background,onBackground), (error,onError)}`, the Contrast_Ratio computed per WCAG 2.1 between `p.colors.color` and `p.colors.onColor` is `>= 4.5`; additionally, when `p.name == 'high_contrast'`, the same ratio is `>= 7.0`.

**Validates: Requirements 4.1, 4.2, 4.3, 4.4, 4.5, 22.3**

### Property 2: Background_Color_Palette readability

*For any* preset name `p` in `{'light','dark'}` and any color `c` in `BackgroundPalette.byPreset[p]`, the Contrast_Ratio between `c` and `p.colors.onBackground` is `>= 4.5`.

**Validates: Requirements 7.2, 7.3**

### Property 3: Font_Scale clamp is total, in-range, and idempotent

*For any* `double x` in `ℝ ∪ {NaN, +∞, -∞}`, `clampFontScale(x)` returns a value in `[0.85, 1.50]`, equals `x` when `x ∈ [0.85, 1.50]`, and is idempotent: `clampFontScale(clampFontScale(x)) == clampFontScale(x)`.

**Validates: Requirements 8.1, 8.3, 8.4, 21.1**

### Property 4: Breakpoint resolution follows the Material 3 table

*For any* non-negative width `w`, `breakpointFromWidth(w)` returns `compact` iff `w < 600`, `medium` iff `600 <= w < 905`, `expanded` iff `905 <= w < 1240`, and `large` iff `w >= 1240`.

**Validates: Requirements 10.1, 10.2, 10.3, 10.4, 10.5, 10.7**

### Property 5: Same-frame propagation of state changes

*For any* state transition triggered by `setThemeMode`, `setThemePreset`, `setCustomThemeColor`, change of `MediaQuery.platformBrightnessOf`, or change of `MediaQuery.sizeOf` width crossing a Breakpoint boundary, after a single `tester.pump()` (no `pumpAndSettle`), the resolved `CoreDesignTokens.of(context)` and the resolved `CoreBreakpointX.of(context)` reflect the new values.

**Validates: Requirements 3.7, 5.2, 6.6, 10.6**

### Property 6: Theme_Mode resolution

*For any* `CoreConfiguratorState s` and any `Brightness b`, `resolveTheme(s, b).tokens` equals: `light.tokens` when `s.themeMode == light`; `dark.tokens` when `s.themeMode == dark`; `light.tokens` when `s.themeMode == system && b == Brightness.light`; `dark.tokens` when `s.themeMode == system && b == Brightness.dark`; `s.customTheme ?? CoreThemePreset.byName(s.themePresetName).tokens` when `s.themeMode == custom`.

**Validates: Requirements 6.2, 6.3, 6.4, 6.5**

### Property 7: Font_Family resolution covers every Typography_Tokens field

*For any* `TypographyTokens t` and any `family` in `Font_Family_Options`, after `applyFontFamily(t, family)`, every `TextStyle` field of the resulting `TypographyTokens` has `fontFamily == FontFamilyOptions.resolveFontFamily(family)`; in particular, `family == 'system'` yields `null` for all fields.

**Validates: Requirements 9.2, 9.3, 9.4, 9.5**

### Property 8: `CoreResponsive<T>` resolution

*For any* `CoreResponsive<T> r` and any `CoreBreakpoint b`, `r.resolve(context_with_breakpoint(b))` equals `r.<b>` when `r.<b> != null`, and equals `r.defaultValue` otherwise. In particular, for any `T value`, `CoreResponsive.all(value).resolve(_) == value` for every breakpoint.

**Validates: Requirements 11.2, 11.5**

### Property 9: Generic_Component breakpoint resolution table

*For any* Generic_Component construction and any `CoreBreakpoint b`, the rendered widget tree exhibits exactly the resolution documented in the Data Models breakpoint table: padding (`spacingS`/`spacingM`/`spacingL`/`spacingL`), `CoreList` columns (1/2/3/4 when `axis == auto`), `CoreCarousel` visible items (1/2/3/3), `CoreGrid` columns (2/4/8/12), and `CoreAppShell` navigation widget (`BottomNavigationBar` / `NavigationRail` icons-only / `NavigationDrawer` permanent / `NavigationDrawer` permanent).

**Validates: Requirements 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8, 12.9, 12.10, 12.11, 12.12, 12.13, 12.14, 12.15**

### Property 10: Variant resolution

*For any* Generic_Component that accepts a variant and any `variant` value of its enum, the rendered effective elevation, background color, and border combination match the variant's documented mapping; when no variant is provided, the documented default applies.

**Validates: Requirements 13.2, 13.3, 13.4, 13.6, 13.7, 13.8, 13.9**

### Property 11: Slot omission

*For any* Generic_Component or Layout_Preset and any subset `S` of its declared slots provided by the Consumer_Developer, the rendered widget tree contains a child for each slot in `S` and contains no reserved/empty space for slots not in `S`.

**Validates: Requirements 4.4**

### Property 12: Distinct slot semantics

*For any* Generic_Component or Layout_Preset and any non-empty subset `S` of provided slots, the `Semantics.label` values attached to the slots in `S` are pairwise distinct.

**Validates: Requirements 4.5**

### Property 13: Compact stacking order for Layout_Presets

*For any* `Layout_Preset p` and any subset `S` of slots provided, when rendered under `CoreBreakpoint.compact`, the slots appear in the vertical order obtained by intersecting the canonical sequence `[header, hero, sidebar, master, primary, secondary, detail, footer]` with `S`.

**Validates: Requirements 5.9**

### Property 14: Layout_Preset proportions in Expanded/Large

*For any* breakpoint `b` in `{expanded, large}` and any width `w` consistent with `b`:
- `sidebar_content` renders `sidebar` with measured width in `[240, 360]` dp on the leading edge and `primary` filling the remainder.
- `master_detail` renders `master` and `detail` side-by-side with `width(master) / width(detail) ≈ 1/2`.
- `dashboard_grid` (when both `primary` and `secondary` are provided) renders them side-by-side with `width(primary) / width(secondary) ≈ 2/1`.

**Validates: Requirements 15.10, 15.11, 15.12**

### Property 15: Custom_Layout rendering

*For any* `CoreCustomLayout l` whose every `componentId` is a registered Generic_Component, every slot in `l` renders the corresponding component. *For any* `CoreCustomLayout l` containing at least one unregistered `componentId`, the build does not throw and a visible placeholder is rendered for each invalid slot identifying the offending id.

**Validates: Requirements 16.2, 16.3**

### Property 16: Custom_Layout size clamp

*For any* `CoreCustomLayout l` with `n` slots, `clampCustomLayout(l).slots.length == min(n, 12)`, the kept slots are the first `12` of `l`, and `FlutterError.reportError` is called exactly once when `n > 12` and not called when `n <= 12`.

**Validates: Requirements 16.6, 21.6**

### Property 17: Registry clamps for unknown identifiers

*For any* `(kind, value)` where `kind ∈ {themePreset, layoutPreset, fontFamily}` and `value` is not a registered identifier for that kind, the corresponding clamp returns the documented fallback (`'light'` / `'classic_feed'` / `'system'`) and calls `FlutterError.reportError` exactly once.

**Validates: Requirements 21.3, 21.4, 21.5**

### Property 18: Background_Color clamp

*For any* `state` and any `Color c` such that `c ∉ BackgroundPalette.byPreset[state.themePresetName]`, `clampBackgroundColor(state, c)` returns `BackgroundPalette.defaultFor(state.themePresetName)`.

**Validates: Requirements 1.2**

### Property 19: Persistence debounce

*For any* sequence of Configurator edits ending with a confirmation event, after advancing a `FakeAsync` clock by `500` ms, exactly one `CoreStorageAdapter.write` call has been made with a payload equal to `coreSerializeConfiguratorState(currentState)`.

**Validates: Requirements 5.6, 6.7, 7.5, 8.6, 9.6, 16.5, 18.3**

### Property 20: Configurator_State serialization round-trip

*For any* `CoreConfiguratorState s` reachable from `CoreConfiguratorState.defaults` by a finite sequence of public Configurator operations, `coreDeserializeConfiguratorState(coreSerializeConfiguratorState(s)) == s`.

**Validates: Requirements 0.2**

### Property 21: Malformed serialized state

*For any* JSON map `m` produced by mutating exactly one field of a valid serialization to a value of an unexpected type, `coreDeserializeConfiguratorState(m)` throws a `FormatException` whose message contains the name of the mutated field.

**Validates: Requirements 0.3**

### Property 22: Backward-compatible field omission

*For any* `CoreConfiguratorState s` and any subset `F` of its serialized fields (excluding `__schemaMajor`), let `m = serialize(s) \ F`. Then `coreDeserializeConfiguratorState(m)` returns a state equal to `s` with each field in `F` replaced by its `Default_Configurator_State` value.

**Validates: Requirements 0.4**

### Property 23: Schema-major mismatch

*For any* JSON map `m` whose `__schemaMajor` differs from the current Library `MAJOR`, `coreDeserializeConfiguratorState(m)` returns `CoreConfiguratorState.defaults` and `FlutterError.reportError` is called exactly once.

**Validates: Requirements 0.5**

### Property 24: Storage failure resilience

*For any* exception thrown by `CoreStorageAdapter.read()` or `CoreStorageAdapter.write()`, the Library does not propagate the exception to the widget tree, calls `FlutterError.reportError` exactly once, and: on `read` failure, the resulting state equals `CoreConfiguratorState.defaults`; on `write` failure, the in-memory state equals the state prior to the failed write.

**Validates: Requirements 19.5, 19.6**

### Property 25: JSON serializability of Configurator_State

*For any* reachable `CoreConfiguratorState s`, every leaf value in `coreSerializeConfiguratorState(s)` has a runtime type in `{String, num, bool, Null}`, and every container has a runtime type in `{List<Object?>, Map<String, Object?>}`.

**Validates: Requirements 9.7**

### Property 26: Focus indicator contrast

*For any* active background color `b` drawn from `BackgroundPalette` ∪ `Theme_Preset` colors used as `surface`/`background`, the focus indicator color used by Generic_Components has Contrast_Ratio with `b` `>= 3.0`.

**Validates: Requirements 2.4**

### Property 27: Hit_Target size

*For any* Generic_Component with at least one interactive control and any `CoreBreakpoint b`, every interactive widget in the rendered tree has effective size `>= 48 dp x 48 dp`.

**Validates: Requirements 2.5**

### Property 28: `excludeSemantics`

*For any* Generic_Component construction with `excludeSemantics: true`, the rendered subtree contains no `Semantics` node introduced by the Library for that component.

**Validates: Requirements 2.6**

### Property 29: RTL mirroring

*For any* Generic_Component whose layout has horizontal direction (`CoreList` in column mode, `CoreCarousel`, `CoreAppShell` in `medium`/`expanded`/`large`, and the `sidebar_content` Layout_Preset in `expanded`/`large`), rendering under `Directionality(textDirection: TextDirection.rtl)` produces the mirror image (along the vertical axis) of the same input rendered under `TextDirection.ltr`, and all paddings/margins use `EdgeInsetsDirectional`.

**Validates: Requirements 23.1, 23.2, 23.3, 23.4**

### Property 30: Determinism of build

*For any* `CoreConfiguratorState s` and Generic_Component construction parameters `p`, two successive `tester.pump()` calls with no external mutation produce structurally equal element subtrees (same widget types in the same positions with equal `==` payloads).

**Validates: Requirements 5.1**

### Property 31: Custom_Theme low-contrast rejection

*For any* `Custom_Theme c` such that some pair `(color, onColor)` in `{(primary,onPrimary), (surface,onSurface), (background,onBackground), (error,onError)}` has Contrast_Ratio `< 3.0`, attempting to apply `c` leaves the active `CoreDesignTokens` unchanged and triggers exactly one `FlutterError.reportError` call.

**Validates: Requirements .4**

### Property 32: Custom_Theme low-contrast warning

*For any* `Custom_Theme c` whose minimum pair Contrast_Ratio is in `[3.0, 4.5)`, the Configurator displays a visible warning widget that mentions every offending pair.

**Validates: Requirements .3**

### Property 33: Reset-theme round-trip

*For any* `CoreConfiguratorState s` with `customTheme != null`, after the Configurator's "redefinir tema" action, the resulting `CoreDesignTokens` equal `CoreThemePreset.byName(s.themePresetName).tokens`.

**Validates: Requirements .5**

### Property 34: Reset-all round-trip

*For any* `CoreConfiguratorState s`, after the Configurator's "redefinir tudo" action, the resulting state equals `CoreConfiguratorState.defaults`.

**Validates: Requirements 8.7**

### Property 35: Localization resolution

*For any* `Locale l` such that the Library provides resources for `l.languageCode` (currently `en` and `pt_BR`), the Configurator strings rendered under `Localizations(locale: l)` equal the Library's resource map for `l`. For any other locale, the strings equal the `en` resource map.

**Validates: Requirements 24.2, 24.3**

### Property 36: Equality and hash contract for immutable types

*For any* two instances `a`, `b` of `CoreDesignTokens`, `ColorTokens`, `TypographyTokens`, `SpacingTokens`, `RadiusTokens`, `ElevationTokens`, `BorderTokens`, `MotionTokens`, `CoreResponsive<T>`, `CoreSlot`, `CoreCustomLayout`, or `CoreConfiguratorState`: `a == b` implies `a.hashCode == b.hashCode`; `a == a` always; `a == b` iff `b == a`. For `CoreDesignTokens t` and any `t' = t.lerp(t, x)` with `x ∈ [0,1]`, `t' == t`.

**Validates: Requirements 2.7, 11.4**

### Property 37: `copyWith` partial override

*For any* `CoreDesignTokens t` and any partial override `o` over its fields, `t.copyWith(o)` is a new instance whose fields equal `o.field ?? t.field` for every field, and `t.copyWith() == t`.

**Validates: Requirements .6**

### Property 38: Tokens-of-context propagation

*For any* `CoreDesignTokens t` injected via `CoreApp(initialState: ..., ...)`, every Generic_Component built in the descendant subtree resolves its colors from `CoreDesignTokens.of(context)` whose value is `==` to `t`.

**Validates: Requirements 2.3, 2.8**

### Property 39: Configurator section subset

*For any* subset `S` of `CoreConfiguratorSection`, `CoreConfigurator(sections: S.toList())` renders exactly the section sub-trees in `S` and no others.

**Validates: Requirements 8.5**

### Property 40: Layout_Builder_Function invocation

*For any* `CoreLayout(builder: f, slots: m)`, the rendered tree contains the widget returned by `f(context, layoutCtx)` exactly once, and the captured `layoutCtx.breakpoint`, `layoutCtx.tokens`, and `layoutCtx.slots` equal the current breakpoint, `CoreDesignTokens.of(context)`, and `m` respectively.

**Validates: Requirements 17.2, 17.3**

## Error Handling

### Categorias de Falha e Estratégias

| Categoria                                  | Estratégia                                                                                                                              | Requisitos                       |
|--------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------|----------------------------------|
| Ancestral ausente (`CoreApp`/`CoreDesignTokens`) | Lança `FlutterError` com mensagem identificando o widget ancestral ausente.                                                              | 2.4, 18.4                        |
| Identificador não registrado em registry público (`byName`) | Lança `ArgumentError` com mensagem contendo a lista de identificadores disponíveis.                                                      | 3.3, 15.3                        |
| Identificador não registrado em estado persistido | Aplica clamp central (`clamp*`), substitui pelo fallback documentado e chama `FlutterError.reportError` exatamente uma vez.              | 21.2, 21.3, 21.4, 21.5, 21.6     |
| Custom_Theme com contraste insuficiente (`< 3.0`) | Recusa a aplicação, preserva os Design_Tokens anteriores, chama `FlutterError.reportError` (sem propagar exceção).                       | 5.4                              |
| Custom_Theme com contraste limítrofe (`[3.0, 4.5)`) | Aplica, mas exibe aviso visual no Configurator identificando os pares problemáticos.                                                     | 5.3                              |
| Falha em `CoreStorageAdapter.read`         | Inicializa com `Default_Configurator_State`, chama `FlutterError.reportError`, segue o build normalmente.                                | 19.5                             |
| Falha em `CoreStorageAdapter.write`        | Mantém estado em memória, chama `FlutterError.reportError`, **não** interrompe a renderização nem dispara rebuild loop.                  | 19.6                             |
| `Map` malformado em `coreDeserializeConfiguratorState` | Lança `FormatException` com mensagem identificando o campo inválido (caminho separado por ponto, e.g., `customTheme.colors.primary`).    | 20.3                             |
| `__schemaMajor` divergente                  | Descarta o estado persistido, retorna `Default_Configurator_State`, chama `FlutterError.reportError`.                                    | 20.5                             |
| `CoreLayout` com `preset` e `builder` simultâneos | `AssertionError` no construtor com mensagem identificando o conflito.                                                                    | 17.4                             |
| `Layout_Builder_Function` retornando `null`/zero-size | Em modo debug, renderiza placeholder visível identificando o builder; em release, renderiza `SizedBox.shrink()`.                         | 17.5                             |
| `Custom_Layout` referenciando `componentId` inválido | Renderiza placeholder visível identificando o id; **não** lança em build.                                                                | 16.3                             |
| Texto excedendo largura sob Font_Scale     | Aplica `TextOverflow.ellipsis` no `Text`/`RichText` interno.                                                                             | 8.5                              |

### Princípios

- **Reportar uma única vez**: cada falha clamp/clamp-equivalente registra exatamente um `FlutterError.reportError`. As Property 16, 17 e 24 verificam essa cardinalidade.
- **Falha branda**: nenhuma falha de runtime do `Storage_Adapter`, do `Custom_Theme` ou de identificadores inválidos pode interromper o build de Generic_Components ou propagar exceção para o `Consumer_App`.
- **Falha dura para erros de programação**: ausência de `CoreApp` ancestral (Requirements 2.4, 18.4), uso conflitante de `CoreLayout` (17.4) e nomes desconhecidos em `byName` (3.3, 15.3) lançam erros explícitos para detectar bugs durante desenvolvimento.
- **Mensagens diagnósticas**: toda mensagem identifica o widget/campo/identificador envolvido para reduzir o tempo de depuração.

## Testing Strategy

### Estrutura de Testes

```
core_frontend/test/
  unit/
    design_tokens/
      contrast_test.dart           # WCAG ratio + relative luminance
      core_design_tokens_test.dart # equality, hashCode, copyWith, lerp
    theme/
      preset_registry_test.dart    # byName, list, register, fallback
      theme_resolver_test.dart     # resolveTheme(state, brightness)
    personalization/
      font_scale_clamp_test.dart   # Property 3
      font_family_apply_test.dart  # Property 7
      background_palette_test.dart # Property 2 + Property 18
    responsive/
      breakpoint_test.dart         # Property 4
      core_responsive_test.dart    # Property 8 + Property 36
    layout/
      custom_layout_clamp_test.dart        # Property 16
      layout_preset_registry_test.dart     # Property 17 (layoutPreset)
    storage/
      configurator_state_codec_test.dart   # Properties 20, 21, 22, 23, 25
      storage_failure_test.dart            # Property 24
    configurator/
      sections_subset_test.dart    # Property 39
      reset_test.dart              # Properties 33, 34
  widget/
    components/
      core_card_test.dart          # Properties 9, 10, 11, 12, 27, 28, 30
      core_list_test.dart          # Properties 9, 10, 11, 27, 29, 30
      core_carousel_test.dart      # Properties 9, 27, 29, 30
      core_grid_test.dart          # Properties 9, 27, 30
      core_app_shell_test.dart     # Properties 9, 11, 12, 27, 29, 30
    layout/
      layout_preset_test.dart      # Properties 13, 14, 29
      layout_builder_test.dart     # Property 40
    configurator/
      contrast_warning_test.dart   # Properties 31, 32
      persistence_debounce_test.dart # Property 19
      same_frame_propagation_test.dart # Property 5
      localization_test.dart       # Property 35
      tokens_of_context_test.dart  # Property 38
  smoke/
    public_api_test.dart            # 1.2 / 12.1 / 13.1 / 14.* / 15.1 etc
    pubspec_constraints_test.dart   # 1.3, 1.4, 1.7, 26.*
    immutability_static_test.dart   # 2.9 / 25.2 / 25.3 (source-grep)
    docs_coverage_test.dart         # 27.*
  integration/
    example_app_smoke_test.dart     # boots example app
```

### Frameworks e Bibliotecas

- **`package:flutter_test`** — base para `WidgetTester`, `pumpWidget`, golden e finder helpers.
- **`package:test`** — para tests puros (clamps, codec, contrast, registries).
- **`package:glados`** — escolha de PBT para Dart. Provê `Generator<T>` componíveis, shrinking automático e a integração `Glados<T>().test(...)`. Garante o requisito de não implementar PBT do zero.
- **`fake_async`** — usado para verificar a Property 19 (debounce ≤ 500 ms) e quaisquer testes envolvendo timers.
- **`mocktail`** ou implementação manual de spies — usado para `CoreStorageAdapter` em testes de Property 24 e Property 19.

### Configuração de Property-Based Testing

- **Iterações mínimas**: 100 por property test (`Glados` default; aumentar para 500 em properties críticas como `Property 4 (breakpoint)`, `Property 20 (round-trip)`, `Property 1 (contrast)`).
- **Tag obrigatória**: cada property test inclui um comentário do tipo:
  ```dart
  // Feature: ui-core-system, Property 4: For any non-negative width w, breakpointFromWidth(w) follows the documented Material 3 table.
  ```
  e usa `Glados<...>().test('Property 4 — Breakpoint resolution table', (input) { ... });` como nome do teste, garantindo rastreabilidade direta para a property no design.
- **Geradores customizados**:
  - `colorGen` (RGBA via `Glados.any` sobre 4 bytes) — usado em Property 1, 2, 18, 26.
  - `widthGen` (`double` em `[0, 5000]`, com casos especiais `0`, `599`, `600`, `904`, `905`, `1239`, `1240`) — Property 4.
  - `fontScaleGen` (`double` em `[-10, 10]` ∪ `{NaN, +∞, -∞}`) — Property 3.
  - `tokensGen` (compõe ColorTokens/TypographyTokens/... cada um com `Glados.any.bind`) — Properties 6, 31, 36, 37.
  - `configuratorStateGen` (gera estados alcançáveis aplicando uma sequência aleatória de operações públicas a partir do default) — Properties 19, 20, 22, 25, 30, 34.
  - `customLayoutGen` com tamanho controlado em `[0, 50]` — Property 16.
- **Contrast oráculo**: `contrastRatio(a, b)` é implementação direta da fórmula WCAG 2.1, validada por exemplos conhecidos antes de ser usada como oráculo nas Properties 1, 2, 26, 31, 32.

### Estratégia para Critérios Não-Property

| Tipo               | Critérios                                                                                                                                                        | Como testar                                                                                                                       |
|--------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| **SMOKE**          | 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 2.1, 2.9, 3.1, 6.1, 8.1, 9.1, 10.7, 11.1, 12.1, 13.1, 13.5, 14.1, 14.2, 14.3, 15.1, 15.4–15.8, 16.1, 17.1, 18.1, 19.1, 19.2, 22.1, 24.1, 24.4, 25.2, 25.3, 26.1–26.5, 27.1–27.5 | Testes únicos em `smoke/`; alguns dependem de parsing de `pubspec.yaml`, source-grep sobre `lib/src/` ou checagem de exports.    |
| **EXAMPLE**        | 2.2, 2.4, 2.5, 3.4, 3.5, 3.6, 17.4, 17.5, 18.6, 19.3, 24.3, 24.5                                                                                                  | Testes Flutter por caso (`testWidgets`); cada um valida um cenário concreto.                                                      |
| **INTEGRATION**    | 27.2 (Example_App boota e demonstra cada componente)                                                                                                              | `flutter test integration_test/` com smoke do Example_App em `example/`. Apenas 1–2 execuções.                                    |

### Cobertura por Property → Test Mapping (resumo)

- **Property 1, 2, 18, 26, 31, 32** → `unit/design_tokens/contrast_test.dart` + `widget/configurator/contrast_warning_test.dart`.
- **Property 3** → `unit/personalization/font_scale_clamp_test.dart`.
- **Property 4** → `unit/responsive/breakpoint_test.dart`.
- **Property 5** → `widget/configurator/same_frame_propagation_test.dart`.
- **Property 6, 7, 36, 37** → `unit/theme/theme_resolver_test.dart` + `unit/personalization/font_family_apply_test.dart` + `unit/design_tokens/core_design_tokens_test.dart`.
- **Property 8** → `unit/responsive/core_responsive_test.dart`.
- **Property 9, 10, 27, 28, 30** → `widget/components/*`.
- **Property 11, 12** → `widget/components/core_card_test.dart` (slots) + `widget/components/core_app_shell_test.dart`.
- **Property 13, 14** → `widget/layout/layout_preset_test.dart`.
- **Property 15, 16** → `widget/layout/layout_preset_test.dart` + `unit/layout/custom_layout_clamp_test.dart`.
- **Property 17** → `unit/theme/preset_registry_test.dart` + `unit/layout/layout_preset_registry_test.dart`.
- **Property 19** → `widget/configurator/persistence_debounce_test.dart` (com `fake_async`).
- **Properties 20, 21, 22, 23, 25** → `unit/storage/configurator_state_codec_test.dart`.
- **Property 24** → `unit/storage/storage_failure_test.dart`.
- **Property 29** → `widget/components/*` rodando cada teste com `Directionality.ltr` e `Directionality.rtl` e comparando.
- **Property 33, 34** → `unit/configurator/reset_test.dart`.
- **Property 35** → `widget/configurator/localization_test.dart`.
- **Property 38** → `widget/configurator/tokens_of_context_test.dart`.
- **Property 39** → `unit/configurator/sections_subset_test.dart`.
- **Property 40** → `widget/layout/layout_builder_test.dart`.

### Critério de Pronto

- Todos os 40 properties têm pelo menos um property test com mínimo de 100 iterações (algumas com 500).
- Todas as criterias SMOKE/EXAMPLE/INTEGRATION têm um teste cobrindo-as.
- O comando `flutter test --coverage` executado em `core_frontend/` passa para todos os arquivos.
- Testes de WCAG (`contrast_test.dart` e a Property 1 sobre todos os Theme_Presets) executam como parte do suite default e bloqueiam merge se algum preset registrado falha o limiar.
