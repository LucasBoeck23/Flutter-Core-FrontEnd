# Revisão de complexidade — `core_frontend/lib/`

Documento crítico. Lista o que está pesando o projeto **acima do que entrega**, com proposta de corte por item. Foco em **legibilidade e tamanho**, não em features.

> **Nota inicial autocrítica:** o refactor que acabamos de aplicar na pasta `app/` (split em 4 sub-controllers + facade + StateBus) adicionou **5 arquivos e 69 LOC** quando você pediu menos código. Ele resolve um problema real (controller monolítico de 240 LOC), mas o **custo foi maior que o benefício para o escopo dessa lib**. Esse refactor está na lista de candidatos ao rollback.

---

## Métricas de hoje

- **4.791 LOC** distribuídas em **69 arquivos**.
- A lib entrega: **5 widgets reutilizáveis + 1 configurator + 5 layout presets + 3 theme presets + 4 controles editáveis pelo End_User**.
- Razão LOC/feature: ~960 LOC por widget reutilizável. **Para comparação:** uma library Flutter focada (ex.: `material_color_utilities`, `flex_color_scheme` versão mínima) entrega features similares em ~1.500–2.000 LOC totais.
- **Estimativa do que essa funcionalidade precisaria sem boilerplate:** ~2.500–3.000 LOC. Estamos com ~50–90% de overhead.

---

## Os 10 maiores ofensores (ranqueados por dor)

### 1. 🔴 O refactor `app/controller/` que acabei de fazer

**Custo atual:** 6 arquivos (`_state_bus.dart`, `_theme_controller.dart`, `_colors_controller.dart`, `_font_controller.dart`, `_layout_controller.dart`, `core_configurator_state_controller.dart`), ~395 LOC.

**Problema:** quebrar o controller em sub-controllers é um padrão **caro** que faz sentido quando cada um tem 100+ LOC e mecânica própria. Aqui:

- `FontController` tem **1 setter de 4 linhas**
- `ColorsController` tem **1 setter de 4 linhas**
- `LayoutController` tem **2 setters de 4 linhas cada**
- `ThemeController` tem **6 setters** (esse aqui justifica relativamente)

E temos o `StateBus` + `Facade` + relay de notificações = 2 camadas de `ChangeNotifier` pro mesmo dado. Para 4 setters de uma linha cada, isso é cerimônia pura.

**Proposta:** **rollback completo**. Voltar pro controller único de 240 LOC com setters todos visíveis num arquivo. **Ganho:** −5 arquivos, −69 LOC, código com **1 ponto de leitura** em vez de 6.

---

### 2. 🔴 `VisualConfig` com 4 sealed classes × 3 variantes

**Custo atual:** 5 arquivos em `configurator/visual_config/` (`visual_config.dart` + 4 categorias), ~100 LOC.

**O que entrega:** desenvolvedor pode dizer que tema, cor, fonte e layout são `Open`/`Curated`/`Locked`.

**Por que está caro:**

- 12 classes públicas (4 categorias × 3 variantes) para 4 toggles de UI.
- 3 das 4 categorias têm shape **idêntico**: `Open()` / `Curated(presets: [...])` / `Locked(preset: ...)`.
- O switch consumer no `CoreConfigurator` repete o padrão "se Locked, não renderiza" 4 vezes.

**Proposta:** trocar por uma **única classe `VisualConfig`** com listas opcionais:

```dart
class VisualConfig {
  const VisualConfig({
    this.themePresets,            // null = todos; [] = nenhum (esconde seção)
    this.layoutPresets,
    this.fontScaleRange,
    this.backgroundPaletteByPreset, // null = palette default
    this.allowCustomColors = true,
    this.lockedThemePreset,         // se != null, força esse e esconde controle
    this.lockedLayoutPreset,
  });
}
```

**Trade-off:** menos type-safe (não tem mais `switch` exaustivo do compilador), mas **1 arquivo de ~30 LOC** em vez de 5 arquivos de 100 LOC.

**Ganho:** −4 arquivos, −60 LOC, API pública mais simples.

**Quando NÃO fazer:** se você acha que 12 classes de 5–10 LOC cada são mais legíveis que 1 classe com 7 campos opcionais. É discutível.

---

### 3. 🟠 7 sub-tipos de tokens separados

**Custo atual:** 9 arquivos em `design_tokens/` (~762 LOC), incluindo `core_design_tokens.dart` (192 LOC só de boilerplate `lerp`/`copyWith`/`==`).

