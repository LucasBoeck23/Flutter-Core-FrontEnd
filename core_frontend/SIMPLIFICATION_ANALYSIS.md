# Análise de simplificação — `core_frontend/lib/`

Documento somente de análise. Não toca em código. Lista oportunidades de simplificação por pasta, com tamanho e impacto.

---

## Visão geral atual

- **Total:** 4.722 LOC em 64 arquivos `.dart` (sem contar `core_frontend.dart`).
- **Pastas:** 10 dentro de `lib/src/`.
- **Barrels internos:** 8 (`app.dart`, `components.dart`, `configurator.dart`, `design_tokens.dart`, `layout.dart`, `personalization.dart`, `responsive.dart`, `storage.dart`, `theme.dart`, `util.dart`) + o barrel principal `lib/core_frontend.dart`.
- **Maior arquivo:** `colors_section.dart` (288 LOC). **Menor:** `core_layout_mode.dart` e `core_theme_mode.dart` (1 enum cada, 2 LOC).

A library tem boa decomposição conceitual mas **paga muito em ergonomia**: 8 barrels internos, sealed classes para configurações de 4 categorias (3 das quais idênticas em forma), `*Open`/`*Curated`/`*Locked` repetidos por categoria. Os "4 configs" que você cita realmente carregam custo desproporcional.

---

## Pasta a pasta

### 1. `app/` — 4 arquivos, 417 LOC

```
app.dart                           8 LOC   barrel interno
core_app.dart                    141 LOC   widget raiz
core_inherited_state.dart        243 LOC   controller + InheritedNotifier
core_inherited_visual_config.dart 25 LOC   InheritedWidget separado
```

**Observações:**

- `app.dart` é um barrel interno **não usado** pelo barrel principal `lib/core_frontend.dart`. Pode ser apagado.
- `core_inherited_visual_config.dart` poderia morar dentro de `core_inherited_state.dart` ou virar um campo do próprio `CoreInheritedState`. A separação física não traz benefício — ambos são propagados pelo mesmo `CoreApp`, sempre juntos.
- `core_inherited_state.dart` tem **3 responsabilidades**: define o controller (`CoreConfiguratorStateController`), define o `InheritedNotifier` que o expõe, e define helpers privados de contraste (`_computeContrastWarnings`, `_syncBackground`, `_activePaletteName`). Os helpers de contraste/preset são lógica de domínio que faria mais sentido em `theme/` ou junto do controller mas em arquivos separados. Hoje misturado a 243 LOC fica denso.
- O controller carrega ~15 setters, cada um faz `clamp + setState`. Padrão repetitivo. Poderia ser uma `Map<Field, ClampFn>` mas não compensa (ganho marginal vs legibilidade).

**Simplificações claras (sem perda):**

1. Apagar `app.dart` (barrel interno órfão). **−8 LOC, −1 arquivo.**
2. Mesclar `core_inherited_visual_config.dart` em `core_inherited_state.dart`. **−1 arquivo.**

**Conclusão:** **−2 arquivos**. Sem refactor pesado, ganho real é arrumação.

---

### 2. `components/` — 7 arquivos, 887 LOC

```
components.dart           6 LOC    barrel interno
core_app_shell.dart    262 LOC    scaffold adaptativo
core_card.dart         264 LOC    card com 6 slots
core_carousel.dart      73 LOC    carrossel horizontal
core_grid.dart          49 LOC    grid 2/4/8/12
core_list.dart         197 LOC    lista 1/2/3/4 colunas
slots.dart              36 LOC    Semantics helpers
```

**Observações:**

- `components.dart` está incompleto: re-exporta 4 dos 5 componentes (falta `CoreList`). Está **dessincronizado com o barrel principal**. Bug latente.
- `slots.dart` tem 36 LOC com 2 funções (`wrapSlot`, `assembleSlots`). Funções são curtas. Poderia virar parte do `core_card.dart` (único consumer relevante depois da limpeza), mas mantém-se OK como utility.
- Os 5 componentes têm tamanhos coerentes com responsabilidade. Nada para mesclar — cada um é um widget independente.
- `core_card.dart` (264 LOC) tem `_CoreCardLayout` (state interno de layout) que tomou ~80 LOC. Separação faz sentido.
- **Cada componente reimplementa "padding por breakpoint" manualmente** (switch case repetido em `_resolvePadding` em vários arquivos). Já existe `CoreResponsive<T>` em `responsive/` que faria isso de forma genérica. Os componentes não usam.

