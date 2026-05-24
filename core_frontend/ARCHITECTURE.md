# Arquitetura do `core_frontend`

Documento explicativo da arquitetura do pacote. Foco em **por que** cada pasta existe e **o que** ela contém. Para a API pública concreta, ver `lib/core_frontend.dart` (barrel) e `README.md` (Quick Start).

---

## 1. Visão geral em uma frase

`core_frontend` é uma library Flutter que entrega uma camada de UI completa e configurável em runtime: design tokens, temas, layouts adaptativos, componentes responsivos, persistência das preferências do usuário e um widget configurador. O Consumer_App embrulha sua árvore com `CoreApp` e ganha tudo isso de graça, sem depender de Riverpod, Bloc, Provider ou qualquer gerenciador de estado de domínio.

## 2. Os sete pilares

A library foi desenhada em torno de **sete pilares** que correspondem 1:1 a pastas em `lib/src/`. Cada pilar é independente: pode ser entendido, testado e estendido sem conhecer os outros, exceto pelos contratos explícitos descritos abaixo.

| # | Pilar              | Pasta                  | Responsabilidade                                            |
|---|--------------------|------------------------|-------------------------------------------------------------|
| 1 | Design Tokens      | `design_tokens/`       | Valores brutos de design (cores, tipografia, espaçamentos). |
| 2 | Theme System       | `theme/`               | Presets prontos de tema + resolver puro para `ThemeData`.   |
| 3 | Personalization    | `personalization/`     | Preferências do End_User (font scale, family, paleta).      |
| 4 | Responsive System  | `responsive/`          | Breakpoints Material 3 e variação por largura de tela.      |
| 5 | Storage / Codec    | `storage/`             | Persistência das preferências (JSON + adapter).             |
| 6 | Layout System      | `layout/`              | Templates de página (presets + custom).                     |
| 7 | Component Library  | `components/`          | Componentes responsivos prontos (Card, List, Grid, etc.).   |

Mais três pastas que **não são pilares** mas suportam o funcionamento do conjunto:

| Pasta              | Papel                                                                |
|--------------------|----------------------------------------------------------------------|
| `app/`             | Cola tudo: `CoreApp` é o widget raiz que injeta os outros sete.      |
| `configurator/`    | Widget de UI que deixa o End_User editar as preferências em runtime. |
| `util/`            | Funções utilitárias compartilhadas (clamps, sanitização, fontScale). |

> **Nota sobre `personalization/`**: a pasta foi removida na rodada de simplificação documentada na seção 9. `font_scale.dart` foi consolidado em `util/clamps.dart` (que já era o lugar dos clamps de input) e `background_palette.dart` foi promovido para `theme/background_palette.dart` (onde já vivem os tokens de cor). Veja seção 9.10.

## 3. Princípios da arquitetura

A organização segue cinco princípios. Eles explicam decisões que de outra forma pareceriam arbitrárias.

### 3.1 Tokens são valores, não componentes

Um `ColorTokens` ou um `SpacingTokens` é uma classe imutável com `const` constructor. Não tem `BuildContext`, não pinta nada, não conhece widgets. Isso permite testá-los como funções puras, comparar com `==`, interpolar com `lerp` para animações de tema. Quem traduz tokens em pixels é o componente.

### 3.2 Separar política e mecanismo

- **Política** (o que fazer): nos presets (`theme/presets/`, `layout/presets/`).
- **Mecanismo** (como fazer): nos componentes e no `theme_resolver.dart`.

Trocar o tema escuro por um custom não exige tocar em nenhum componente. Trocar o algoritmo de derivação de `ThemeData` não exige tocar em nenhum preset.

### 3.3 Funções puras sempre que possível

Tudo que pode ser uma função pura é uma função pura:

- `relativeLuminance(color)`, `contrastRatio(a, b)` em `theme/contrast.dart`
- `breakpointFromWidth(width)` em `responsive/core_breakpoint.dart`
- `clampFontScale(value)` em `util/clamps.dart`
- `resolveTheme(state, brightness)` em `theme/theme_resolver.dart`
- `coreSerializeConfiguratorState` / `coreDeserializeConfiguratorState` em `storage/configurator_state_codec.dart`

São testáveis sem montar widget tree e servem como oráculo para Property Tests futuros.

### 3.4 Clamps centralizados em uma fronteira única

Todo input que entra na library passa por `lib/src/util/clamps.dart`. Não importa se a origem é o codec JSON deserializando estado persistido ou o usuário arrastando um slider — os limites e fallbacks são os mesmos. Isso evita duplicação e garante que o `FlutterError.reportError` (avisando que houve substituição) dispara exatamente uma vez por correção.

### 3.5 `lib/src/` é privado, `lib/core_frontend.dart` é o barrel

Nada em `lib/src/**` deve ser importado por código externo. Quem consome a library importa **um** arquivo: `package:core_frontend/core_frontend.dart`. O barrel re-exporta exatamente os símbolos públicos com `show`. Isso dá liberdade para reorganizar `src/` sem quebrar consumidores.

## 4. Por que cada pasta existe

### 4.1 `design_tokens/` — A fonte da verdade visual

