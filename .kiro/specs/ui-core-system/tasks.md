# Implementation Plan: UI Core System

## Overview

Plano de implementação do pacote Flutter `core_frontend` cobrindo os sete pilares do UI Core System (Design_Tokens, Theme_System, Configurator, End_User_Personalization, Responsive_System, Component_Library e Layout_System). A implementação segue uma ordem incremental: utilitários puros e Design_Tokens primeiro, depois Theme_System e personalização, em seguida Responsive_System, Storage/codec, Layout_System e Generic_Components, e por fim `CoreApp`, `CoreConfigurator` e o Example_App. Cada propriedade da seção *Correctness Properties* do design vira uma sub-task de property test, dimensionada com o `glados` e plotada perto do código que valida. Sub-tasks de teste estão marcadas com `*` (opcionais para um MVP rápido).

Convenções:
- Linguagem: Dart 3 / Flutter SDK (canal stable compatível com `environment.sdk: ^3.10.7`).
- Localização do código: `core_frontend/lib/`, `core_frontend/test/`, `core_frontend/example/`.
- Frameworks de teste: `package:test`, `package:flutter_test`, `package:glados`, `package:fake_async`, `package:mocktail`.
- Cada property test deve incluir um comentário no formato `// Feature: ui-core-system, Property N: <enunciado curto>` e nome de teste `Property N — <título>` para rastreabilidade.

## Tasks

- [x] 1. Estrutura do pacote e utilitários base
  - [x] 1.1 Criar a estrutura de diretórios em `core_frontend/lib/src/` conforme o design e ajustar `pubspec.yaml` e `analysis_options.yaml`
    - Criar pastas `app/`, `design_tokens/`, `theme/`, `personalization/`, `responsive/`, `components/`, `layout/`, `configurator/`, `storage/`, `util/` com arquivos placeholder vazios apenas com a declaração do `library`
    - Adicionar dependências `shared_preferences`, `meta`, `flutter_localizations` em `dependencies` e `glados`, `fake_async`, `mocktail`, `flutter_test` em `dev_dependencies`
    - Declarar suporte explícito a `android`, `ios`, `web`, `windows`, `macos`, `linux` em `flutter.plugin.platforms` ou nos metadados equivalentes do `pubspec.yaml`
    - Garantir `environment.sdk: ^3.10.7` e `environment.flutter` na versão estável mínima compatível
    - Habilitar `package:flutter_lints` em `analysis_options.yaml` com regras estritas (`prefer_const_constructors`, `public_member_api_docs`)
    - _Requirements: 1.1, 1.3, 1.4, 1.7, 26.1, 26.2_

  - [x] 1.2 Implementar `lib/src/theme/contrast.dart` com Relative_Luminance e Contrast_Ratio segundo WCAG 2.1
    - Função `double relativeLuminance(Color c)` aplicando linearização sRGB
    - Função `double contrastRatio(Color a, Color b)` retornando `(L1 + 0.05) / (L2 + 0.05)`
    - Tratar canais `0..255` como `int` e converter para `double` no domínio `[0, 1]` antes da fórmula
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 22.3_

  - [ ]* 1.3 Escrever testes unitários de exemplo do util de contraste com pares conhecidos do WCAG
    - Validar `contrastRatio(black, white) == 21.0` (tolerância `1e-9`)
    - Validar `contrastRatio(c, c) == 1.0` para várias cores
    - Validar simetria: `contrastRatio(a, b) == contrastRatio(b, a)`
    - _Requirements: 4.1, 22.3_

- [x] 2. Design_Tokens
  - [x] 2.1 Implementar sub-tipos imutáveis dos Design_Tokens em `lib/src/design_tokens/`
    - Criar `ColorTokens`, `TypographyTokens`, `SpacingTokens`, `RadiusTokens`, `ElevationTokens`, `BorderTokens`, `MotionTokens` como `@immutable` com `const` constructor
    - Implementar `copyWith`, `==`, `hashCode` em cada um
    - Definir defaults conforme glossário (`spacingXS=4`, `spacingS=8`, `spacingM=16`, `spacingL=24`, `spacingXL=32`, `spacingXXL=48`, `radiusS=4`, `radiusM=8`, `radiusL=16`, `borderWidthThin=1`, `borderWidthMedium=2`, `borderWidthThick=4`, `durationFast=150ms`, `durationMedium=250ms`, `durationSlow=400ms`, `curveStandard=Curves.easeInOut`)
    - _Requirements: 2.1, 2.5, 2.7, 25.3_

  - [x] 2.2 Implementar `CoreDesignTokens` em `lib/src/design_tokens/core_design_tokens.dart` como `ThemeExtension<CoreDesignTokens>`
    - Campos `colors`, `typography`, `spacing`, `radius`, `elevation`, `border`, `motion`
    - Implementar `copyWith`, `lerp`, `==` e `hashCode` segundo contrato de `ThemeExtension`
    - Implementar `static CoreDesignTokens of(BuildContext context)` que lança `FlutterError` quando o ancestral `CoreApp` não está presente
    - _Requirements: 2.1, 2.3, 2.4, 2.6, 2.7_

  - [ ]* 2.3 Property test 36 — Contrato de igualdade, hashCode e lerp dos tipos imutáveis
    - **Property 36: Equality and hash contract for immutable types**
    - Para `CoreDesignTokens`, `ColorTokens`, `TypographyTokens`, `SpacingTokens`, `RadiusTokens`, `ElevationTokens`, `BorderTokens`, `MotionTokens`: `a == b ⇒ a.hashCode == b.hashCode`, reflexividade e simetria; `t.lerp(t, x) == t` para `x ∈ [0,1]`
    - **Validates: Requirements 2.7, 11.4**

  - [ ]* 2.4 Property test 37 — `copyWith` com sobrescrita parcial
    - **Property 37: copyWith partial override**
    - Para todo `CoreDesignTokens t` e qualquer override parcial `o`, cada campo do resultado é `o.field ?? t.field`; `t.copyWith() == t`
    - **Validates: Requirements 2.6**