**Simplificações claras:**

1. Apagar `components.dart` (barrel interno desatualizado e órfão). **−6 LOC, −1 arquivo.**
2. Os componentes poderiam usar `CoreResponsive<double>` em vez de `_resolvePadding` privado, mas é refactor de mecanismo, não de superfície.

**Conclusão:** **−1 arquivo**. Pasta está bem dimensionada.

---

### 3. `configurator/` — 14 arquivos, 1.099 LOC

```
configurator.dart                        6 LOC    barrel interno
core_configurator.dart                 150 LOC    widget agregador
core_configurator_state.dart            97 LOC    estado imutável

l10n/
  core_localizations.dart               77 LOC    abstract + delegate
  core_localizations_en.dart            96 LOC    strings inglês
  core_localizations_pt_br.dart         97 LOC    strings pt-BR

sections/
  colors_section.dart                  288 LOC    swatches + custom + warnings
  font_section.dart                     75 LOC    slider de scale
  layout_section.dart                   99 LOC    dropdowns
  theme_section.dart                   125 LOC    segmented + switch + reset

visual_config/
  visual_config.dart                    20 LOC    raiz
  theme_config.dart                     17 LOC    sealed Theme*
  color_config.dart                     17 LOC    sealed Colors*
  font_config.dart                      29 LOC    sealed Font* + ScaleRange
  layout_config.dart                    17 LOC    sealed Layout*
```

**Esta é a pasta mais inflada. Aqui mora a maior oportunidade.**

**Observações sobre `visual_config/`:**

- 5 arquivos para algo que tem padrão **idêntico** em 3 das 4 categorias:
  - `ThemeConfig` = `Open | Curated(presets:[]) | Locked(preset:)`
  - `LayoutConfig` = `Open | Curated(presets:[]) | Locked(preset:)`
  - `ColorConfig` = `Open | Curated(paletteByPreset:{}) | Locked`
  - `FontConfig` = `Open | Curated(scaleRange:) | Locked`
- Os shapes são quase iguais. Theme e Layout são literalmente o mesmo padrão duas vezes. Poderiam compartilhar uma `RegistryConfig<String>` genérica mas com nomes específicos.
- A separação física em 5 arquivos **só faz sentido se cada categoria tivesse ~50-100 LOC**. Hoje cada um tem 17-29 LOC. Total: 100 LOC distribuídos em 5 arquivos.
- **Proposta:** consolidar em **um único** `visual_config.dart` com todas as sealed classes + `VisualConfig`. Total: ~120 LOC num só lugar. Continua exportável fragmentado se quiser, mas o arquivo único é fácil de ler.

**Observações sobre `sections/`:**

- 4 arquivos, 587 LOC. Cada seção é um StatelessWidget com lógica específica. Faz sentido separar.
- `colors_section.dart` (288 LOC) tem **muito código auxiliar privado** (`_ContrastWarningBanner`, `_ColorSwatch`, `_CustomColorRow`). 4 widgets privados num arquivo só. OK pelo escopo coeso (todos sobre cores), mas é o maior arquivo da lib.

**Observações sobre `core_configurator.dart`:**

- 150 LOC, 80 dos quais são o `switch` que despacha pra cada seção. Fica repetitivo (5x o mesmo padrão `if locked → null else SectionFrame(...)`).
- `_buildSection` retorna `Widget?` e o caller filtra null. Funciona mas é deselegante.

**Observações sobre `l10n/`:**

- 3 arquivos, 270 LOC. Padrão consagrado do Flutter (`abstract` + 1 arquivo por locale + delegate). Não simplificaria — qualquer outra abordagem é pior em pacote publicável. **Manter.**
- Mas: tem strings **órfãs** de fontes/acessibilidade que ficaram após a remoção (ex.: `fontFamilyLabel`, `accessibilitySectionTitle`). Sem uso. **Limpar essas strings.** −20 a −30 LOC por locale.

**Simplificações claras:**