```
design_tokens/
├── color_tokens.dart        16 cores semânticas (primary, surface, error, ...)
├── typography_tokens.dart   11 estilos M3 (displayLarge, bodyMedium, ...)
├── spacing_tokens.dart      6 valores (XS=4, S=8, M=16, L=24, XL=32, XXL=48)
├── radius_tokens.dart       4 raios (S=4, M=8, L=16, full=9999)
├── elevation_tokens.dart    5 níveis (none, low, medium, high, overlay)
├── border_tokens.dart       3 espessuras (thin=1, medium=2, thick=4)
├── motion_tokens.dart       3 durações + curva padrão (Curves.easeInOut)
└── core_design_tokens.dart  Agregador que combina os 7 sub-tipos
```

**Por que separar em sub-tipos?** Porque um Custom_Theme pode querer trocar só as cores e manter o resto. Cada sub-tipo tem `copyWith`, `==`, `hashCode`, `lerp` — todos `@immutable` para sobreviver a hot reload sem armadilhas de identidade.

**`CoreDesignTokens` estende `ThemeExtension`**. Isso é o que permite plugá-lo em `ThemeData.extensions` e ler por contexto: `CoreDesignTokens.of(context).colors.primary`. Quando o tema muda, o Flutter interpola via `lerp` automaticamente.

### 4.2 `theme/` — Como tokens viram um tema usável

```
theme/
├── contrast.dart                   Helpers WCAG 2.1 (relativeLuminance, contrastRatio).
├── core_theme_mode.dart            Enum: system | light | dark | custom.
├── core_theme_preset.dart          Registry: byName, list, register, copyWith.
├── theme_resolver.dart             Função pura: state + brightness → (ThemeData, tokens).
└── presets/
    └── presets.dart                Light, Dark e High_Contrast num arquivo só (compartilham TextTheme).
```

**`contrast.dart` é o oráculo de acessibilidade.** Cada preset valida seus pares `(color, onColor)` contra esse helper na hora do build (a verificação foi manual no commit, mas as Property tests opcionais a automatizam).

**`CoreThemePreset` é uma registry mutável**. Isso parece anti-pattern, mas é deliberado: o Consumer_Developer pode chamar `CoreThemePreset.register(...)` no `main()` para adicionar um tema da marca dele. A API pública nunca expõe a `Map` interna, só `byName`, `list`, `copyWith`.

**`theme_resolver.dart` é onde o `ThemeData` é montado**. Recebe um `CoreConfiguratorState` (qual preset, qual modo, fontScale) e devolve o `ThemeData` com `CoreDesignTokens` registrado em `extensions`. É puro: dois inputs iguais sempre dão o mesmo output, sem `BuildContext`, sem `MediaQuery`. Isso facilita teste e raciocínio.

### 4.3 ~~`personalization/`~~ — Removida na rodada de simplificação

A pasta `personalization/` foi removida (veja seção 9.10). O conteúdo foi redistribuído para os pilares onde cada peça encaixa naturalmente:

- `font_scale.dart` → `util/clamps.dart` (clamp + constants `fontScaleMin/Max/Default`).
- `background_palette.dart` → `theme/background_palette.dart` (cores de fundo permitidas por preset).
- `font_family.dart` foi removido inteiro: a Library deixou de oferecer troca de fonte ao End_User (decisão de produto). Quem precisa de tipografia da marca registra um Custom_Theme com `TypographyTokens` próprio.

A separação que motivava a pasta original (tema = decisão do designer, personalização = decisão do usuário) continua válida conceitualmente, mas o volume de código não justificava uma pasta dedicada com 3 arquivos.

### 4.4 `responsive/` — Onde está a tela?

```
responsive/
├── core_breakpoint.dart    Enum (compact, medium, expanded, large) + breakpointFromWidth.
└── core_responsive.dart    CoreResponsive<T>: valor diferente por breakpoint.
```

Os limites seguem a tabela Material 3:

| Breakpoint  | Faixa         | Uso típico              |
|-------------|---------------|-------------------------|
| `compact`   | < 600 dp      | Phone retrato.          |
| `medium`    | 600–904 dp    | Tablet retrato, foldable.|
| `expanded`  | 905–1239 dp   | Tablet paisagem.        |
| `large`     | ≥ 1240 dp     | Desktop.                |

`breakpointFromWidth(double)` é uma função pura. `CoreBreakpointX.of(context)` consome `MediaQuery.sizeOf(context).width` e delega para a função pura. Componentes consomem `CoreBreakpointX.of(context)` e nunca leem `MediaQuery.sizeOf` diretamente — mantém testabilidade.

`CoreResponsive<T>` é uma data class que embala um valor por breakpoint mais um default. Útil para "padding `S` no compact, `L` no expanded" sem espalhar `if`s pelo código:

```dart
const padding = CoreResponsive<double>(
  compact: 8,
  medium: 16,
  defaultValue: 24,
);
final pad = padding.resolve(context);
```

### 4.5 `storage/` — Persistência sem acoplamento

```
storage/
├── core_storage_adapter.dart                          Protocolo abstrato (read, write).
├── core_shared_preferences_storage_adapter.dart       Implementação default com shared_preferences.
└── configurator_state_codec.dart                      Codec JSON puro.
```