- [x] 3. Theme_System: presets, theme mode e theme resolver
  - [x] 3.1 Implementar Theme_Presets `light`, `dark` e `high_contrast` em `lib/src/theme/presets/`
    - Cada preset gera `CoreDesignTokens` completo com paletas escolhidas para satisfazer os limiares de contraste do Requirement 4
    - `light.background.relativeLuminance >= 0.7`, `dark.background.relativeLuminance <= 0.2`, `high_contrast` com pares `(color, onColor)` ratio `>= 7.0`
    - _Requirements: 3.1, 3.4, 3.5, 3.6, 4.1, 4.2, 4.3, 4.4, 4.5, 22.3_

  - [x] 3.2 Implementar registry `CoreThemePreset` em `lib/src/theme/core_theme_preset.dart`
    - `CoreThemePreset.byName(String name)` lança `ArgumentError` com lista quando ausente
    - `CoreThemePreset.list()` retorna identificadores registrados
    - `CoreThemePreset.register(...)` permite extensão futura
    - `CoreThemePreset.copyWith(...)` produz Custom_Theme a partir do preset base
    - _Requirements: 3.1, 3.2, 3.3, 3.8, 5.1_

  - [x] 3.3 Implementar `CoreThemeMode` em `lib/src/theme/core_theme_mode.dart` e `Theme_Resolver` puro em `lib/src/theme/theme_resolver.dart`
    - `enum CoreThemeMode { system, light, dark, custom }`
    - Função `resolveTheme(CoreConfiguratorState state, Brightness platformBrightness) → (ThemeData, CoreDesignTokens)`
    - Resolver `system` para `light`/`dark` por `Brightness`; `custom` aplica `state.customTheme ?? preset.tokens`
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [ ]* 3.4 Property test 1 — Garantias de contraste dos Theme_Presets registrados
    - **Property 1: Theme_Preset contrast guarantees**
    - Para cada preset registrado e cada par `(primary,onPrimary)`, `(surface,onSurface)`, `(background,onBackground)`, `(error,onError)`: ratio `>= 4.5`; quando `name == 'high_contrast'`, ratio `>= 7.0`
    - 500 iterações via `glados` (gerador de Theme_Presets a partir do registry)
    - **Validates: Requirements 4.1, 4.2, 4.3, 4.4, 4.5, 22.3**

  - [ ]* 3.5 Property test 6 — Resolução de Theme_Mode
    - **Property 6: Theme_Mode resolution**
    - Para todo `CoreConfiguratorState s` e `Brightness b`, `resolveTheme(s, b).tokens` casa com a tabela do design (light/dark/system/custom)
    - **Validates: Requirements 6.2, 6.3, 6.4, 6.5**

- [x] 4. End_User_Personalization e clamps centrais
  - [x] 4.1 Implementar `lib/src/personalization/font_scale.dart` com `Font_Scale_Min = 0.85` e `Font_Scale_Max = 1.50`
    - Função `double clampFontScale(double x)` que trata `NaN`, `+∞`, `-∞` mapeando para `1.0` e clampa demais valores em `[0.85, 1.50]`
    - _Requirements: 8.1, 8.3, 8.4, 21.1_

  - [x] 4.2 Implementar `lib/src/personalization/font_family.dart` com `FontFamilyOptions`
    - `FontFamilyOptions.all = ['system', 'serif', 'mono']`
    - `String? resolveFontFamily(String key)` retornando `null` para `system`, valor concreto para demais
    - Função `TypographyTokens applyFontFamily(TypographyTokens t, String family)` substituindo `fontFamily` em todos os `TextStyle` campos
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [x] 4.3 Implementar `lib/src/personalization/background_palette.dart` com Background_Color_Palette por preset
    - No mínimo 8 cores para `light` e 8 para `dark`, todas com Contrast_Ratio `>= 4.5` vs `onBackground` do preset
    - `BackgroundPalette.isAllowed(presetName, color)` e `BackgroundPalette.defaultFor(presetName)`
    - _Requirements: 7.1, 7.2, 7.3, 7.6_

  - [x] 4.4 Implementar `lib/src/util/clamps.dart` consolidando todos os clamps centrais
    - `clampFontScale`, `clampBackgroundColor(state, color)`, `clampThemePreset(name)`, `clampLayoutPreset(name)`, `clampFontFamily(name)`, `clampCustomLayout(layout)`
    - Cada clamp dispara exatamente um `FlutterError.reportError` quando substitui valor inválido por fallback
    - Fallbacks documentados: `light`, `classic_feed`, `system`, `BackgroundPalette.defaultFor`, primeiros 12 slots
    - _Requirements: 21.1, 21.2, 21.3, 21.4, 21.5, 21.6_

  - [ ]* 4.5 Property test 3 — clamp do Font_Scale é total, idempotente e em range
    - **Property 3: Font_Scale clamp is total, in-range, and idempotent**
    - Para todo `double x` em `ℝ ∪ {NaN, +∞, -∞}`: `clampFontScale(x) ∈ [0.85, 1.50]`, igual a `x` quando já no range, `clampFontScale(clampFontScale(x)) == clampFontScale(x)`
    - **Validates: Requirements 8.1, 8.3, 8.4, 21.1**

  - [ ]* 4.6 Property test 7 — `applyFontFamily` cobre todos os campos de Typography_Tokens
    - **Property 7: Font_Family resolution covers every Typography_Tokens field**
    - Para todo `TypographyTokens t` e `family` em `FontFamilyOptions.all`, todos os `TextStyle` do resultado têm `fontFamily == FontFamilyOptions.resolveFontFamily(family)`
    - **Validates: Requirements 9.2, 9.3, 9.4, 9.5**

  - [ ]* 4.7 Property test 2 — Legibilidade da Background_Color_Palette
    - **Property 2: Background_Color_Palette readability**
    - Para todo preset `p ∈ {light, dark}` e cor `c ∈ BackgroundPalette.byPreset[p]`, `contrastRatio(c, p.colors.onBackground) >= 4.5`
    - **Validates: Requirements 7.2, 7.3**

  - [ ]* 4.8 Property test 18 — clampBackgroundColor para cor fora da palette
    - **Property 18: Background_Color clamp**
    - Para todo `state` e `Color c` com `c ∉ BackgroundPalette.byPreset[state.themePresetName]`, `clampBackgroundColor(state, c) == BackgroundPalette.defaultFor(state.themePresetName)`
    - **Validates: Requirements 21.2**

  - [ ]* 4.9 Property test 17 — Clamps de identificadores desconhecidos para registries (themePreset, fontFamily)
    - **Property 17: Registry clamps for unknown identifiers**
    - Para `kind ∈ {themePreset, fontFamily}` e `value` não registrado, o clamp retorna o fallback documentado (`'light'` / `'system'`) e chama `FlutterError.reportError` exatamente uma vez
    - **Validates: Requirements 21.3, 21.5**