1. Apagar `configurator.dart` (barrel interno órfão). **−6 LOC, −1 arquivo.**
2. Consolidar `visual_config/` em **1 arquivo** (`visual_config.dart`). **−4 arquivos, mesma LOC, mesma API pública.**
3. Limpar strings órfãs de l10n (font family, accessibility). **−40 a −60 LOC.**

**Conclusão:** **−5 arquivos, ~−50 LOC, sem perda de funcionalidade.** Maior ganho de organização da lib.

---

### 4. `design_tokens/` — 9 arquivos, 762 LOC

```
design_tokens.dart           9 LOC   barrel
border_tokens.dart          44 LOC
color_tokens.dart          131 LOC   16 cores semânticas
core_design_tokens.dart    192 LOC   agregador + lerp
elevation_tokens.dart       61 LOC
motion_tokens.dart          55 LOC
radius_tokens.dart          50 LOC
spacing_tokens.dart         68 LOC
typography_tokens.dart      99 LOC
```

**Observações:**

- 7 sub-tipos + 1 agregador. Cada sub-tipo tem `const` + `copyWith` + `==` + `hashCode`. Boilerplate clássico de imutável.
- Cada sub-tipo separado **faz sentido** porque permite Custom_Theme trocar só uma faceta (ex.: cores) sem perder o resto. Já discutimos isso na ARCHITECTURE.
- O barrel `design_tokens.dart` exporta 9 arquivos. É consumido por `core_theme_preset.dart`, `core_design_tokens.dart`, `theme_resolver.dart`, etc. **Esse barrel é útil e é usado.** Manter.
- `core_design_tokens.dart` (192 LOC) tem o `lerp` que interpola 7 sub-tipos. Boilerplate inerente — não simplifica sem perder funcionalidade.

**Simplificações limitadas:**

- Poderia mesclar tokens "pequenos" (border, radius, elevation, motion) em um só `dimension_tokens.dart`. Ganha-se 4 arquivos mas perde-se a noção semântica que torna `Custom_Theme` bom. **Não recomendo.**
- Em vez de `==`, `hashCode`, `copyWith` manuais (~30 LOC por sub-tipo), poderia usar `package:freezed` ou records. Mas adicionar dependência não vale a pena para uma lib que vende imutabilidade própria.

**Conclusão:** **0 arquivos a remover**. Pasta tem custo justificado.

---

### 5. `layout/` — 11 arquivos, 461 LOC

```
layout.dart                       11 LOC   barrel
core_layout.dart                  95 LOC   widget dispatcher
core_layout_context.dart           9 LOC   typedef record
core_layout_mode.dart              2 LOC   enum
core_layout_preset.dart           51 LOC   classe abstrata + registry

presets/
  classic_feed.dart               12 LOC   só chama buildCompactStack
  dashboard_grid.dart             52 LOC
  hero_list.dart                  62 LOC
  master_detail.dart              80 LOC
  preset_helpers.dart             59 LOC   helpers compartilhados
  sidebar_content.dart            58 LOC
```

**Observações:**

- `core_layout_mode.dart` tem **uma única linha de enum**. Fica perdido em arquivo próprio. Poderia entrar no `core_layout.dart`.
- `core_layout_context.dart` tem **só um typedef de record**. Mesma situação.
- `classic_feed.dart` tem 12 LOC fazendo basicamente nada — apenas chama `buildCompactStack`. Os outros presets têm lógica real, mas esse é redundante.
- `preset_helpers.dart` (59 LOC) é puro utility consumido pelos presets. Poderia ser parte de `core_layout_preset.dart` mas a separação ajuda os presets a ficarem enxutos.
- O barrel `layout.dart` é **órfão também** (verificar — `core_frontend.dart` exporta arquivo a arquivo, não via barrel interno).

**Simplificações claras:**

1. Apagar `layout.dart` (barrel órfão). **−11 LOC, −1 arquivo.**
2. Mover `CoreLayoutMode` (enum) para dentro de `core_layout.dart`. **−1 arquivo.**
3. Mover typedef `CoreLayoutContext` para dentro de `core_layout_preset.dart` (consumer principal) ou `core_layout.dart`. **−1 arquivo.**
4. Mover `ClassicFeedLayoutPreset` para `preset_helpers.dart` ou inline em `core_layout_preset.dart` — não justifica arquivo próprio com 12 LOC. **−1 arquivo.**