**Por que um adapter abstrato?** Para que aplicações que usam Hive, Isar, file system ou backend remoto possam plugar sua própria implementação. O codec é puro (sem I/O), o adapter é I/O puro (sem decisão de schema). Os dois compõem.

**Resilência a falhas:** se `read()` ou `write()` lança, a Library captura, reporta via `FlutterError.reportError` e segue. Em `read`, cai para `CoreConfiguratorState.defaults`. Em `write`, mantém o estado em memória. O Consumer_App não vê exceptions de storage subindo do `CoreApp`.

**Quem chama o storage?** O próprio `CoreConfiguratorStateController`. Ele recebe o adapter no construtor (passado pelo `CoreApp`) e agenda escritas com debounce de 500 ms a cada `_setState`. Isso evita um `InheritedWidget` separado só para propagar o adapter pela árvore — quem precisa escrever já tem o controller.

### 4.6 `layout/` — Templates de página

```
layout/
├── core_layout.dart              Widget que despacha para preset ou builder.
├── core_layout_context.dart      Record com breakpoint + tokens + slots.
├── core_layout_mode.dart         Enum CoreLayoutMode { preset, builder }.
├── core_layout_preset.dart       Classe selada + registry dos presets.
└── layout_presets.dart           Os 5 presets built-in num arquivo só:
                                   classic_feed, hero_list, dashboard_grid,
                                   sidebar_content, master_detail.
```

Os 5 presets compartilham 3 helpers (`_resolveLayoutPadding`, `_isWideBreakpoint`, `_buildCompactStack`) que ficam privados no mesmo arquivo. Antes da consolidação, cada preset tinha seu próprio arquivo importando um `preset_helpers.dart` separado — 6 arquivos para ~280 LOC totais.

**`CoreLayout` é o ponto único de entrada**. Você passa um `preset:` ou um `builder:` (exatamente um). O widget escolhe a implementação certa para o breakpoint atual. Para casos custom, o `builder` recebe o `CoreLayoutContext` (record com breakpoint, tokens e slots) e retorna o widget final.

**Em `compact`, todos os presets caem para empilhamento vertical** numa ordem canônica (`header → hero → sidebar → master → primary → secondary → detail → footer`, intersectando com os slots fornecidos). Isso garante que qualquer layout funcione no celular sem virar uma colagem.

### 4.7 `components/` — Componentes prontos

```
components/
├── slots.dart            Helpers para envelopar slots com Semantics distintos.
├── core_card.dart        elevated (default) | filled | outlined; 6 slots.
├── core_list.dart        divided (default) | cards | plain; colunas 1/2/3/4.
├── core_carousel.dart    1/2/3/3 itens visíveis por breakpoint.
├── core_grid.dart        2/4/8/12 colunas por breakpoint.
└── core_app_shell.dart   BottomNav (compact) | Rail (medium) | Drawer (expanded/large).
```

**Cada componente é responsivo por dentro.** `CoreList` com `axis: auto` decide as colunas pelo breakpoint; o caller não precisa ler `MediaQuery`. `CoreAppShell` troca a navegação primária pelo padrão Material 3 sem ifs no código do app.

**Variants são enums com mapeamento documentado.** `CoreCardVariant.outlined` → fundo `surface`, borda `outline`, elevação `0`. Isso vem dos tokens, então mudar a cor da marca propaga.

**Slots em vez de parâmetros enxameados.** `CoreCard` aceita `leading`, `title`, `subtitle`, `content`, `trailing`, `actions`. Você passa só o que precisa, a árvore não reserva espaço para slots ausentes (Requirement 14.4). Cada slot fornecido recebe um `Semantics(label: ...)` distinto para acessibilidade.

**Construtores nunca aceitam `Color` cru.** Se você precisa customizar, faz isso via tokens (registrar um Custom_Theme). Isso protege contra contrastes ruins acidentais e mantém o app coerente.

### 4.8 `app/` — A cola

```
app/
├── core_app.dart   Widget raiz: MaterialApp wrapper, carrega estado.
└── state.dart      Controller (ChangeNotifier + debounce + storage)
                    + 2 InheritedWidgets (state vivo, VisualConfig)
                    + enum CoreCustomThemeColorField.
```

Os 3 arquivos antigos (`core_inherited_state.dart`, `core_inherited_visual_config.dart` e a pasta `controller/` com 6 sub-arquivos) foram consolidados num `state.dart` único com ~280 LOC. Detalhe na seção 9.10.

**`CoreApp` é o que o Consumer_App embrulha.** Ele:

1. Cria um `CoreConfiguratorStateController` no `initState` passando o storage adapter.
2. Dispara `storage.read()` em background; se vier estado válido, atualiza o controller; se falhar, fica nos defaults.
3. A cada `setState`, chama `resolveTheme(state, platformBrightness)` e produz um `MaterialApp` com tema novo.
4. Aplica `MediaQuery(textScaler: ...)` via `MaterialApp.builder` para que a `fontScale` afete também rotas pushed.
5. Injeta dois `InheritedWidget`s na árvore: `CoreInheritedState` (estado vivo) e `CoreInheritedVisualConfig` (o que o developer cedeu — ver seção 4.10).