- [x] 5. Responsive_System
  - [x] 5.1 Implementar `lib/src/responsive/core_breakpoint.dart` com `enum CoreBreakpoint` e função `breakpointFromWidth`
    - `CoreBreakpoint.of(BuildContext)` deriva de `MediaQuery.sizeOf(context).width`
    - Função pura `breakpointFromWidth(double w)`: `< 600 → compact`, `< 905 → medium`, `< 1240 → expanded`, demais → `large`
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.7_

  - [x] 5.2 Implementar `lib/src/responsive/core_responsive.dart` com `CoreResponsive<T>`
    - Construtor com parâmetros nomeados opcionais por breakpoint e `defaultValue` obrigatório
    - Construtor de fábrica `CoreResponsive.all(T value)`
    - `T resolve(BuildContext context)` retorna o valor do breakpoint atual ou `defaultValue`
    - `==` e `hashCode` baseados em todos os campos
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

  - [ ]* 5.3 Property test 4 — Resolução de Breakpoint segue a tabela Material 3
    - **Property 4: Breakpoint resolution follows the Material 3 table**
    - Para todo `double w >= 0`: `breakpointFromWidth(w)` retorna `compact` sse `w < 600`, `medium` sse `600 <= w < 905`, `expanded` sse `905 <= w < 1240`, `large` sse `w >= 1240`
    - 500 iterações com casos especiais `0`, `599`, `600`, `904`, `905`, `1239`, `1240`
    - **Validates: Requirements 10.1, 10.2, 10.3, 10.4, 10.5, 10.7**

  - [ ]* 5.4 Property test 8 — Resolução de `CoreResponsive<T>`
    - **Property 8: CoreResponsive<T> resolution**
    - Para todo `CoreResponsive<T> r` e `CoreBreakpoint b`, `r.resolve(_)` retorna `r.<b> ?? r.defaultValue`; `CoreResponsive.all(v).resolve(_) == v` em todo breakpoint
    - **Validates: Requirements 11.2, 11.5**