**O que entrega:** Custom_Theme pode trocar só uma faceta (cores) sem repetir typography, spacing, etc.

**Por que está caro:** cada sub-tipo tem ~30 LOC de boilerplate (`==`, `hashCode`, `copyWith`, `toString`, `const constructor`). 7 sub-tipos × 30 LOC = 210 LOC só de boilerplate.

**Proposta:** **manter** estrutura, mas **gerar boilerplate** com `package:freezed` ou usar **records do Dart 3** onde possível. Cuidado: adicionar dependência (freezed + build_runner) é trade-off oposto ao que você quer (menos coisas).

**Alternativa real:** unificar tokens "pequenos" (border, radius, elevation, motion) em **1 sub-tipo `LayoutTokens`**. Os 4 são puro `double`/`Duration`, raramente customizados isoladamente.

```dart
class LayoutTokens {
  final double borderThin, borderMedium, borderThick;
  final double radiusS, radiusM, radiusL, radiusFull;
  final double elevationNone, elevationLow, elevationMedium, elevationHigh, elevationOverlay;
  final Duration motionFast, motionMedium, motionSlow;
  final Curve motionCurveStandard;
  // ...
}
```

**Ganho:** −3 arquivos (border, radius, elevation, motion → fundem em 1), ~−100 LOC. Custom_Theme perde a capacidade de trocar só `radius` sem tocar em `border`, mas em prática isso nunca foi pedido.

---

### 4. 🟠 Storage adapter abstrato + codec separado

**Custo atual:** 4 arquivos em `storage/` (~301 LOC), com `configurator_state_codec.dart` sozinho tendo **255 LOC** de JSON serialization para 8 campos.

**O que entrega:**
- Adapter abstrato → permite plugar Hive/Isar/backend remoto
- Codec puro → permite testar sem I/O

**Por que está caro:** o codec tem **muita defesa** contra JSON malformado (FormatException por campo, tipo-checking manual, recursão para tokens custom). Para 8 campos de configuração local:
- `themeMode` (4 enum values)
- `themePresetName` (string)
- `customTheme.colors` (16 cores hex)
- `backgroundColor` (hex)
- `fontScale` (double)
- `layoutMode` (2 enum values)
- `layoutPresetName` (string)

**Proposta:** simplificar o codec usando **`jsonEncode`/`jsonDecode` direto** com defaults nos campos faltantes. Eliminar:

- `_readOptionalString` / `_readString` / `_readDouble` / `_readBackgroundColor` (helpers redundantes que só fazem cast). Substituir por `(json['x'] as String?) ?? defaults.x`.
- `_readCustomTheme` / `_readColorTokens` / `_readColor` (recursão manual). Substituir por uma único método que serializa cores como `Map<String, String>`.

**Ganho estimado:** codec passa de **255 → ~120 LOC**.

Sobre o adapter: **manter**. A separação é boa.

---

### 5. 🟠 5 arquivos de layout preset, 4 deles repetem a mesma estrutura

**Custo atual:** 6 arquivos em `layout/presets/` (~291 LOC).

**Estrutura atual:**

```
preset_helpers.dart       (helpers comuns)
classic_feed.dart         (12 LOC, só chama buildCompactStack)
hero_list.dart            (62 LOC)
dashboard_grid.dart       (52 LOC)
sidebar_content.dart      (58 LOC)
master_detail.dart        (80 LOC)
```

**O que entrega:** 5 templates de página com regras específicas de breakpoint.

**Por que está caro:** 4 dos 5 (`hero_list`, `dashboard_grid`, `sidebar_content`, `master_detail`) seguem **estrutura idêntica**:

```dart
@override
Widget render(BuildContext context, CoreLayoutContext layoutCtx) {
  final slots = ...;
  if (!isWideBreakpoint(...)) return buildCompactStack(layoutCtx);
  return Padding(
    child: Column([
      header,
      Row([sidebar/master/etc, primary, secondary/detail]),
      footer,
    ])
  );
}
```

A única coisa que muda é **(a) quais slots olha; (b) os flexes do Row**.

**Proposta:** consolidar em um único arquivo `layout_presets.dart` com 5 funções top-level. `classic_feed` vira **uma referência ao próprio `buildCompactStack`** (não classe).

```dart
// Tudo em layout_presets.dart, ~150 LOC
final class HeroListLayoutPreset extends CoreLayoutPreset { ... }
final class DashboardGridLayoutPreset extends CoreLayoutPreset { ... }
final class SidebarContentLayoutPreset extends CoreLayoutPreset { ... }
final class MasterDetailLayoutPreset extends CoreLayoutPreset { ... }
final class ClassicFeedLayoutPreset extends CoreLayoutPreset {
  Widget render(BuildContext context, CoreLayoutContext layoutCtx)
      => buildCompactStack(layoutCtx);
}
```