**Por que `InheritedNotifier` em vez de `Provider`/`Riverpod`?** Porque o requirement explícito é zero dependências de gerenciamento de estado de domínio. O Flutter já tem o que precisa (`InheritedNotifier` + `ChangeNotifier`), e o escopo é pequeno: só o estado do configurador. Para domínio do app, o desenvolvedor escolhe o que quiser por cima.

**`CoreConfiguratorStateController.set*` aplicam clamps no setter e agendam escrita.** Não é o codec que sanitiza nem o widget — é o controller. Cada setter chama `_setState`, que invoca `notifyListeners()` e dispara um `Timer` de 500 ms para `storage.write(coreSerialize(state))`. Se um novo `_setState` chegar antes do timer, ele é cancelado e reagendado. Esse design coloca toda a lógica de persistência num lugar só (controller) — o `CoreConfigurator` virou um `StatelessWidget` que não conhece storage.

### 4.9 `configurator/` — A UI da personalização

```
configurator/
├── core_configurator.dart            StatelessWidget com até 5 seções selecionáveis.
├── core_configurator_state.dart      Estado serializável (modo, preset, fontScale, ...).
├── sections.dart                     ThemeSection, ColorsSection, FontSection,
│                                     LayoutSection (4 classes públicas + helpers privados
│                                     compartilhados, antes em 4 arquivos separados).
├── visual_config/                    Sealed classes que codificam o que o developer libera.
│   ├── visual_config.dart            VisualConfig (raiz).
│   ├── theme_config.dart             ThemeOpen | ThemeCurated | ThemeLocked.
│   ├── color_config.dart             ColorsOpen | ColorsCurated | ColorsLocked.
│   ├── font_config.dart              FontOpen | FontCurated | FontLocked + ScaleRange.
│   └── layout_config.dart            LayoutOpen | LayoutCurated | LayoutLocked.
└── l10n/
    └── core_localizations.dart       Delegate + strings en + pt-BR num arquivo só.
```

> **Removidos na rodada de simplificação**: `accessibility_config.dart` (a feature de acessibilidade dedicada foi cortada), `core_localizations_en.dart` e `core_localizations_pt_br.dart` (consolidados no delegate), e a pasta `sections/` com 4 arquivos. Detalhes na seção 9.10.

**Por que `CoreConfigurator` é desacoplado do `CoreApp`?** Porque às vezes você quer mostrar um subset de seções (`CoreConfigurator(sections: [theme, font])`), ou embedar dentro de uma página de Settings, ou fora de uma rota. O configurador acessa o estado via `CoreInheritedState.of(context)`; se montado fora de `CoreApp`, lança `FlutterError` no primeiro build.

**`CoreConfigurator` é `StatelessWidget`.** Ele não conhece storage e não tem `Timer`. Toda a lógica de persistência (incluindo o debounce de 500 ms) vive no `CoreConfiguratorStateController` (seção 4.8). O configurador só observa o controller via `InheritedNotifier` e chama os `set*` apropriados quando o usuário interage.

### 4.10 `configurator/visual_config/` — A barreira entre developer e End_User

Há **dois usuários distintos** da Library e cada um tem direitos diferentes:

- **Consumer_Developer** (quem usa a lib): pode mexer em tudo — registra temas custom, define paletas, escolhe layouts permitidos.
- **End_User** (quem usa o app): só escolhe entre o que o developer cedeu.

`VisualConfig` é a estrutura imutável que o developer passa pro `CoreApp` para declarar **o que** o End_User pode editar. É composta por 5 sub-configs, uma por seção do `CoreConfigurator`:

```dart
const VisualConfig(
  theme:         ThemeOpen()        | ThemeCurated(presets: [...]) | ThemeLocked(preset: ...),
  colors:        ColorsOpen()       | ColorsCurated(paletteByPreset: {...}) | ColorsLocked(),
  font:          FontOpen()         | FontCurated(families: [...], scaleRange: ScaleRange(...)) | FontLocked(),
  layout:        LayoutOpen()       | LayoutCurated(presets: [...]) | LayoutLocked(preset: ...),
  accessibility: AccessibilityOpen() | AccessibilityLocked(),
);
```

**O tipo é a permissão.** Cada sub-config é uma `sealed class` com 2 ou 3 variantes:

- **`*Open`** — tudo liberado. O End_User vê todas as opções built-in da Library.
- **`*Curated`** — só a lista que o developer cedeu. (Não existe em Accessibility.)
- **`*Locked`** — seção totalmente desativada; o `CoreConfigurator` **pula** a seção inteira (ela nem aparece no scroll).

**Por que sealed classes em vez de booleanos ou listas opcionais?** Porque a arquitetura **fala por si**. Dentro de cada seção do configurador, basta um `switch`:

```dart
final List<String> presets = switch (config) {
  ThemeOpen()                   => CoreThemePreset.list(),
  ThemeCurated(presets: final p) => p,
  ThemeLocked()                 => const <String>[],
};
```

Sem `if (curated != null)`, sem `if (locked == true)`, sem misturar três estados em duas flags booleanas. O Dart força a exaustividade: se você adicionar uma 4ª variante amanhã, o compilador apontará todos os `switch` que precisam ser atualizados.

**Como o developer usa.** O `CoreApp` aceita `visual: VisualConfig.open` por default (compat retroativo):