- [x] 6. Storage, Configurator_State e codec JSON
  - [x] 6.1 Definir `CoreStorageAdapter` em `lib/src/storage/core_storage_adapter.dart` e expor protocolo
    - Métodos `Future<Map<String, Object?>> read()` e `Future<void> write(Map<String, Object?> state)`
    - _Requirements: 19.1, 26.2_

  - [x] 6.2 Implementar `CoreCustomLayout` e `CoreSlot` em `lib/src/layout/core_custom_layout.dart`
    - `@immutable` com `==`, `hashCode`
    - Lista interna respeita o limite máximo de 12 slots após `clampCustomLayout`
    - _Requirements: 16.1, 16.6, 21.6_

  - [x] 6.3 Implementar `CoreConfiguratorState` em `lib/src/configurator/core_configurator_state.dart`
    - Campos `themeMode`, `themePresetName`, `customTheme`, `backgroundColor`, `fontScale`, `fontFamily`, `layoutMode`, `layoutPresetName`, `customLayout`
    - `CoreConfiguratorState.defaults` conforme Default_Configurator_State do glossário
    - `copyWith`, `==`, `hashCode`
    - _Requirements: 18.2, 25.3_

  - [x] 6.4 Implementar codec em `lib/src/storage/configurator_state_codec.dart`
    - `Map<String, Object?> coreSerializeConfiguratorState(CoreConfiguratorState s)` produzindo apenas tipos JSON (`String`, `num`, `bool`, `Null`, `List`, `Map<String, Object?>`)
    - Cores serializadas como `#AARRGGBB`; `customTheme`/`customLayout` como `Map`/`List` aninhados; chave `__schemaMajor` igual ao MAJOR corrente
    - `CoreConfiguratorState coreDeserializeConfiguratorState(Map<String, Object?> json)` aplicando todos os clamps centrais
    - Lança `FormatException` quando tipos não casam; aceita campos ausentes preenchendo com defaults; descarta estado e reporta via `FlutterError.reportError` quando `__schemaMajor` diverge
    - _Requirements: 19.7, 20.1, 20.2, 20.3, 20.4, 20.5, 25.2, 25.3_

  - [x] 6.5 Implementar `CoreSharedPreferencesStorageAdapter` em `lib/src/storage/core_shared_preferences_storage_adapter.dart`
    - Persistir como JSON único na chave `core_frontend.configurator_state`
    - _Requirements: 19.2, 19.3, 19.4_

  - [ ]* 6.6 Property test 16 — Tamanho do Custom_Layout via `clampCustomLayout`
    - **Property 16: Custom_Layout size clamp**
    - Para `CoreCustomLayout l` com `n` slots: `clampCustomLayout(l).slots.length == min(n, 12)`, mantém os primeiros 12, e chama `FlutterError.reportError` exatamente uma vez sse `n > 12`
    - **Validates: Requirements 16.6, 21.6**

  - [ ]* 6.7 Property test 20 — Round-trip de serialização do Configurator_State
    - **Property 20: Configurator_State serialization round-trip**
    - Para todo `CoreConfiguratorState s` alcançável pelas operações públicas, `coreDeserialize(coreSerialize(s)) == s`
    - 500 iterações com gerador `configuratorStateGen`
    - **Validates: Requirements 20.2**

  - [ ]* 6.8 Property test 21 — JSON malformado lança `FormatException` com nome do campo
    - **Property 21: Malformed serialized state**
    - Para todo mapa `m` produzido mutando exatamente um campo de uma serialização válida para um tipo inesperado, `coreDeserialize(m)` lança `FormatException` cuja mensagem contém o nome do campo mutado
    - **Validates: Requirements 20.3**

  - [ ]* 6.9 Property test 22 — Compatibilidade retroativa: campos ausentes preenchidos com defaults
    - **Property 22: Backward-compatible field omission**
    - Para todo `s` e subconjunto `F` dos campos serializados (exceto `__schemaMajor`), `coreDeserialize(serialize(s) \ F)` é igual a `s` com cada campo em `F` substituído pelo default
    - **Validates: Requirements 20.4**

  - [ ]* 6.10 Property test 23 — `__schemaMajor` divergente cai para defaults
    - **Property 23: Schema-major mismatch**
    - Para todo `m` com `__schemaMajor` diferente do MAJOR atual, `coreDeserialize(m) == CoreConfiguratorState.defaults` e `FlutterError.reportError` é chamado exatamente uma vez
    - **Validates: Requirements 20.5**

  - [ ]* 6.11 Property test 25 — Serializabilidade JSON do Configurator_State
    - **Property 25: JSON serializability of Configurator_State**
    - Para todo `s` alcançável, todo leaf de `coreSerialize(s)` está em `{String, num, bool, Null}` e todo container em `{List<Object?>, Map<String, Object?>}`
    - **Validates: Requirements 19.7**

  - [ ]* 6.12 Property test 24 — Resiliência a falhas de Storage
    - **Property 24: Storage failure resilience**
    - Para qualquer exceção lançada por `read()` ou `write()`: a Library não propaga, chama `FlutterError.reportError` exatamente uma vez; em `read` resulta em `defaults`; em `write` mantém estado em memória anterior
    - Usar `mocktail` para mockar o adapter
    - **Validates: Requirements 19.5, 19.6**

- [x] 7. Checkpoint — utilitários puros e codec
  - Garantir que todos os testes em `test/unit/` passam, ask the user if questions arise.