**Conclusão:** **−4 arquivos**, mesma funcionalidade. Pasta `presets/` ficaria com 4 arquivos só dos presets que têm lógica real.

---

### 6. `personalization/` — 3 arquivos, 69 LOC

```
personalization.dart       4 LOC   barrel
background_palette.dart   43 LOC   palettes por preset
font_scale.dart           22 LOC   const + clamp pure function
```

**Observações:**

- Pasta minúscula. Só sobrou `background_palette` e `font_scale` depois da remoção de fontFamily.
- `font_scale.dart` (22 LOC) é literalmente 4 const + 1 função. Poderia entrar no `clamps.dart` (`util/`) ou no `theme_resolver.dart` (único consumer real).
- `background_palette.dart` (43 LOC) é mais consistente — mantém um Map estático por preset. Poderia entrar em `theme/presets/presets.dart` (compartilha o conceito de "preset").
- A pasta inteira poderia desaparecer:
  - `font_scale.dart` → `util/clamps.dart`
  - `background_palette.dart` → `theme/presets/presets.dart`
  - `personalization.dart` → deletado

**Simplificações claras:**

1. Mover `font_scale.dart` pra `util/` ou inline no theme_resolver. Funções e consts.
2. Mover `background_palette.dart` pra `theme/presets/`.
3. Apagar a pasta `personalization/` inteira.

**Conclusão:** **−3 arquivos, −1 pasta inteira.** Conceito "personalization" desapareceu da lib quando você removeu fontFamily/accessibility. Sobrou só carcaça.

---

### 7. `responsive/` — 3 arquivos, 79 LOC

```
responsive.dart        3 LOC   barrel
core_breakpoint.dart  26 LOC   enum + função pura
core_responsive.dart  50 LOC   data class CoreResponsive<T>
```

**Observações:**

- Tamanho coerente. Cada arquivo tem uma responsabilidade clara.
- `responsive.dart` (barrel interno) **é órfão** também — `core_frontend.dart` exporta direto.
- Poderia consolidar tudo em um arquivo só `responsive.dart` com 76 LOC (enum + função + data class). Os 3 conceitos (breakpoint, função pura, responsive value) estão fortemente acoplados.

**Simplificações claras:**

1. Consolidar tudo em um único arquivo `core_responsive.dart` ou `responsive.dart`. **−2 arquivos.**

**Conclusão:** **−2 arquivos** sem perda. Pasta vira essencialmente "1 arquivo".

---

### 8. `storage/` — 4 arquivos, 301 LOC

```
storage.dart                                  4 LOC   barrel
configurator_state_codec.dart               255 LOC   serialize/deserialize JSON
core_storage_adapter.dart                     7 LOC   abstract class
core_shared_preferences_storage_adapter.dart 35 LOC   default impl
```

**Observações:**

- `core_storage_adapter.dart` (7 LOC) é só uma classe abstrata. Poderia entrar no `configurator_state_codec.dart` ou no `core_app.dart`.
- `core_shared_preferences_storage_adapter.dart` (35 LOC) é a implementação default. Faz sentido separar do protocolo.
- `configurator_state_codec.dart` (255 LOC) é o coração do storage. Funções puras, sem dependência de I/O. Está bem do tamanho.
- `storage.dart` (barrel) é órfão.

**Simplificações:**

1. Apagar `storage.dart` (barrel órfão). **−4 LOC, −1 arquivo.**
2. Mesclar `core_storage_adapter.dart` (protocolo) com `core_shared_preferences_storage_adapter.dart` (impl). Os dois compõem a noção "storage". **−1 arquivo.**
3. Alternativa mais conservadora: deixar como está (separação protocolo/impl é boa prática).

**Conclusão recomendada:** **−1 arquivo** (só apagar barrel). Manter protocolo separado da impl ajuda quem quer plugar storage custom.

---

### 9. `theme/` — 6 arquivos, 326 LOC

```
theme.dart                  10 LOC   barrel
contrast.dart               26 LOC   relativeLuminance + contrastRatio
core_theme_mode.dart         2 LOC   enum 1 linha
core_theme_preset.dart      80 LOC   registry
theme_resolver.dart        108 LOC   função pura (state, brightness) → ThemeData
presets/
  presets.dart             100 LOC   3 builders + TextTheme compartilhada
```

