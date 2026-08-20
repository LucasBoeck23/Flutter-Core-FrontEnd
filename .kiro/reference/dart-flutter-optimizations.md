# 10 otimizações Dart/Flutter

Cache local de otimizações ordenadas por impacto/custo. Consultar antes de propor mudança em hot path. Cada item: o que é, por que importa, como aplicar nesta lib, fonte oficial.

> Conteúdo paráfrase de fontes oficiais e técnicas; sem citação literal.

## 1. `const` agressivo em widgets imutáveis

**O que**: marcar widgets e construtores como `const` sempre que os valores forem conhecidos em compile-time. O Dart canonicaliza: duas instâncias `const` idênticas apontam para o mesmo objeto.

**Por que**: o Flutter reusa a Element tree quando o widget é igual por identidade (`identical(old, new)`). `const` torna a igualdade instantânea e elimina alocação. Em árvores grandes, ganho cumulativo é relevante.

**Aplicação no core**: `prefer_const_constructors` e `prefer_const_constructors_in_immutables` já estão ativos. Toda classe imutável (`ColorTokens`, `SpacingTokens`, etc.) tem `const constructor`. Verificar callsites onde a instância poderia ser `const` mas não está.

**Fonte**: [api.flutter.dev/StatelessWidget](https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html) · [dart.dev — const constructors](https://dart.dev/language/classes#constant-constructors)

---

## 2. Builders lazy para listas/grids

**O que**: usar `ListView.builder`, `ListView.separated`, `GridView.builder`, `SliverList.builder`, `AnimatedList.builder` em vez de `ListView(children: [...])`.

**Por que**: builders criam widgets sob demanda conforme entram no viewport. Lista eager constrói tudo na memória, mesmo o que está fora da tela. Diferença mensurável em listas com mais de ~20 itens.

**Aplicação no core**: `CoreList` já usa `Column` para casos pequenos e `_buildVerticalStack`/`_buildGrid` próprios. Para listas grandes (consumer pode passar 100+ items), considerar oferecer modo `builder` que delega a `ListView.builder` internamente.

**Fonte**: [api.flutter.dev/ListView.builder](https://api.flutter.dev/flutter/widgets/ListView/ListView.builder.html)

---

## 3. `RepaintBoundary` em subtree que repinta independentemente

**O que**: envolver subtree que muda em frequência diferente do pai. Cria layer separada no compositor; só essa layer repinta.

**Por que**: pintar é GPU-bound. 16ms de budget por frame. Repaint de árvore inteira por mudança local é o anti-padrão clássico.

**Cuidado**: cada `RepaintBoundary` aloca layer. Em subtree estática ou trivial, custa mais do que economiza. **Nunca** envolver cada item de `ListView.builder` (já está scoped).

**Aplicação no core**: candidatos óbvios — slot de `body` em `CoreAppShell` quando há `bottomBar`/`drawer` animados, e o conteúdo principal em `CoreLayout` quando há `header` que muda independente.

**Fonte**: [api.flutter.dev/RepaintBoundary](https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html)

---

## 4. `MediaQuery` granular em vez de `MediaQuery.of`

**O que**: usar `MediaQuery.sizeOf(context)`, `MediaQuery.platformBrightnessOf(context)`, `MediaQuery.textScalerOf(context)` em vez de `MediaQuery.of(context).size` etc.

**Por que**: `MediaQuery.of(context)` cria dependência em **todos** os campos. Mudou textScale e seu widget só lê size? Rebuild desnecessário. Os helpers `*.Of` subscrevem só ao campo específico.

**Aplicação no core**: `core_breakpoint.dart` já usa `MediaQuery.sizeOf`. Verificar `sections.dart` linha 148 (`MediaQuery.platformBrightnessOf` — correto). `core_app.dart` linha 127 também correto. Nada a mudar; manter convenção.

**Fonte**: [api.flutter.dev/MediaQuery.sizeOf](https://api.flutter.dev/flutter/widgets/MediaQuery/sizeOf.html)

---

## 5. `ValueNotifier` + `ValueListenableBuilder` para escopo mínimo

**O que**: para um único valor que muda, usar `ValueNotifier<T>` + `ValueListenableBuilder<T>`. Para múltiplos valores, `ChangeNotifier` + `ListenableBuilder` ou `Listenable.merge`.

**Por que**: rebuild fica confinado ao escopo do builder. `setState` no `StatefulWidget` rebuilda o widget inteiro. Builders rebuildam só o `child` do callback.

**Aplicação no core**: o controller atual `CoreConfiguratorStateController extends ChangeNotifier` é correto. O `_CoreAppState.build` envolve tudo num `ListenableBuilder` que recebe state inteiro — funciona, mas todo `build` re-resolve tema. Não há ganho real em quebrar mais granular aqui (tema afeta árvore inteira mesmo).

**Fonte**: [api.flutter.dev/ValueListenableBuilder](https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html)

---

## 6. `AnimatedBuilder` com `child` parameter para evitar rebuild de subtree estática

**O que**: passar `child:` para `AnimatedBuilder`, `ListenableBuilder`, `ValueListenableBuilder`. O `child` é construído **uma vez** e injetado no callback `(context, _, child) => ...` em cada frame.

**Por que**: animações rodam 60–120×/s. Reconstruir a subtree estática a cada frame é desperdício. Com `child`, só o que depende do valor anima recalcula.

**Aplicação no core**: hoje `_CoreAppState` não usa `child`. Não vale ainda — o builder reconstrói o `MaterialApp` por mudança de state, não em alta frequência. Manter no radar quando criar wrappers de animação.

**Fonte**: [api.flutter.dev/AnimatedBuilder](https://api.flutter.dev/flutter/widgets/AnimatedBuilder-class.html)

---

## 7. Evitar `Opacity`/`ClipRRect`/`Transform` quando há alternativa sem layer

**O que**: esses widgets forçam compositing layer mesmo quando estáticos. Alternativas:

- `Opacity` estático → `Color.withValues(alpha: ...)` em `Container` ou `BoxDecoration`.
- `Opacity` animado → `AnimatedOpacity` ou `FadeTransition`.
- `ClipRRect` para borda arredondada → `BoxDecoration(borderRadius: ...)`.
- `Transform` em hot path → `Transform.translate` / `Transform.scale` específicos (não alocam matrix completa).

**Por que**: layer no compositor consome memória e exige re-pintura. Anti-padrão clássico em UIs com fade-in de listas.

**Aplicação no core**: `core_carousel.dart` e `core_card.dart` não usam Opacity/ClipRRect explicitamente. `Material(clipBehavior: Clip.antiAlias)` em `CoreCard` cria layer — necessário para o ripple do `InkWell` ficar dentro do raio. Justificável.

**Fonte**: [docs.flutter.dev — Performance best practices](https://docs.flutter.dev/perf/best-practices)

---

## 8. Imports minimalistas (`foundation` < `painting` < `widgets` < `material`)

**O que**: importar a biblioteca mais leve que atende. Em ordem crescente de peso:

1. `package:flutter/foundation.dart` — sem widgets. `ChangeNotifier`, `setEquals`, `Diagnosticable`, `kDebugMode`.
2. `package:flutter/painting.dart` — `Color`, `EdgeInsets`, `BorderRadius`. Sem widgets.
3. `package:flutter/widgets.dart` — base de widgets. Sem Material/Cupertino.
4. `package:flutter/material.dart` — Material widgets.

**Por que**: tree-shaking ajuda, mas tempo de compile aumenta com superfície de import. Em libs (caso desta), import mínimo também documenta intenção.

**Aplicação no core**: `clamps.dart` já importa só `painting.dart`. `core_breakpoint.dart` usa `widgets.dart`. `state.dart` poderia trocar `widgets.dart` por `foundation.dart` + `widgets.dart` específico — verificar caso a caso.

**Fonte**: [api.flutter.dev — pacotes](https://api.flutter.dev/)

---

## 9. `Future.wait` para paralelismo

**O que**: quando vários `Future` são independentes, `Future.wait([a, b, c])` executa em paralelo. Sequenciar com `await a; await b; await c;` perde paralelismo.

**Por que**: I/O bound (storage, network) bloqueia o microtask queue mas o event loop continua livre. Paralelizar reduz latência total ao máximo do mais lento.

**Aplicação no core**: `_CoreAppState._loadPersistedState` faz uma única leitura — não paralelizável. `CoreSharedPreferencesStorageAdapter.read` chama `SharedPreferences.getInstance()` e depois `getString`; ambos são pequenos, ok como está.

**Fonte**: [api.dart.dev/Future.wait](https://api.dart.dev/dart-async/Future/wait.html)

---

## 10. `assert` para invariantes (custo zero em release)

**O que**: usar `assert(condition, 'mensagem')` para validar pré-condições em construtores e métodos. Em release, asserts são removidos pelo compilador.

**Por que**: validação grátis em debug. Falhas óbvias durante desenvolvimento, sem custo em produção.

**Cuidado**: não usar para validação de input do usuário final — para isso, `clamps.dart` ou `ArgumentError`. Asserts são para violações que **não** deveriam ocorrer se a lib for usada corretamente.

**Aplicação no core**: `CoreLayout` já usa `assert((preset != null) ^ (builder != null), ...)`. `CoreAppShell` usa para `destinations.length >= 2` e `selectedIndex` em range. Padrão a manter.

**Fonte**: [dart.dev/Assert statements](https://dart.dev/language/error-handling#assert)

---

## Bônus — não-otimizações (descartadas por análise)

Pontos que aparecem em listas de "performance" mas não compensam neste projeto:

- **`Isolate` para UI**: a lib não faz CPU-bound work. Não há cálculo pesado no `build`.
- **Pré-cache de imagens**: a lib não gerencia assets. Decisão do consumer.
- **`AutomaticKeepAlive`**: lista atual não tem páginas internas com state. Adicionar quando precisar.
- **`Sliver*` para listas**: faz sentido em apps com `CustomScrollView`. A lib expõe widgets compostos; consumer decide se quer slivers.

---

## Como atualizar este arquivo

Adicionar nova otimização exige:

1. Verificada em **fonte oficial** (api.flutter.dev, dart.dev, docs.flutter.dev).
2. Aplicabilidade real no projeto (cite arquivo/linha onde se aplica ou justifique "monitorar").
3. Tradeoff claro (custo, não só benefício).

Sem cumprir os 3, fica fora.