- [x] 8. Layout_System
  - [x] 8.1 Implementar `CoreLayoutPreset` em `lib/src/layout/core_layout_preset.dart` como classe selada com registry
    - Instâncias `classic_feed`, `hero_list`, `dashboard_grid`, `sidebar_content`, `master_detail`
    - `CoreLayoutPreset.byName(String)` lança `ArgumentError` com lista quando ausente
    - `CoreLayoutPreset.list()` retorna identificadores registrados
    - _Requirements: 15.1, 15.2, 15.3, 15.13_

  - [x] 8.2 Implementar Layout_Presets concretos com `render(CoreLayoutContext)` em `lib/src/layout/presets/`
    - Slots canônicos por preset (15.4–15.8)
    - Empilhamento vertical em `compact` na ordem `[header, hero, sidebar, master, primary, secondary, detail, footer]`
    - `sidebar_content`: sidebar com largura `[240, 360] dp` em `expanded`/`large`
    - `master_detail`: lado a lado `1:2` em `expanded`/`large`
    - `dashboard_grid`: lado a lado `2:1` em `expanded`/`large` quando ambos primary e secondary fornecidos
    - Usar `EdgeInsetsDirectional` em todos os paddings e margens
    - _Requirements: 15.4, 15.5, 15.6, 15.7, 15.8, 15.9, 15.10, 15.11, 15.12, 23.3, 23.4_

  - [x] 8.3 Implementar `CoreLayout` em `lib/src/layout/core_layout.dart`
    - Aceita exatamente um de `preset`, `customLayout` ou `builder` (assertion no construtor)
    - Quando `builder` é fornecido, invoca `builder(context, layoutCtx)` e usa o retorno; em debug placeholder visível para `null`/zero-size, em release `SizedBox.shrink()`
    - `CoreLayoutContext` carrega `breakpoint`, `tokens` e `slots`
    - _Requirements: 17.1, 17.2, 17.3, 17.4, 17.5_

  - [x] 8.4 Renderizar `CoreCustomLayout` no `CoreLayout` quando `Layout_Mode == custom`
    - `componentId` registrado renderiza o Generic_Component correspondente
    - `componentId` inválido renderiza placeholder visível identificando o id (sem lançar em build)
    - _Requirements: 16.2, 16.3_

  - [ ]* 8.5 Property test 13 — Ordem de empilhamento em `compact`
    - **Property 13: Compact stacking order for Layout_Presets**
    - Para `Layout_Preset p` e subconjunto `S` de slots, sob `CoreBreakpoint.compact`, os slots aparecem na ordem da intersecção da sequência canônica com `S`
    - **Validates: Requirements 15.9**

  - [ ]* 8.6 Property test 14 — Proporções dos Layout_Presets em `expanded`/`large`
    - **Property 14: Layout_Preset proportions in Expanded/Large**
    - Para `b ∈ {expanded, large}` e largura `w` consistente: `sidebar_content` com sidebar `[240, 360] dp`; `master_detail` com `width(master)/width(detail) ≈ 1/2`; `dashboard_grid` com `width(primary)/width(secondary) ≈ 2/1` quando ambos definidos
    - **Validates: Requirements 15.10, 15.11, 15.12**

  - [ ]* 8.7 Property test 15 — Renderização de `CoreCustomLayout`
    - **Property 15: Custom_Layout rendering**
    - Para `CoreCustomLayout l` com todos `componentId` registrados, cada slot renderiza o componente correspondente; com pelo menos um `componentId` inválido, build não lança e há placeholder visível para cada id inválido
    - **Validates: Requirements 16.2, 16.3**

  - [ ]* 8.8 Property test 17 (parte layoutPreset) — Clamp de Layout_Preset desconhecido
    - **Property 17: Registry clamps for unknown identifiers (layoutPreset)**
    - Para `value` não registrado, `clampLayoutPreset(value) == 'classic_feed'` e `FlutterError.reportError` chamado exatamente uma vez
    - **Validates: Requirements 21.4**

  - [ ]* 8.9 Property test 40 — Invocação da Layout_Builder_Function
    - **Property 40: Layout_Builder_Function invocation**
    - Para `CoreLayout(builder: f, slots: m)`, a árvore contém `f(context, layoutCtx)` exatamente uma vez; o `layoutCtx.breakpoint`, `layoutCtx.tokens` e `layoutCtx.slots` capturados batem com o contexto, `CoreDesignTokens.of(context)` e `m`
    - **Validates: Requirements 17.2, 17.3**