**Observações:**

- `core_theme_mode.dart` é **uma linha de enum**. Não justifica arquivo próprio. Poderia entrar em `theme_resolver.dart` ou `core_theme_preset.dart`.
- `contrast.dart` (26 LOC) é puro: 2 funções e 1 helper privado. Vai bem como está, mas pequeno.
- `theme.dart` (barrel) é órfão (igual outros).
- `theme_resolver.dart` é o ponto chave: consome state + tokens, produz ThemeData. Está bem dimensionado.
- `presets/presets.dart` (100 LOC) tem 3 builders. **A pasta `presets/` só tem 1 arquivo.** Poderia subir 1 nível e virar `theme/theme_presets.dart`.

**Simplificações claras:**

1. Apagar `theme.dart` (barrel órfão). **−10 LOC, −1 arquivo.**
2. Mover enum `CoreThemeMode` pra dentro de `theme_resolver.dart` (consumer principal). **−1 arquivo.**
3. Subir `presets/presets.dart` pra `theme/theme_presets.dart` e apagar a subpasta. **−1 pasta** (não −1 arquivo).

**Conclusão:** **−2 arquivos, −1 subpasta.**

---

### 10. `util/` — 2 arquivos, 81 LOC

```
util.dart       7 LOC   barrel
clamps.dart    74 LOC   4 funções de sanitização
```

**Observações:**

- `util.dart` é barrel, óbvio.
- `clamps.dart` tem 4 clamps + função privada `_reportClamp`. Poderia receber `clampFontScale` (que está em `personalization/font_scale.dart`).
- A pasta inteira é "1 arquivo de utilidades". Pode permanecer assim.

**Simplificações claras:**

1. Apagar `util.dart` (barrel órfão). **−7 LOC, −1 arquivo.**
2. Trazer `font_scale.dart` da pasta `personalization/` pra cá (consolidar todos os clamps + consts num lugar).

**Conclusão:** **−1 arquivo, +1 vindo de `personalization/`.** Pasta `util/` continua com 1 arquivo principal.

---

### 11. Barrel principal: `lib/core_frontend.dart` — 79 LOC

**Observações:**

- Re-exporta arquivo a arquivo (não via barrels internos). Lista de 30+ exports.
- **É a única forma idiomática de barrel público pra pacote pub.dev.** Não simplifica.
- O fato de `lib/core_frontend.dart` exportar arquivo a arquivo torna **todos os barrels internos `*.dart` órfãos**. Deveriam ser apagados.

---

## Inventário consolidado de barrels órfãos

Estes arquivos **existem mas não são consumidos** pelo barrel principal nem por outros arquivos da lib:

| Arquivo | LOC |
|---|---|
| `app/app.dart` | 8 |
| `components/components.dart` | 6 |
| `configurator/configurator.dart` | 6 |
| `layout/layout.dart` | 11 |
| `personalization/personalization.dart` | 4 |
| `responsive/responsive.dart` | 3 |
| `storage/storage.dart` | 4 |
| `theme/theme.dart` | 10 |
| `util/util.dart` | 7 |
| **Total** | **59 LOC, 9 arquivos** |

**Recomendação:** apagar os 9. São puro lixo arquitetural.

`design_tokens/design_tokens.dart` (9 LOC) **NÃO é órfão** — é importado por `core_theme_preset.dart` e outros que precisam de todos os 7 sub-tipos juntos. Manter.

---

## Resumo das oportunidades por impacto

### 🟢 Limpeza pura (sem mudar API pública)

| Ação | Arquivos removidos | Risco |
|---|---|---|
| Apagar 9 barrels internos órfãos | −9 | nulo |
| Limpar strings órfãs de l10n (font family, accessibility) | 0 (−40-60 LOC) | nulo |
| Mover enum `CoreThemeMode` pra dentro de `theme_resolver.dart` | −1 | nulo |
| Mover enum `CoreLayoutMode` pra dentro de `core_layout.dart` | −1 | nulo |
| Mover typedef `CoreLayoutContext` pra dentro de `core_layout_preset.dart` | −1 | nulo |
| Inline `ClassicFeedLayoutPreset` em `core_layout_preset.dart` (12 LOC stub) | −1 | nulo |