```dart
// 1. Tudo aberto — útil para ferramentas internas e o Example_App
runApp(const CoreApp(home: MyApp()));

// 2. Marca da loja: só light/dark, paleta curada, fonte travada em 'system',
// layout fixo, mas o usuário ainda pode resetar tudo
runApp(const CoreApp(
  visual: VisualConfig(
    theme: ThemeCurated(presets: ['light', 'dark']),
    colors: ColorsCurated(paletteByPreset: {
      'light': [Color(0xFFFFFFFF), Color(0xFFFAF5E5), Color(0xFFE8DCC4)],
      'dark':  [Color(0xFF101010), Color(0xFF1B1B2F), Color(0xFF2A2A3F)],
    }),
    font: FontCurated(
      families: ['system'],
      scaleRange: ScaleRange(min: 1.0, max: 1.3, step: 0.05),
    ),
    layout: LayoutLocked(preset: 'classic_feed'),
    accessibility: AccessibilityOpen(),
  ),
  home: MyApp(),
));
```

**Como o `CoreConfigurator` consome.** O `VisualConfig` chega via `CoreInheritedVisualConfig.of(context)`. O `CoreConfigurator` itera as seções; para cada uma, decide se renderiza (passando a sub-config para a seção fazer o `switch` interno) ou pula (`*Locked`). Esse é o único uso de `is` em vez de pattern matching — porque é só uma decisão binária "render vs skip" e o pattern matching exaustivo já acontece dentro de cada seção.

**Limites do `VisualConfig`.** Ele governa **o que aparece no `CoreConfigurator`**, não o que é fisicamente possível. Por exemplo:

- Se `layout: LayoutLocked(preset: 'classic_feed')`, o End_User não consegue trocar o layout pelo `CoreConfigurator`. Mas o developer pode forçar outro layout com `state.copyWith(layoutPresetName: 'master_detail')` no controller — `VisualConfig` é UI, não enforcement de domínio.
- Se `theme: ThemeCurated(presets: ['light'])` mas o JSON persistido tem `'dark'`, os clamps em `lib/src/util/clamps.dart` **não** sabem disso — eles só validam contra a registry global. O End_User vai ver "dark" temporariamente até trocar pelo `CoreConfigurator`. Isso é proposital: persistência respeita a registry da Library; o `VisualConfig` é editor-side.

### 4.11 `util/` — Sanitização compartilhada

```
util/
└── clamps.dart    clampFontScale, clampBackgroundColor, clampThemePreset, ...
```

Um arquivo só. Toda fronteira de input (codec, controller setters) chama uma dessas funções. Cada clamp:

1. Verifica se o input é válido.
2. Se sim, retorna como veio.
3. Se não, retorna o fallback documentado e chama `FlutterError.reportError` exatamente uma vez (para que logs em produção mostrem que houve correção).

## 5. Como tudo se conecta no runtime

Fluxo de uma tela típica:

```
1. main()
   └── runApp(CoreApp(visual: VisualConfig(...), home: MyHomePage()))

2. CoreApp.initState
   ├── cria CoreConfiguratorStateController(initialState, storage)
   └── dispara storage.read()  ──┐
                                 │
3. storage.read() chega          ▼
   ├── coreDeserializeConfiguratorState(json)  → aplica clamps
   └── controller.loadPersistedState(state)    → notifica InheritedNotifier
                                                  (sem reagendar escrita)

4. CoreApp.build
   ├── lê controller.state
   ├── resolveTheme(state, brightness) → ThemeData com CoreDesignTokens em extensions
   └── monta CoreInheritedVisualConfig > CoreInheritedState > MaterialApp
                                 │
5. MyHomePage.build               ▼
   ├── CoreDesignTokens.of(context)         → cores e tipografia
   ├── CoreBreakpointX.of(context)          → compact / medium / expanded / large
   └── CoreCard(...) ou CoreLayout(preset: classicFeed, slots: {...})

6. SettingsScreen.build (CoreConfigurator)
   ├── CoreInheritedState.of(context)        → controller (read+write)
   ├── CoreInheritedVisualConfig.of(context) → VisualConfig do developer
   └── para cada seção: switch na sub-config (Open/Curated/Locked) → renderiza ou skipa
```

Quando o End_User abre `CoreConfigurator` e arrasta o slider de fontScale:

```
7. Slider.onChanged(1.2)
   └── controller.setFontScale(1.2)
       ├── clampFontScale(1.2)               → 1.2 (já válido)
       ├── _setState(state.copyWith(...))
       │   ├── notifyListeners()             → InheritedNotifier rebuild
       │   └── _scheduleWrite()              → Timer(500ms) reagendado
       └── (após 500ms sem novas mudanças)
           └── storage.write(coreSerialize(state))

8. CoreApp rebuilda MaterialApp
   ├── novo ResolvedTheme com fontScale aplicado
   └── MediaQuery(textScaler: 1.2) propaga pra árvore inteira
```

## 6. O que **não** está coberto

- Property tests: as 44 sub-tasks `*` no `tasks.md` (com `glados`) foram puladas no MVP. As funções puras estão prontas para servir de oráculo quando essas suítes forem implementadas.
- Internacionalização: só `en` e `pt_BR` no MVP. O delegate cai para `en` em qualquer outro locale.
- Theming dinâmico via Material You: não suportado. A library exige presets explícitos (light, dark, highContrast ou custom).
- Animações entre presets: o `lerp` de `CoreDesignTokens` está implementado, mas o `MaterialApp` não dispara transição automática entre `themeData`s — Material faz crossfade simples.