- [x] 9. Component_Library: Generic_Components
  - [x] 9.1 Implementar helpers de Slots e Semantics em `lib/src/components/slots.dart`
    - Helpers para envolver cada slot com `Semantics(label: ...)` distinto
    - Helper para aplicar `excludeSemantics` quando solicitado
    - _Requirements: 14.5, 22.6_

  - [x] 9.2 Implementar `CoreCard` e `CoreCardVariant` em `lib/src/components/core_card.dart`
    - Variants `elevated` (default), `filled`, `outlined`
    - Slots `leading`, `title`, `subtitle`, `content`, `trailing`, `actions`
    - Padding por breakpoint `S/M/L/L`, leitura via `CoreDesignTokens.of(context).colors`
    - `TextOverflow.ellipsis` em textos quando largura insuficiente
    - Hit_Target ≥ 48 dp em controles interativos; aceita `semanticLabel` e `excludeSemantics`
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 13.1, 13.2, 13.3, 13.4, 13.9, 14.1, 14.4, 14.5, 22.1, 22.2, 22.5, 22.6, 8.5_

  - [x] 9.3 Implementar `CoreList` e `CoreListVariant` em `lib/src/components/core_list.dart`
    - Variants `divided` (default), `cards`, `plain`
    - Slots `header`, `footer`
    - Colunas `1/2/3/4` por breakpoint quando `axis == auto`
    - Espelhamento RTL ao renderizar em colunas
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8, 13.5, 13.6, 13.7, 13.8, 13.9, 14.2, 14.4, 22.1, 23.1, 23.4_

  - [x] 9.4 Implementar `CoreCarousel` em `lib/src/components/core_carousel.dart`
    - Itens visíveis `1/2/3/3` por breakpoint
    - Espelhamento RTL no eixo horizontal
    - _Requirements: 12.1, 12.9, 12.10, 12.11, 22.1, 23.1, 23.4_

  - [x] 9.5 Implementar `CoreGrid` em `lib/src/components/core_grid.dart`
    - Colunas `2/4/8/12` por breakpoint
    - _Requirements: 12.1, 12.12, 22.1, 23.4_

  - [x] 9.6 Implementar `CoreAppShell` em `lib/src/components/core_app_shell.dart`
    - Slots `appBar`, `body`, `bottomBar`, `drawer`, `endDrawer`
    - Navegação adaptativa: `BottomNavigationBar` em `compact`, `NavigationRail` recolhido em `medium`, `NavigationDrawer` permanente em `expanded`/`large`
    - Em RTL, navegação alinhada à direita em `medium`/`expanded`/`large`
    - _Requirements: 12.1, 12.13, 12.14, 12.15, 14.3, 22.1, 23.2, 23.4_

  - [ ]* 9.7 Property test 9 — Tabela de resolução por Breakpoint dos Generic_Components
    - **Property 9: Generic_Component breakpoint resolution table**
    - Para toda construção e `CoreBreakpoint b`, a árvore renderizada exibe exatamente: padding (`spacingS/M/L/L`), `CoreList` colunas (`1/2/3/4` em `auto`), `CoreCarousel` itens (`1/2/3/3`), `CoreGrid` colunas (`2/4/8/12`), `CoreAppShell` navegação (`BottomNav/Rail/Drawer/Drawer`)
    - **Validates: Requirements 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8, 12.9, 12.10, 12.11, 12.12, 12.13, 12.14, 12.15**

  - [ ]* 9.8 Property test 10 — Resolução de Component_Variant
    - **Property 10: Variant resolution**
    - Para todo Generic_Component que aceita variant: elevação, cor de fundo e borda casam com o mapeamento documentado; default aplicado quando variant é omitido
    - **Validates: Requirements 13.2, 13.3, 13.4, 13.6, 13.7, 13.8, 13.9**

  - [ ]* 9.9 Property test 11 — Omissão de Slots
    - **Property 11: Slot omission**
    - Para subconjunto `S` de slots fornecidos: árvore contém um filho para cada slot em `S` e nenhum espaço reservado para slots ausentes
    - **Validates: Requirements 14.4**

  - [ ]* 9.10 Property test 12 — Semântica distinta entre Slots
    - **Property 12: Distinct slot semantics**
    - Para subconjunto não vazio `S` de slots fornecidos, os `Semantics.label` são pairwise distintos
    - **Validates: Requirements 14.5**

  - [ ]* 9.11 Property test 27 — Tamanho mínimo de Hit_Target
    - **Property 27: Hit_Target size**
    - Para todo Generic_Component com pelo menos um controle interativo e `CoreBreakpoint b`, todo widget interativo tem tamanho efetivo `>= 48 dp x 48 dp`
    - **Validates: Requirements 22.5**

  - [ ]* 9.12 Property test 28 — `excludeSemantics`
    - **Property 28: excludeSemantics**
    - Para construção com `excludeSemantics: true`, a subárvore não contém nenhum `Semantics` introduzido pela Library para esse componente
    - **Validates: Requirements 22.6**

  - [ ]* 9.13 Property test 29 — Espelhamento RTL
    - **Property 29: RTL mirroring**
    - Para Generic_Components horizontais (`CoreList` em colunas, `CoreCarousel`, `CoreAppShell` em `medium/expanded/large`, `sidebar_content` em `expanded/large`), a renderização em `TextDirection.rtl` é o espelho vertical da renderização em `TextDirection.ltr`; paddings/margens usam `EdgeInsetsDirectional`
    - **Validates: Requirements 23.1, 23.2, 23.3, 23.4**

  - [ ]* 9.14 Property test 30 — Determinismo de build
    - **Property 30: Determinism of build**
    - Para todo `CoreConfiguratorState s` e parâmetros `p`, dois `tester.pump()` consecutivos sem mutação produzem subárvores estruturalmente iguais
    - **Validates: Requirements 25.1**

  - [ ]* 9.15 Property test 26 — Contraste do indicador de foco
    - **Property 26: Focus indicator contrast**
    - Para toda cor de fundo ativa em `BackgroundPalette` ∪ cores `surface`/`background` dos presets, o indicador de foco tem `contrastRatio >= 3.0` com o fundo
    - **Validates: Requirements 22.4**

- [x] 10. CoreApp e propagação de estado
  - [x] 10.1 Implementar `CoreInheritedState` e controller em `lib/src/app/core_inherited_state.dart`
    - `InheritedNotifier<CoreConfiguratorStateController>` propaga estado vivo
    - `CoreConfiguratorStateController` aplica clamps em cada setter (`setThemeMode`, `setThemePreset`, `setCustomThemeColor`, `setBackgroundColor`, `setFontScale`, `setFontFamily`, `setLayoutPresetName`, `setCustomLayout`)
    - `CoreApp.of(context)` retorna o controller; lança `FlutterError` quando ausente
    - _Requirements: 5.2, 5.5, 6.6, 18.4_

  - [x] 10.2 Implementar `CoreApp` em `lib/src/app/core_app.dart`
    - Carrega estado em `initState` via `storage.read()` (placeholder durante load)
    - Resolve `ThemeData` aplicando `CoreDesignTokens` em `extensions` e `MediaQuery(textScaler: fontScale)` na subárvore
    - Auto-inclui `CoreLocalizationsDelegate` quando `localizationsDelegates` não fornecido
    - Escuta mudanças de `MediaQuery.platformBrightnessOf` para atualizar Theme_Mode `system` no frame seguinte
    - Falha em `read` cai para `Default_Configurator_State` e reporta via `FlutterError.reportError`
    - _Requirements: 2.2, 2.3, 6.6, 19.3, 19.5, 24.5_

  - [ ]* 10.3 Property test 5 — Propagação no mesmo frame
    - **Property 5: Same-frame propagation of state changes**
    - Para transições por `setThemeMode`, `setThemePreset`, `setCustomThemeColor`, mudança de `platformBrightnessOf` ou `MediaQuery.sizeOf` cruzando fronteira de breakpoint, após um único `tester.pump()` (sem `pumpAndSettle`), `CoreDesignTokens.of(context)` e `CoreBreakpointX.of(context)` refletem os novos valores
    - **Validates: Requirements 3.7, 5.2, 6.6, 10.6**

  - [ ]* 10.4 Property test 38 — Tokens-of-context propagation
    - **Property 38: Tokens-of-context propagation**
    - Para `CoreDesignTokens t` injetado via `CoreApp`, todo Generic_Component descendente resolve cores de `CoreDesignTokens.of(context)` cujo valor é `==` a `t`
    - **Validates: Requirements 2.3, 2.8**

