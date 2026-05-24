---
inclusion: always
---

# Invariantes de arquitetura — `core_frontend`

Estas regras são **não-negociáveis** sem discussão explícita com o usuário. Foram pagas com sangue de várias rodadas de refactor.

## 1. Os 7 pilares mais 3 pastas de apoio

```
Pilares (cada um é uma pasta em lib/src/, independente):
1. design_tokens/   Valores brutos (color, spacing, typography...).
2. theme/           Tokens → ThemeData, presets, contrast.
3. responsive/      Breakpoints Material 3 + valor por breakpoint.
4. storage/         Adapter abstrato + codec JSON puro.
5. layout/          Templates de página (5 presets + builder).
6. components/      Widgets prontos (Card, List, Grid, Carousel, AppShell).
7. configurator/    UI de personalização + sealed classes VisualConfig.

Apoio:
- app/              CoreApp + state.dart (controller + 2 InheritedWidgets).
- util/             clamps.dart — única fronteira de sanitização.
```

**Não criar pastas novas** sem perguntar. Se algo cresce, primeiro avalie consolidação.

## 2. API pública é arquivo a arquivo

`lib/core_frontend.dart` exporta cada arquivo de `lib/src/**` que vira público, com `show` listando os símbolos. **Não criar barrels internos** (foram apagados na rodada de simplificação por serem órfãos).

Se um símbolo novo precisa ser público, adicione export explícito em `lib/core_frontend.dart`.

## 3. `lib/src/**` é privado para consumidores

Quem usa a lib importa **apenas** `package:core_frontend/core_frontend.dart`. Testes do próprio pacote podem importar `src/`, é o único privilégio.

## 4. Sem dependências de gerenciamento de estado externo

A lib usa **`InheritedNotifier` + `ChangeNotifier`** nativos do Flutter. Não migrar para Provider, Riverpod, Bloc, MobX, etc. Já foi discutido e rejeitado.

Estado de **domínio do app** que consome a lib é decisão do consumer; a lib só governa o estado do configurador.

## 5. Toda fronteira de input passa por `util/clamps.dart`

Codec JSON, setters do controller, qualquer ponto onde valor "de fora" vira estado: clamp. Cada clamp:

1. Valida input.
2. Retorna valor original se válido.
3. Retorna fallback documentado se inválido + `FlutterError.reportError` exatamente uma vez.

Não duplicar regra de clamp em outro lugar. Se a regra precisa mudar, muda em `clamps.dart`.

## 6. `VisualConfig` usa coleções nullable, não sealed classes

`VisualConfig` é uma classe simples com 4 campos nullable (`themePresets`, `colorPaletteByPreset`, `fontScaleRange`, `layoutPresets`). A semântica é universal:

- `null` (omitido) → sem restrição.
- coleção/range não-vazio → só esses valores.
- coleção vazia → seção do configurator some.

Não usar sealed classes Open/Curated/Locked nem booleanos com flags. A coleção fala pelo seu próprio valor.

## 7. Sub-tipos de tokens ficam separados

`ColorTokens`, `TypographyTokens`, `SpacingTokens`, etc. são classes distintas. Custom_Theme troca uma dimensão sem afetar as outras. Não fundir em um `VisualTokens` único.

## 8. Persistência fica no controller, não no widget

`CoreConfiguratorStateController` recebe `CoreStorageAdapter` no constructor e tem o `Timer` de debounce internamente. `CoreConfigurator` é `StatelessWidget` e não conhece storage. Não regredir.

## 9. Funções puras são preferidas

`resolveTheme`, `breakpointFromWidth`, `clampFontScale`, `relativeLuminance`, `coreSerialize/Deserialize`: todas puras. Antes de criar uma classe com estado, verifique se uma função pura resolve.

## 10. Acessibilidade não é decoração

- Slots de componentes usam `Semantics(label: ...)` distinto.
- Pares `(color, onColor)` validam contra `theme/contrast.dart` (WCAG 2.1).
- Componentes públicos não aceitam `Color` cru — só via tokens.

## 11. "API pública não muda em refactor"

Toda refatoração mantém estável o que está exportado em `lib/core_frontend.dart`. Consumer não sente diferença. Se vai quebrar, é major bump, e tem que ser explícito.

## 12. Decisões já tomadas que **não** têm rollback

- VisualConfig com coleções nullable (themePresets, colorPaletteByPreset, fontScaleRange, layoutPresets). Sem sub-tipos Open/Curated/Locked.
- Sub-tipos de tokens semânticos separados.
- ChangeNotifier nativo (sem MobX/Riverpod/Provider).
- API pública exportada arquivo a arquivo no barrel raiz.
- Pasta `personalization/` removida; `font_family.dart` não volta.
- Strings literais de mode/preset viraram enum.