**Ganho:** −5 arquivos, −1 subpasta, **mesma LOC** (consolidada). Maior ganho é navegabilidade — todos os presets visíveis num arquivo.

**Mais agressivo:** abstrair as 4 estruturas idênticas num **builder genérico** que recebe `(slotsForRow, flex)`:

```dart
Widget _buildSplitPreset({
  required CoreLayoutContext ctx,
  required List<({String slot, int flex})> rowSlots,
  required List<String> stackedAroundOrder,
}) { ... }

// Cada preset vira ~10 LOC
```

**Ganho extra:** −80 LOC só nos presets.

---

### 6. 🟡 4 seções do Configurator com padrão repetitivo

**Custo atual:** 4 arquivos em `configurator/sections/` (~587 LOC). Maior é `colors_section.dart` (288 LOC).

**O que entrega:** UI de cada seção do Configurator (theme, colors, font, layout).

**Por que está caro:**

- Cada seção tem `_Label` privado **idêntico** (4 cópias do mesmo widget de 13 LOC = 52 LOC duplicados).
- Cada seção lê `controller.state.X` direto (acoplamento) e chama `controller.setX(...)`.
- `colors_section.dart` tem **4 widgets privados** (`_Label`, `_ContrastWarningBanner`, `_ColorSwatch`, `_CustomColorRow`) num arquivo só.

**Proposta de mínimo esforço:** mover `_Label` para `core_configurator.dart` ou `slots.dart` como widget **público compartilhado** (`SectionLabel`). Reduz duplicação imediata.

**Ganho:** −40 LOC.

**Proposta mais agressiva:** consolidar todas as seções em **1 arquivo** `configurator_sections.dart` (~600 LOC). Vai contra "arquivos curtos por responsabilidade", mas casa com a realidade — as 4 seções só existem no contexto do `CoreConfigurator` e nunca seriam usadas isoladas.

**Ganho:** −3 arquivos, mesma LOC.

---

### 7. 🟡 Pasta `personalization/` com só 2 arquivos órfãos

**Custo atual:** 3 arquivos em `personalization/` (`background_palette.dart`, `font_scale.dart`, barrel órfão), ~69 LOC.

**Por que existe:** sobra histórica. A pasta foi criada quando havia `font_family.dart` + `accessibility` + outras coisas. Hoje virou carcaça.

**Proposta:**
- `font_scale.dart` → fundir em `util/clamps.dart` (já tem clamps)
- `background_palette.dart` → mover pra `theme/presets/presets.dart` (palettes por preset = conceito de tema)
- Apagar pasta inteira

**Ganho:** −3 arquivos, −1 pasta.

---

### 8. 🟡 9 barrels internos órfãos

**Custo atual:** 59 LOC distribuídas em 9 arquivos.

**Por que existe:** convenção de "cada pasta tem um barrel". Mas o barrel principal `lib/core_frontend.dart` exporta arquivo a arquivo, não passa pelos barrels internos. Eles **nunca são consumidos**.

**Proposta:** apagar.

**Ganho:** −9 arquivos, −59 LOC. **Risco zero.**

---

### 9. 🟡 `clampLayoutPreset` / `clampThemePreset` / `clampFontFamily` / `clampBackgroundColor` — 4 funções com mesma estrutura

**Custo atual:** `util/clamps.dart` (~74 LOC), 4 funções com padrão idêntico.

**Estrutura repetida em cada uma:**

```dart
String clampX(String name) {
  if (validList.contains(name)) return name;
  const fallback = 'something';
  _reportClamp(field: 'x', original: name, clamped: fallback, message: '...');
  return fallback;
}
```

**Proposta:** uma única função genérica:

```dart
T clampToList<T>(T value, List<T> allowed, T fallback, String fieldName) {
  if (allowed.contains(value)) return value;
  _reportClamp(...);
  return fallback;
}
```

E os call-sites passam a chamar `clampToList(name, CoreThemePreset.list(), 'light', 'themePresetName')`.

**Ganho:** −30 LOC, 1 função genérica em vez de 4 específicas.

**Custo:** call-sites ficam menos auto-documentados.

---

### 10. 🟢 L10n com 3 arquivos

**Custo atual:** 3 arquivos em `configurator/l10n/`, ~270 LOC.