- [x] 11. Localização e Configurator widget
  - [x] 11.1 Implementar `CoreLocalizations` (en, pt_BR) e `CoreLocalizationsDelegate` em `lib/src/configurator/l10n/`
    - Mapas de strings para todos os textos do Configurator
    - Resolver para `en` quando o locale do contexto não está disponível
    - _Requirements: 24.1, 24.2, 24.3, 24.4_

  - [x] 11.2 Implementar `CoreConfigurator` e seções em `lib/src/configurator/`
    - Construtor `const CoreConfigurator({Key? key, List<CoreConfiguratorSection>? sections})`
    - Seções: `theme`, `colors`, `font`, `layout`, `accessibility`
    - Slider de Font_Scale com passo `0.05` e `2` casas decimais
    - Apenas Background_Color_Palette do preset atual exposta
    - Debounce de 500 ms antes de chamar `storage.write()`
    - Lança `FlutterError` na primeira chamada de `build` quando montado fora de `CoreApp`
    - _Requirements: 5.6, 6.7, 7.4, 7.5, 7.6, 8.2, 8.6, 8.7, 9.6, 16.4, 16.5, 18.1, 18.2, 18.3, 18.4, 18.5, 18.6_

  - [x] 11.3 Implementar avisos e bloqueios de contraste em Custom_Theme no Configurator
    - Aviso visual identificando pares com `contrastRatio < 4.5`
    - Bloqueio (recusa a aplicação + `FlutterError.reportError`) quando algum par `< 3.0`; mantém Design_Tokens anteriores
    - _Requirements: 5.3, 5.4_

  - [x] 11.4 Implementar ações "redefinir tema" e "redefinir tudo" no Configurator
    - "Redefinir tema": descarta Custom_Theme e reaplica preset selecionado
    - "Redefinir tudo": volta ao `CoreConfiguratorState.defaults`
    - _Requirements: 5.5, 18.7_

  - [ ]* 11.5 Property test 19 — Debounce de persistência (≤ 500 ms)
    - **Property 19: Persistence debounce**
    - Para sequência de edições terminada por confirmação, após avançar `FakeAsync` por `500` ms, exatamente uma `CoreStorageAdapter.write` foi chamada com payload igual a `coreSerializeConfiguratorState(currentState)`
    - **Validates: Requirements 5.6, 6.7, 7.5, 8.6, 9.6, 16.5, 18.3**

  - [ ]* 11.6 Property test 31 — Rejeição de Custom_Theme com contraste `< 3.0`
    - **Property 31: Custom_Theme low-contrast rejection**
    - Para todo `Custom_Theme c` com algum par `(color, onColor) ∈ {(primary,onPrimary), (surface,onSurface), (background,onBackground), (error,onError)}` e ratio `< 3.0`: aplicar `c` deixa os Design_Tokens ativos inalterados e dispara exatamente um `FlutterError.reportError`
    - **Validates: Requirements 5.4**

  - [ ]* 11.7 Property test 32 — Aviso de Custom_Theme com contraste limítrofe `[3.0, 4.5)`
    - **Property 32: Custom_Theme low-contrast warning**
    - Para todo `Custom_Theme c` cujo menor ratio entre os pares está em `[3.0, 4.5)`, o Configurator exibe um widget de aviso visível mencionando todos os pares problemáticos
    - **Validates: Requirements 5.3**

  - [ ]* 11.8 Property test 33 — Round-trip do "redefinir tema"
    - **Property 33: Reset-theme round-trip**
    - Para todo `s` com `customTheme != null`, após "redefinir tema", os `CoreDesignTokens` resultantes igualam `CoreThemePreset.byName(s.themePresetName).tokens`
    - **Validates: Requirements 5.5**

  - [ ]* 11.9 Property test 34 — Round-trip do "redefinir tudo"
    - **Property 34: Reset-all round-trip**
    - Para todo `s`, após "redefinir tudo", o estado resultante iguala `CoreConfiguratorState.defaults`
    - **Validates: Requirements 18.7**

  - [ ]* 11.10 Property test 35 — Resolução de localização
    - **Property 35: Localization resolution**
    - Para `Locale l` com recursos disponíveis (atualmente `en` e `pt_BR`), as strings renderidas igualam o resource map de `l`; para outros locales, igualam o resource map de `en`
    - **Validates: Requirements 24.2, 24.3**

  - [ ]* 11.11 Property test 39 — Subconjunto de seções do Configurator
    - **Property 39: Configurator section subset**
    - Para todo subconjunto `S` de `CoreConfiguratorSection`, `CoreConfigurator(sections: S.toList())` renderiza exatamente as subárvores de seção em `S` e nenhuma outra
    - **Validates: Requirements 18.5**

- [x] 12. Checkpoint — pacote completo
  - Garantir que todos os testes em `test/unit/` e `test/widget/` passam, ask the user if questions arise.