## 7. Estendendo a library

| Quero...                                                  | Mexa em...                                                              |
|-----------------------------------------------------------|-------------------------------------------------------------------------|
| Adicionar um tema da marca                                | `CoreThemePreset.register(...)` no boot.                                |
| Adicionar um layout custom                                | Implementar `CoreLayoutPreset` e registrar; ou usar `CoreLayout(builder:)`. |
| Trocar o storage por backend remoto                       | Implementar `CoreStorageAdapter` e passar via `CoreApp(storage:)`.      |
| Adicionar um Generic_Component                            | Criar widget em `lib/src/components/` e exportar no barrel.             |
| Adicionar um locale                                       | Criar `core_localizations_<tag>.dart` + atualizar o delegate.           |
| Permitir que o usuário troque ícone                       | É domínio do Consumer_App — passar via slot do componente.              |
| Restringir o que o End_User pode editar no Configurator   | Passar `CoreApp(visual: VisualConfig(...))` com sub-configs `*Curated` ou `*Locked`. |
| Esconder a seção "Layout" do Configurator                 | `visual: VisualConfig(layout: LayoutLocked(preset: 'classic_feed'))`.   |

## 8. Glossário rápido

- **Token**: valor bruto (cor, espaçamento, raio).
- **Preset**: combinação curada de tokens com nome (`light`, `dark`, `classic_feed`, ...).
- **Custom_Theme**: tokens com sobrescritas pontuais sobre um preset base.
- **Layout_Preset**: estrutura de página (sidebar+content, master+detail, ...).
- **Generic_Component**: widget responsivo reutilizável (`CoreCard`, `CoreList`, ...).
- **Slot**: posição nomeada dentro de um componente ou layout (`appBar`, `body`, `actions`).
- **Configurator_State**: snapshot serializável de todas as preferências do End_User.
- **Visual_Config**: contrato imutável que o Consumer_Developer passa pro `CoreApp` declarando **o que** o End_User pode editar (sub-configs `*Open` / `*Curated` / `*Locked`).
- **Consumer_Developer**: quem usa a library no projeto dele. Tem acesso completo aos tokens, registries e configurações.
- **End_User**: quem usa o app que o Consumer_Developer construiu. Só edita o que o `VisualConfig` permite.
- **Clamp**: função que sanitiza um input para uma faixa válida e reporta substituições.

## 9. Histórico de simplificações

Esta seção documenta decisões deliberadas que reduziram a superfície da Library em relação ao design original. Cada item explica **o que** foi removido, **por que** foi removido e **o que recolocar** se a necessidade voltar.

### 9.1 Resíduo do `flutter create`

- **O que foi removido**: `lib/main.dart` (Hello World).
- **Motivo**: pacotes Flutter não têm `lib/main.dart`. O ponto de entrada público é o barrel `lib/core_frontend.dart`. O arquivo era só lixo do scaffold inicial.
- **Para recolocar**: não há motivo. Se um dia esse projeto virar um app standalone (em vez de uma library publicável), aí sim faz sentido.

### 9.2 Strings mágicas do `Layout_Mode` viraram enum

- **O que foi removido**: as constantes `coreLayoutModePreset = 'preset'` e `coreLayoutModeCustom = 'custom'`.
- **O que substitui**: `enum CoreLayoutMode { preset, builder }` em `lib/src/layout/core_layout_mode.dart`.
- **Motivo**: strings mágicas permitem `controller.setLayoutMode('presset')` (typo) passar pelo compilador. Com enum, o compilador valida.
- **Efeito colateral**: o setter `setLayoutMode` agora aceita `CoreLayoutMode` em vez de `String`. O codec serializa via `mode.name` (string `'preset'` ou `'builder'` no JSON, então persistência continua compatível com qualquer JSON antigo que use `'preset'`).
- **Para recolocar**: nunca. Esse refactor é puro ganho.

### 9.3 `CoreLayoutContext` virou `record` do Dart 3

- **O que foi removido**: classe `CoreLayoutContext` com 105 LOC, `==`, `hashCode`, `toString`, sub-arquivo dedicado.
- **O que substitui**: `typedef CoreLayoutContext = ({CoreBreakpoint breakpoint, CoreDesignTokens tokens, Map<String, Widget> slots})`.
- **Motivo**: records do Dart 3 já são imutáveis e têm igualdade estrutural. A classe duplicava o que a linguagem entrega de graça.
- **Para recolocar**: se alguma operação composta no `CoreLayoutContext` (ex.: helpers como `ctx.hasSlot('header')`) virar comum, vale promover de volta para classe — records são para dados, não para comportamento.

### 9.4 Three theme presets duplicados → um arquivo só

- **O que foi removido**: `theme/presets/light_preset.dart`, `dark_preset.dart`, `high_contrast_preset.dart` (cada um com ~110 LOC).
- **O que substitui**: `theme/presets/presets.dart` com a `_material3TypographyScale` `const` declarada uma vez e três funções `buildLight/Dark/HighContrastDesignTokens()` que compartilham a typography.
- **Motivo**: a typography era literalmente idêntica nos três arquivos — mais de 60 LOC de duplicação literal.
- **Para recolocar**: se algum preset precisar divergir na typography (ex.: `high_contrast` adotando pesos mais altos), aí o caminho é trocar a constante compartilhada por uma local na função. A consolidação não impede divergência futura.