**Total: −13 arquivos, ~−100 LOC. Zero refactor de API pública.**

### 🟡 Reorganização (move código mas não muda API pública)

| Ação | Resultado | Risco |
|---|---|---|
| Consolidar `configurator/visual_config/` (5 arquivos) em 1 só | −4 arquivos | baixo |
| Consolidar `responsive/` (2 arquivos + barrel órfão) em 1 só | −2 arquivos | baixo |
| Mover `personalization/font_scale.dart` → `util/clamps.dart` | −1 arquivo | baixo |
| Mover `personalization/background_palette.dart` → `theme/presets/` | −1 arquivo | baixo |
| Apagar pasta `personalization/` inteira (depois das 2 movidas + barrel órfão) | −1 pasta | baixo |
| Subir `theme/presets/presets.dart` pra `theme/theme_presets.dart` | −1 subpasta | nulo |
| Mesclar `core_inherited_visual_config.dart` em `core_inherited_state.dart` | −1 arquivo | baixo |

**Total: −9 arquivos, −2 pastas/subpastas, mesma API pública.**

### 🔴 Refactor estrutural (muda API mas não funcionalidade)

| Ação | Resultado | Risco |
|---|---|---|
| Trocar 4 sealed classes de visual config por 1 genérica `RegistryConfig<T>` | −60-80 LOC | médio |
| Substituir 7 sub-tipos de tokens por 1 estrutura única (records ou map) | −400 LOC | alto, perde Custom_Theme bonito |
| Componentes consumirem `CoreResponsive<double>` em vez de `_resolvePadding` privado | −40 LOC | médio |

Não recomendo fazer agora. São refactors de **mecanismo** — viraríamos noites perseguindo regressões em troca de pouco ganho.

---

## Estado final estimado se aplicarmos 🟢 + 🟡

**Antes:** 64 arquivos, 4.722 LOC, 10 pastas em `lib/src/`.
**Depois:** ~42 arquivos, ~4.580 LOC, 8 pastas em `lib/src/`.

Diferença: **−22 arquivos (−34%), −140 LOC (−3%), −2 pastas.**

A maior mudança é na **navegabilidade**, não no peso. A lib hoje tem muitos arquivos minúsculos (1-30 LOC) que distraem. Concentrar enums, typedefs e pequenos utilitários nos arquivos que os consomem deixa o código mais legível.

---

## Pontos de atenção que não são "simplificação" mas valem mexer junto

1. **`components/components.dart` está dessincronizado** (não inclui `CoreList`). Bug latente.
2. **`fontFamily` ainda é referenciado em strings de l10n** mesmo após a remoção. Strings órfãs.
3. **`accessibility*` ainda é referenciado em strings de l10n.** Mesma coisa.
4. **`l10n` strings de Configurator não foram limpas após `accessibility_section` ser removido** (ex.: `accessibilitySectionTitle`, `resetAllConfirmTitle`, `resetAllConfirmMessage`). Esta última agora é usada pelo botão "Redefinir tudo" no `theme_section`, então existe consumer. As outras viraram lixo.
5. **`configurator_state_codec.dart` ainda serializa `fontScale`** — OK, ainda existe — **mas não há mais campo `fontFamily`** no state. Verificar se sumiu do codec também (se sim, ok, remover não é simplificação, é limpeza de inconsistência).

---

## Recomendação final

Se for fazer um único pull "limpeza de arquitetura" agora:

1. Apagar os 9 barrels internos órfãos (decisão trivial).
2. Apagar a pasta `personalization/` (os 2 conteúdos viáveis migram pra `util/` e `theme/presets/`).
3. Consolidar `configurator/visual_config/` em 1 arquivo.
4. Consolidar `responsive/` em 1 arquivo.
5. Mover enums órfãos de 1 linha (`CoreThemeMode`, `CoreLayoutMode`) e o typedef `CoreLayoutContext` pra dentro dos consumers principais.
6. Limpar strings de l10n que ficaram sem consumer.

Resultado: **~22 arquivos a menos** sem perder funcionalidade nenhuma e sem mexer em API pública (todos os símbolos continuam exportados pelo `lib/core_frontend.dart`).

Os refactors mais profundos (sealed classes genéricas, troca de sub-tipos de tokens por records) ficam como decisão futura, não urgente.