- [x] 13. Public_API, Example_App e documentação
  - [x] 13.1 Reexportar todos os símbolos públicos em `lib/core_frontend.dart`
    - Reexportar `CoreApp`, `CoreConfigurator`, `CoreConfiguratorSection`, `CoreConfiguratorState`, `coreSerializeConfiguratorState`, `coreDeserializeConfiguratorState`, `CoreDesignTokens`, `CoreThemePreset`, `CoreThemeMode`, `CoreLayout`, `CoreLayoutContext`, `CoreLayoutPreset`, `CoreCustomLayout`, `CoreSlot`, `CoreBreakpoint`, `CoreResponsive`, `CoreCard`, `CoreCardVariant`, `CoreList`, `CoreListVariant`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`, `CoreStorageAdapter`, `CoreSharedPreferencesStorageAdapter`, `CoreLocalizationsDelegate`
    - Garantir comentários `///` em todos os símbolos públicos
    - _Requirements: 1.1, 1.2, 27.1_

  - [x] 13.2 Implementar Example_App em `core_frontend/example/lib/main.dart`
    - Demonstra `CoreApp`, `CoreConfigurator`, cada Generic_Component (`CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`)
    - Demonstra cada Theme_Preset (`light`, `dark`, `high_contrast`) e cada Layout_Preset (`classic_feed`, `hero_list`, `dashboard_grid`, `sidebar_content`, `master_detail`)
    - _Requirements: 27.2_

  - [x] 13.3 Atualizar `core_frontend/README.md` com seções obrigatórias
    - Quick Start de até 30 linhas importando `package:core_frontend/core_frontend.dart` e instanciando `CoreApp` com um Generic_Component
    - Tabela de Breakpoint → faixa de largura
    - Tabela de identificadores de Theme_Preset, Layout_Preset, Configurator_Section e Component_Variant
    - _Requirements: 27.3, 27.4, 27.5_

  - [ ]* 13.4 Smoke tests em `test/smoke/`
    - `public_api_test.dart`: confirma a presença de cada símbolo da Public_API listado em 1.2 e variantes/seções em 12.1, 13.1, 13.5, 14.1, 14.2, 14.3, 15.1, 16.1, 17.1, 18.1, 19.1, 19.2, 22.1
    - `pubspec_constraints_test.dart`: verifica `environment.sdk: ^3.10.7`, `environment.flutter`, `flutter.plugin.platforms` e ausência de gerenciadores de estado de domínio em `dependencies`
    - `immutability_static_test.dart`: source-grep em `lib/src/` para garantir 2.9 (sem `Color`/`int` cru em construtores públicos de Generic_Components) e 25.2/25.3 (sem `DateTime.now`, `Random()` sem semente, `identityHashCode` em código de aparência)
    - `docs_coverage_test.dart`: confirma comentários `///` em todos os símbolos públicos
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.7, 2.9, 12.1, 13.1, 13.5, 14.1–14.3, 15.1, 16.1, 17.1, 18.1, 19.1, 19.2, 22.1, 24.1, 24.4, 25.2, 25.3, 26.1, 26.2, 26.3, 26.4, 26.5, 27.1_

  - [ ]* 13.5 Integration test do Example_App em `core_frontend/integration_test/example_app_smoke_test.dart`
    - Boota o Example_App e confirma a presença de cada Generic_Component e Layout_Preset
    - _Requirements: 27.2_

- [x] 14. Checkpoint final
  - Executar `flutter test --coverage` em `core_frontend/` e garantir que toda a suite passa, ask the user if questions arise.

## Notes

- Tarefas marcadas com `*` são opcionais e podem ser puladas em um MVP rápido; testes de propriedade ficam ao lado da implementação que validam para captar regressões cedo.
- Cada sub-task de property test referencia explicitamente uma Property numerada do design e os requisitos validados.
- Os `clamps` ficam centralizados em `lib/src/util/clamps.dart` para que toda fronteira de entrada (codec JSON e setters do controller) compartilhe a mesma lógica.
- O Theme_Resolver é uma função pura testável sem montar widget tree, facilitando os Property tests 1, 6 e 36/37.
- Falhas de Storage e identificadores desconhecidos seguem a estratégia "falha branda + `FlutterError.reportError` exatamente uma vez" — a cardinalidade é parte das Properties 16, 17 e 24.
- Cobertura WCAG: as Properties 1, 2, 26, 31 e 32 usam o oráculo `contrastRatio` validado em 1.3 antes de ser reutilizado em testes de propriedade.

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1"] },
    { "id": 1, "tasks": ["1.2", "2.1", "5.1", "5.2", "6.1"] },
    { "id": 2, "tasks": ["1.3", "2.2", "5.3", "5.4", "6.2"] },
    { "id": 3, "tasks": ["2.3", "2.4", "3.1", "4.1", "4.2", "6.3"] },
    { "id": 4, "tasks": ["3.2", "4.3", "6.4"] },
    { "id": 5, "tasks": ["3.3", "4.4", "6.5", "6.6", "6.7", "6.8", "6.9", "6.10", "6.11"] },
    { "id": 6, "tasks": ["3.4", "3.5", "4.5", "4.6", "4.7", "4.8", "4.9", "6.12", "8.1"] },
    { "id": 7, "tasks": ["8.2", "9.1"] },
    { "id": 8, "tasks": ["8.3", "9.2", "9.3", "9.4", "9.5", "9.6"] },
    { "id": 9, "tasks": ["8.4", "8.5", "8.6", "8.8", "8.9", "9.7", "9.8", "9.9", "9.10", "9.11", "9.12", "9.13", "9.14", "9.15"] },
    { "id": 10, "tasks": ["8.7", "10.1"] },
    { "id": 11, "tasks": ["10.2", "11.1"] },
    { "id": 12, "tasks": ["10.3", "10.4", "11.2"] },
    { "id": 13, "tasks": ["11.3", "11.4"] },
    { "id": 14, "tasks": ["11.5", "11.6", "11.7", "11.8", "11.9", "11.10", "11.11", "13.1"] },
    { "id": 15, "tasks": ["13.2", "13.3"] },
    { "id": 16, "tasks": ["13.4", "13.5"] }
  ]
}
```