### 9.5 Debounce migrado do `CoreConfigurator` para o controller

- **O que foi removido**: `CoreInheritedStorage` (InheritedWidget que propagava o `CoreStorageAdapter`); o `Timer` que vivia no `_CoreConfiguratorState`; o `didChangeDependencies` do configurador.
- **O que substitui**: o `CoreConfiguratorStateController` recebe `storage` no construtor e tem o `Timer` interno. Cada `_setState` chama `_scheduleWrite()` automaticamente. O `loadPersistedState` usa `persist: false` para não reagendar escrita após hidratar.
- **Motivo**: havia dois pontos cuidando da persistência (controller para o estado, configurator para o I/O). Concentrar tudo no controller:
  - Reduz `CoreApp` de 3 `InheritedWidget`s para 2.
  - Faz `CoreConfigurator` ser `StatelessWidget` (sem `Timer`, sem `_disposed`, sem listener manual).
  - Permite testar persistência sem montar widget tree (basta criar o controller com um `FakeStorageAdapter`).
- **Para recolocar**: não vejo razão. O controller é o agregador natural do estado + persistência.

### 9.6 `CoreCustomLayout` + `GenericComponentRegistry` removidos

- **O que foi removido**: `CoreCustomLayout`, `CoreSlot`, `GenericComponentRegistry`, `clampCustomLayout`, branch `customLayout` do `CoreLayout`, campo `customLayout` em `CoreConfiguratorState`, métodos `setCustomLayout`/`clearCustomLayout`. Cerca de 400 LOC e 2 arquivos.
- **O que substitui**: `CoreLayout(builder: (ctx, layoutCtx) => ...)` resolve o caso "preciso de algo custom".
- **Motivo**: a feature de "layouts dirigidos por dado" (descrever uma lista de slots com `componentId` e a Library renderiza via registry) é um caso de uso real (layouts vindos de backend), mas:
  - Não estava sendo usada em nenhum dos exemplos.
  - A barreira de entrada é alta para o developer mediano (registrar componentes, montar `CoreCustomLayout` em runtime, lidar com `componentId` inválido).
  - O `builder` cobre o uso "preciso de algo custom" sem cerimônia.
- **Para recolocar**: quando aparecer demanda real por layouts dirigidos por backend, traz de volta com escopo mais bem definido (provavelmente como pacote separado `core_frontend_dynamic_layouts`).

### 9.7 Migration `__schemaMajor` removida

- **O que foi removido**: chave `__schemaMajor` no JSON, validação de major version no `coreDeserializeConfiguratorState`, fallback para `defaults` em mismatch, `FlutterError.reportError` associado.
- **O que substitui**: nada. O codec lê o que conhece e usa defaults para campos ausentes (compat retroativo natural).
- **Motivo**: a Library é pré-publicação. Não há schema antigo no mundo — ninguém persistiu nada ainda. Migration faz sentido quando você quebra schema entre versões publicadas; antes da v1, é overhead.
- **Para recolocar**: na primeira release pública (v1.0.0). Antes de subir uma v2 com mudança quebrada, reintroduza:
  ```dart
  const int coreConfiguratorStateSchemaMajor = 1;
  // serialize: '__schemaMajor': coreConfiguratorStateSchemaMajor
  // deserialize: if (json['__schemaMajor'] != current) → defaults + report
  ```
  E publique notas de upgrade explicando a transição.

### 9.8 Resumo numérico

| Métrica           | Antes | Depois | Diff   |
|-------------------|-------|--------|--------|
| LOC em `lib/`     | 5.141 | 4.722  | −419   |
| Arquivos `.dart`  | 65    | 64     | −1     |
| `InheritedWidget` injetados pelo `CoreApp` | 3 | 2 | −1 |
| `lib/main.dart` resíduo | sim | não | — |
| Strings mágicas em código quente | 2 | 0 | — |

### 9.9 O que **não** foi simplificado (e por quê)

| Item                                       | Por que ficou                                                       |
|--------------------------------------------|----------------------------------------------------------------------|
| 7 sub-tipos de tokens separados            | Custom_Theme troca só cor sem perder typography. Boilerplate compensa. |
| Barrel `lib/core_frontend.dart`            | Convenção pub.dev. Move-se interno sem quebrar consumers.           |
| `VisualConfig` sealed classes              | É exatamente o tipo de "complexidade que se paga" — força decisão explícita. |
| `CoreApp` aceitar `builder`, `localizationsDelegates` | API pública de library precisa ser extensível.            |
| 5 seções do configurador separadas         | Mantém testabilidade individual e o `sections: [...]` opt-in.        |
| L10n com delegate + arquivos por locale    | Convenção Flutter. Outras línguas só plugam.                        |

### 9.10 Rodada "menos arquivos, sem perder clareza"

Esta rodada teve um objetivo claro: o usuário sentia a estrutura inflada para o que a Library efetivamente faz. A análise pasta-a-pasta apontou itens que eram pura **duplicação ou cerimônia**, não abstração útil. O critério de corte foi rígido:

> "Se a proposta troca código longo por uma abstração genérica que precisa de comentário pra entender, ela está aumentando complexidade — descartar."

7 ondas aplicadas, todas validadas com `flutter analyze --no-pub` (zero issues) e `flutter test --no-pub` (92/92 passando) entre cada uma:

| Onda | O que foi feito                                                                                              | Ganho                  |
|------|---------------------------------------------------------------------------------------------------------------|------------------------|
| 1    | Rollback do split do controller. Pasta `app/controller/` (6 arquivos) + `app/inherited.dart` consolidados em `app/state.dart` único. | −7 arquivos            |
| 2    | 9 barrels internos órfãos apagados (`app.dart`, `components.dart`, `configurator.dart`, `layout.dart`, `personalization.dart`, `responsive.dart`, `storage.dart`, `theme.dart`, `util.dart`). O barrel principal `lib/core_frontend.dart` exporta arquivo a arquivo, então os internos não tinham consumidor. | −9 arquivos            |
| 3    | Pasta `personalization/` (3 arquivos) eliminada. `font_scale.dart` → `util/clamps.dart`; `background_palette.dart` → `theme/`; `font_family.dart` removido (feature cortada). | −3 arquivos            |
| 4    | L10n consolidada: `core_localizations_en.dart` + `core_localizations_pt_br.dart` + delegate fundidos em `core_localizations.dart` único. Strings órfãs removidas (themeModeCustom, fontFamily*, accessibility*, contrastWarningBlocked, themePreset*). | −2 arquivos            |
| 5+8  | 4 seções do configurator (`theme_section`, `colors_section`, `font_section`, `layout_section`) consolidadas em `configurator/sections.dart`. O helper `_Label` que era duplicado 4x agora é único. Pasta `sections/` deletada. | −3 arquivos            |
| 6    | `storage/configurator_state_codec.dart` simplificado: 5 helpers verbosos (`_readOptionalString`, `_readString`, `_readDouble`, `_readBackgroundColor`, `_castStringKeyMap`) substituídos por casts diretos `(json[k] as Type?) ?? defaults.x`. `_readColorTokens` inlineado na sua única chamada. | 255 → 190 LOC          |
| 7    | 5 arquivos de presets de layout (`classic_feed.dart`, `hero_list.dart`, `dashboard_grid.dart`, `sidebar_content.dart`, `master_detail.dart`) + `preset_helpers.dart` consolidados em `layout/layout_presets.dart`. Os 3 helpers compartilhados ficaram privados no mesmo arquivo. Pasta `presets/` deletada. | −5 arquivos            |

#### O que **não** foi tocado nesta rodada (e por quê)

Quatro propostas iniciais foram **rejeitadas** pelo critério acima:

- **Unificar `VisualConfig` em flags booleanas** (`themeOpen: true, themeCurated: [...]`): perde a exaustividade de `switch (config) { ThemeOpen() ... ThemeCurated() ... }` e força o leitor a entender combinações inválidas em runtime. Sealed classes ficam.
- **Mesclar tipos de tokens semânticos** (ex.: `ColorTokens` + `BorderTokens` num `VisualTokens`): perde a propriedade "Custom_Theme troca só cor sem perder typography". Sub-tipos ficam.
- **Helper genérico de presets** (`PresetRegistry<T>` parametrizada): troca duas registries pequenas e legíveis (`CoreThemePreset`, `CoreLayoutPreset`) por uma classe genérica que precisa de doc para ler. Não vale.
- **Clamp genérico** (`clampOption<T>(value, allowed, fallback)`): os 3 clamps existentes são literais — `clampThemePreset`, `clampLayoutPreset`, `clampFontScale`. O nome explícito é mais legível que `clampOption`.

#### Métricas da rodada

| Métrica           | Antes da rodada | Depois | Diff           |
|-------------------|-----------------|--------|----------------|
| Arquivos `.dart`  | 69              | 44     | **−25 (−36%)** |
| LOC em `lib/`     | 4.791           | 4.457  | **−334 (−7%)** |
| Testes passando   | 92              | 92     | 0              |
| Issues no analyzer| 0               | 0      | 0              |
| API pública       | exportada por arquivo | idem | sem mudança |

A queda de LOC parece pequena (7%) comparada com a queda de arquivos (36%). É proposital: o objetivo não era reduzir linhas a qualquer custo, mas eliminar arquivos que existiam só para manter "uma classe por arquivo" sem que essa separação trouxesse benefício real (ex.: 5 presets de layout que compartilhavam 3 helpers e tinham 15-50 LOC cada).

#### Princípio que ficou explícito ao fim

Pasta separada faz sentido quando há **divergência futura provável** ou **acoplamento conceitual diferente**. As 4 seções do configurator caíram num arquivo só porque elas têm o mesmo papel (renderizar uma seção da UI), compartilham helpers e foram crescendo como cópias umas das outras. Já as 5 sub-classes de `ColorConfig`/`ThemeConfig`/`FontConfig`/`LayoutConfig` continuam em 4 arquivos porque cada uma representa um eixo conceitual independente (tema vs cor vs fonte vs layout) e juntar tudo num arquivo só obscureceria o contrato.
