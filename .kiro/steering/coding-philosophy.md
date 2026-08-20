# Filosofia de código

Diretrizes obrigatórias para qualquer criação ou alteração de código nesta lib. Lida **antes** de qualquer escrita de código.

## Antes de codar — checklist mental

Antes de escrever ou alterar qualquer `.dart`, valide:

1. **KISS** — é a abordagem mais simples que resolve o problema?
2. **SOLID** — cada classe/função tem uma responsabilidade clara?
3. **DRY** — estou duplicando regra que já existe? (cruzar com `simplification-rules.md`)
4. **Arquitetura** — respeita os 7 pilares + 3 apoio (`architecture-rules.md`)?

Se qualquer resposta for ruim, repensar antes de escrever.

## Estruturas condicionais

**Proibido**: cadeias de `if`/`else if` (2 ou mais ramos `else if`) para dispatch por valor ou tipo. Ou seja, `if/else if` simples (1 `else if`) ainda passa; a partir de `if/else if/else if` é regressão.

**Em ordem de preferência**:

1. `switch expression` do Dart 3 com pattern matching exaustivo. O compilador valida cobertura.
2. `sealed class` + `switch` exaustivo quando variantes carregam payload distinto.
3. `Map<Key, Value>` para lookup dinâmico (caso registry).
4. Widgets nativos que internalizam o branching: `AnimatedSwitcher`, `Visibility`, `IndexedStack`, etc.
5. Polimorfismo (override de método em subclasse) quando o branching está espalhado por vários callsites.

`if` simples com 1–2 ramos é aceito. A regra mira a cadeia.

## Estruturas de repetição

**Evite loops manuais quando o framework já oferece o equivalente otimizado.**

**Em ordem de preferência**:

1. Builders lazy do Flutter para listas/grids: `ListView.builder`, `ListView.separated`, `GridView.builder`, `SliverList.builder`, `AnimatedList.builder`. Fazem viewport-based rendering e economizam memória.
2. Methods idiomáticos de `Iterable`/`Stream`: `.map`, `.where`, `.fold`, `.expand`, `.whereType<T>()`. Intent é explícita.
3. Spread em literais: `[...?roles[UiRole.body], if (cond) widget, ...other]` ou collection-for `[for (var x in items) Tile(x)]`. Ambos são idiomáticos e bem otimizados pelo compilador.
4. Loop imperativo só quando os 3 acima não cabem: `while` quando a condição é dinâmica e o índice não importa; `do/while` quando a primeira iteração sempre executa; `for` apenas quando o índice é genuinamente necessário.

Loops aninhados de complexidade O(n²) ou pior precisam de justificativa explícita ou estrutura de dados melhor (Set/Map para lookup O(1)).

## Mentalidade Dart-first

Antes de escrever solução nova, busque nesta ordem:

1. **`dart:core` / `dart:async` / `dart:collection`** — `Iterable`, `Future`, `Stream`, `Object.hash`, `Object.hashAll`, `setEquals` (via foundation), `lerpDouble`, `LinkedHashMap`, etc.
2. **Flutter framework** — `package:flutter/foundation.dart`, `package:flutter/widgets.dart`, `package:flutter/material.dart`. Widgets, helpers de animação, `ChangeNotifier`, `ValueNotifier`, etc.
3. **`package:meta`** e demais deps já presentes em `pubspec.yaml`.

Só após isso, escreva código próprio. E quando escrever:

- **Menos código** > mais código com mesma funcionalidade.
- **Mais performance** ancorada em fundamentos: complexidade algorítmica, locality, alocação no hot path, identidade vs. igualdade.

## Performance é critério, não bônus

Esta é uma lib consumida por apps de terceiros. Cada decisão considera:

- **Alocação no `build`**: preferir `const` agressivo. Cada widget `const` é uma alocação evitada.
- **`RepaintBoundary`** em subtree que muda independentemente do pai.
- **Lazy rendering** via builders ao invés de eager `List<Widget>`.
- **Imutabilidade**: `==` rápido por identidade quando objetos são `const`.
- **Hot paths**: `lerp` de tema, `build` de componentes, decode de JSON. Otimize aqui antes de qualquer outro lugar.

Quando houver tradeoff legibilidade × performance, **explique no chat** ao apresentar a mudança. Não use comentário no código para isso.

### Hot paths conhecidos nesta lib

Funções/métodos cujo custo é multiplicado por frame, item de lista ou interação de usuário. Toda alteração nestes pontos precisa de cuidado extra:

- `CoreDesignTokens.lerp` e helpers `_lerpColorTokens`, `_lerpTypographyTokens` etc. (chamados durante animação de tema, ~60×/s).
- `build` dos componentes públicos (`CoreCard`, `CoreList`, `CoreGrid`, `CoreCarousel`, `CoreAppShell`).
- `render` de qualquer `CoreLayoutPreset` (chamado a cada rebuild de `CoreLayout`).
- `coreSerializeConfiguratorState` / `coreDeserializeConfiguratorState` (executados em cada persistência/leitura).
- `resolveTheme` e `resolveActivePresetName` (chamados em cada `CoreApp.build`).
- `clampFontScale`, `clampBackgroundColor`, `clampThemePreset`, `clampLayoutPreset` (entram em todos setters do controller).

### Anotação de complexidade

Não escreva comentários no código. Quando uma função tiver complexidade não-trivial (loop, recursão, allocations proporcionais ao input), **reporte no chat** ao apresentar a mudança: "essa função é O(n) em items.length, sem alocação no caminho feliz".

Critérios:

- Se a função é `O(1)` trivial, não precisa reportar.
- Se altera complexidade de um path conhecido, **avise no chat** mesmo que analyze/test estejam verdes.
- O nome da função e o tipo dos parâmetros devem deixar a complexidade óbvia. Se não deixam, o nome está ruim.

### Budget de tamanho de código

Em hot paths, **toda alteração que aumente LOC ou contagem de alocações no `build`** precisa de justificativa explícita: ou ganho funcional, ou ganho de clareza mensurável, ou correção de bug. Refactors que crescem hot path sem motivo claro são revertidos.

Em código não-hot, vale o princípio geral de `simplification-rules.md`: menos código quando equivalente; mais código quando autoexplicativo > abstração genérica.

## Conhecimento técnico vem de fontes oficiais

**Não invente API**. Antes de afirmar que algo existe ou se comporta de certa forma:

1. **Consulte `.kiro/reference/dart-flutter.md`** primeiro — cache local de conhecimento.
2. Se não estiver lá, consulte docs oficiais (`api.flutter.dev`, `dart.dev`, `docs.flutter.dev`, `m3.material.io`).
3. Quando aprender algo novo na web, **registre em `.kiro/reference/dart-flutter.md`** com link e contexto, para evitar nova busca futura.

Sites aceitos como fonte primária:

- `api.flutter.dev` — referência de API.
- `dart.dev` — Effective Dart, language tour, library tour.
- `docs.flutter.dev` — guias e cookbooks.
- `m3.material.io` — Material 3 design tokens e specs.
- RFCs/specs do Dart Language Team (github.com/dart-lang/language).

Sites de blog, tutoriais e Q&A (incluindo StackOverflow) **não** servem como fonte primária; só como pista para confirmar na doc oficial.

## Conflito com outros steering files

- Esta filosofia **vence** outras regras *de estilo*, mas **não vence** invariantes de `architecture-rules.md` (decisões fechadas).
- Quando aplicar essa filosofia exigir mudança que contradiz outro steering, **avise no chat antes** e proponha qual atualizar.

## Práticas avançadas Dart/Flutter

Pontos que diferenciam código de especialista. Complementam `dart-flutter-best-practices.md`, não substituem.

### Dart 3 — pattern matching e exhaustividade

- **Use `switch expression` com sealed class** sempre que dispatchar por tipo. O compilador valida que toda variante foi tratada. Exemplo no projeto: `theme_resolver.dart` faz `switch (state.themeMode)` exaustivo sobre `CoreThemeMode`.
- **Nunca adicione `default` em switch sobre sealed type ou enum**. O `default` desliga a garantia de exhaustividade. Se precisar de "demais casos", liste-os explicitamente — assim quando uma nova variante for adicionada, o compilador apontará todos os switches que precisam atualização.
- **Records (`(Brightness, double)`, `({String name, int value})`)** são para dados efêmeros locais ou retornos múltiplos. Não substituem classe nomeada quando o tipo carrega comportamento ou tem identidade no domínio. Exemplo correto no projeto: `ResolvedTheme = ({ThemeData themeData, CoreDesignTokens tokens})` e `CoreLayoutContext`.
- **Patterns em `if-case`** quando o teste é binário com extração: `if (json case {'fontScale': final num n}) { ... }` é mais limpo que `if-else` com cast.

### `const` é decisão de performance, não estilo

- `const` faz canonicalization: duas `const Text('Hi')` são literalmente o **mesmo** objeto na memória. `==` resolve em `identical` O(1).
- O Flutter detecta widgets `const` e **pula rebuild completo** quando o pai rebuilda. Cada `const` evitado é ciclo de CPU desperdiçado em hot path.
- Constructors de classes imutáveis devem ser `const` sempre que possível. Sem `const constructor`, ninguém consegue marcar a instância `const` no callsite.
- `prefer_const_constructors`, `prefer_const_constructors_in_immutables`, `prefer_const_declarations` já estão ativos. Tratar warning desses lints como **erro**.