**Avaliação:** padrão correto do Flutter para libs publicáveis. Não simplificar.

**Limpeza menor:** as strings órfãs de `fontFamily*` e `accessibility*` que sobraram ainda existem no abstract + 2 impls. **Limpar.** −60 LOC sem arquivos a menos.

---

## Resumo das oportunidades

| Item | Arquivos | LOC | Risco | Ganho real |
|---|---|---|---|---|
| 1. Rollback do refactor `app/controller/` | −5 | −69 | nulo | alto: 1 ponto de leitura de novo |
| 2. Unificar `VisualConfig` em 1 classe | −4 | −60 | médio: muda API pública | alto: API pública mais simples |
| 3. Mesclar tokens border+radius+elevation+motion em 1 | −3 | −100 | médio: muda API pública | médio |
| 4. Simplificar codec | 0 | −135 | baixo | médio |
| 5. Consolidar 5 layout presets em 1 arquivo | −5 | −0 | nulo | alto: navegabilidade |
| 5b. Generalizar `_buildSplitPreset` helper | 0 | −80 | baixo | médio |
| 6. Mover `_Label` pra widget compartilhado | 0 | −40 | nulo | baixo |
| 6b. Consolidar 4 sections em 1 arquivo | −3 | 0 | nulo | médio |
| 7. Apagar pasta `personalization/` | −3 | 0 | baixo | alto: conceito morto morre |
| 8. Apagar 9 barrels órfãos | −9 | −59 | nulo | médio: navegabilidade |
| 9. Generalizar clamps em 1 função | 0 | −30 | baixo | baixo |
| 10. Limpar strings órfãs de l10n | 0 | −60 | nulo | baixo |

**Total se aplicar tudo:** **−32 arquivos, −633 LOC**, sem perder feature nenhuma.

**Estado projetado:** ~37 arquivos, ~4.158 LOC. Comparado aos 69 / 4.791 atuais, isso é **−46% arquivos, −13% LOC**.

A maior parte do ganho não é em LOC absoluta, é em **número de arquivos**, **profundidade de pastas** e **número de pontos onde você precisa olhar para entender o fluxo**.

---

## O que **NÃO** mudaria

| Item | Por que ficar |
|---|---|
| `core_app.dart` | É a cola, faz uma coisa só. |
| `CoreCard`/`CoreList`/`CoreCarousel`/`CoreGrid`/`CoreAppShell` | Cada um é responsabilidade visual distinta. Já são tamanho razoável. |
| `theme_resolver.dart` | Função pura central. Tamanho coerente com responsabilidade. |
| `core_theme_preset.dart` | Registry simples. Pequeno o suficiente. |
| L10n com delegate + arquivos por locale | Convenção Flutter. Adicionar locale novo é trivial. |

---

## Recomendação final, ranqueada por custo-benefício

Se você tiver **30 minutos**, faça só:
1. Rollback do refactor `app/controller/` (−5 arquivos, ganho enorme).
2. Apagar 9 barrels órfãos (−9 arquivos).
3. Apagar pasta `personalization/` (−3 arquivos).

**Total: −17 arquivos**, sem mexer em API pública. Já é um ganho perceptível.

Se tiver **2 horas**, soma:

4. Consolidar 5 layout presets em 1 arquivo.
5. Consolidar 4 configurator sections em 1 arquivo.
6. Limpar strings órfãs de l10n.

**Total: −22 arquivos, −60 LOC.**

Se tiver **meio dia** e quiser API pública mais simples:

7. Unificar `VisualConfig` em 1 classe (quebra API atual mas torna mais simples).
8. Simplificar codec.

**Total: −26 arquivos, −255 LOC, API pública trocada.**

---

## Crítica honesta sobre como chegamos aqui

Olhando em retrospecto, alguns dos arquivos vieram de:

- **MVP gerado por subagentes** que cumpriram o spec literalmente (1 arquivo por requisito), em vez de consolidar onde fazia sentido.
- **Refactors meus que erraram a direção** (split do controller ontem foi exatamente isso — você já tinha pedido menos código).
- **Obsessão com "encapsulamento"** que se traduziu em criar arquivos privados (`_xxx.dart`) para coisas que poderiam ser private members num arquivo só.

A lib hoje está OK. Funciona, passa nos testes, tem analyzer limpo. Mas **carrega o peso de sua história, não da sua função**. Cortar 30+ arquivos sem perder funcionalidade é a forma mais honesta de admitir que algumas decisões intermediárias não envelheceram bem.