### `RepaintBoundary` — onde sim e onde não

Tem custo: cria uma layer no compositor, consome memória, faz cache de bitmap.

**Use quando**:
- Subtree repinta em frequência alta e independente do pai (animação local, scroll, vídeo).
- Subtree é cara de pintar (gradient grande, blur, custom paint).

**Não use quando**:
- Subtree raramente muda. O custo da layer supera a economia.
- Subtree é trivial. Cache de algo barato é overhead.
- Em `ListView.builder` itens já são scoped — não envolva cada item.

### Widgets caros e alternativas

- `Opacity` força compositing layer e re-pinta cada frame de animação. Para fade animado, prefira `AnimatedOpacity` ou `FadeTransition`. Para opacidade estática, `Color.withValues(alpha: ...)` em `Container.color` ou `BoxDecoration` evita a layer.
- `ClipRRect`/`ClipPath` força compositing layer também. Para borda arredondada simples em surface, prefira `BoxDecoration(borderRadius: ...)` que não cria layer.
- `Transform` com `transformAlignment` em hot path: prefira `Transform.translate`/`Transform.scale` específicos quando dá; o constructor genérico aloca matrix.

### Granularidade de subscrição em `MediaQuery`

- `MediaQuery.of(context)` faz subscrição em **todos** os campos. Mudou textScale e seu widget só usa size? Rebuild inútil.
- Use os helpers granulares: `MediaQuery.sizeOf(context)`, `.platformBrightnessOf(context)`, `.textScalerOf(context)`, `.viewInsetsOf(context)`. Cada um subscreve só ao campo específico.

### `InheritedWidget` — `updateShouldNotify`

- Compare por **identidade** quando o valor é imutável de fato: `!identical(oldWidget.config, config)`. Mais barato que `==` e correto quando você sabe que `copyWith` cria nova instância em cada mudança.
- Use `==` quando o valor pode ser igual mas com identidades diferentes (deserialização, valores literais).
- Não use `true` constante: força rebuild de toda subtree dependente, cada update.

### Notificadores granulares

- `ValueNotifier<T>` + `ValueListenableBuilder<T>` para um único valor que muda. Rebuilds confinados ao escopo do builder.
- `ChangeNotifier` + `ListenableBuilder` quando há múltiplos campos. Use `Listenable.merge` para combinar fontes.
- Para animação, **`AnimatedBuilder`** com `child` parameter: o `child` é construído **uma vez** e passado pra cada frame; só o callback `builder` roda 60×/s.

### Coleções públicas — proteção

Funções/getters públicos que retornam `List`/`Map`/`Set` devem retornar **unmodifiable view** quando representam estado interno:

```dart
List<T> get items => List<T>.unmodifiable(_items);
```

Custo: alocação extra no callsite (faz wrapper). Benefício: previne mutação externa que invalidaria invariantes. Em hot path, considere expor `Iterable<T>` em vez de `List<T>` para evitar até o wrapper.

### `assert` para invariantes em debug

- Custo zero em release (compilador remove). Validação grátis em debug.
- Use para pré-condições que **não** são responsabilidade do consumer testar (já está no construtor): `assert(value > 0, 'value must be positive')`.
- Não use `assert` para validação de input do usuário final — isso vai por `clamps.dart` ou `ArgumentError`.

### Async — armadilhas de produção

- Sempre `await` em `Future` que tem efeito observável. `unawaited(future)` quando intencional (fire-and-forget) — torna a intenção explícita ao leitor e ao analyzer.
- Use `try/catch` ao redor de `await`, não `.catchError`. Stack trace fica melhor.
- `Future.wait([a, b, c])` quando os futures são independentes. Sequenciar com `await a; await b;` perde paralelismo.
- Em `dispose()`, `Timer` cancelado e `StreamSubscription` cancelada. `_disposed` flag quando há work async pendente. Padrão já adotado em `CoreConfiguratorStateController`.

### Imports — minimalismo

Em ordem crescente de peso:
1. `package:flutter/foundation.dart` — `ChangeNotifier`, `kDebugMode`, `setEquals`, `listEquals`, `mapEquals`, `Diagnosticable`. Não traz widgets.
2. `package:flutter/painting.dart` — `Color`, `EdgeInsets`, `BorderRadius`. Sem widgets nem rendering.
3. `package:flutter/widgets.dart` — base de widgets. Sem Material/Cupertino.
4. `package:flutter/material.dart` — última opção, usar quando precisar de Material widgets explicitamente.

Importe só o que precisa. Reduz superfície e tempo de compile.
