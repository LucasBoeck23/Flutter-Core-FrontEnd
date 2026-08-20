---
inclusion: always
---

# Best practices Dart/Flutter

Síntese de [dart.dev/effective-dart](https://dart.dev/effective-dart), [docs.flutter.dev](https://docs.flutter.dev/) e [m3.material.io](https://m3.material.io/), filtrada para o que é relevante neste projeto. Onde houver conflito com `flutter-conventions.md`, **as convenções do projeto vencem**.

## Effective Dart — pontos críticos

### Estilo
- Tipos com `UpperCamelCase`, identificadores com `lowerCamelCase`, constantes idem (não usar `SCREAMING_CASE`).
- Imports na ordem: `dart:`, `package:`, relativos. Cada bloco em ordem alfabética. (O `dart format` cuida.)

### Documentação

- **Sem comentários no código.** Símbolos públicos contam apenas com nome autoexplicativo, tipos precisos e estrutura clara. Documentação contextual vai em `ARCHITECTURE.md`, `README.md` ou specs `.kiro/specs/`, nunca como `///` no `.dart`.

### Uso de tipos
- Anote tipos em parâmetros públicos sempre. Em locais, pode inferir.
- Prefira `final` sobre `var`. Reatribuição é rara em Dart idiomático.
- `late` só quando a inicialização tardia é genuína. Não use `late` para escapar de null safety preguiçosamente.
- `Object?` em vez de `dynamic` quando precisa aceitar qualquer coisa.

### Async
- `async`/`await` em vez de `Future.then` quando dá. Mais legível, melhor stack trace.
- Não esquecer `await` em `Future` que não é fire-and-forget. Use `unawaited(...)` quando intencional.
- `Future<void>` retorna em vez de `Future<Null>` ou `Future`.

### Coleções
- `<String>[]` em vez de `List<String>()` (deprecated).
- `for-in` em vez de `forEach` para corpos com mais de uma linha (`forEach` faz callback opaco em stack traces).
- `whereType<T>()` em vez de `where(...).cast<T>()`.

## Flutter — pontos críticos

### Performance de build
- `const` em widgets sempre que possível. Reduz rebuild por identidade.
- `RepaintBoundary` em subtree que muda independentemente.
- Evite work no `build`: nada de I/O, parsing pesado ou criação de objetos não-`const` repetidos.

### State management
- `StatefulWidget` para estado de widget.
- `ChangeNotifier` + `InheritedNotifier` quando o estado precisa subir na árvore. (Padrão deste projeto.)
- `ValueNotifier<T>` quando é UM valor que muda. (`AnimationController` segue o mesmo modelo.)
- Para apps maiores, gerenciamento de estado externo é decisão do consumer da lib.

### Layout responsivo
- `LayoutBuilder` para decisões baseadas no tamanho do **parent**.
- `MediaQuery.sizeOf(context)` para tamanho da tela. Use `.sizeOf` em vez de `.of` para subscrição mais granular.
- Breakpoints Material 3: compact <600, medium 600–904, expanded 905–1239, large ≥1240.

### Theming
- Componentes consomem cor via `Theme.of(context).colorScheme`, nunca cor hardcoded.
- `ThemeExtension` para tokens custom (vide `CoreDesignTokens`). Suporta `lerp` automático.
- Não passe `Color` cru em construtor de componente público — quebra coerência do tema.

### Acessibilidade
- `Semantics(label: ...)` em widgets que mostram dados sem texto óbvio.
- Pares de cor texto/fundo: contraste ≥ 4.5:1 para texto normal (WCAG AA), ≥ 3:1 para texto grande (≥18pt) ou UI components.
- Touch targets ≥ 48dp em mobile.
- `MediaQuery(textScaler: ...)` para suportar zoom de fonte do usuário.

### Testes
- `flutter_test` para widget tests. Use `WidgetTester` e `pumpWidget`.
- `mocktail` para mocks (sem code-gen, melhor que `mockito` em projeto simples).
- `glados` para property-based testing em funções puras.
- `fake_async` para testar `Timer`/`Future.delayed` sem esperar tempo real.

### Imports
- `package:flutter/widgets.dart` é o mais leve; só importe `material.dart` quando precisar de Material widgets.
- `flutter/foundation.dart` para `ChangeNotifier`, `kDebugMode`, `FlutterError.reportError`.
- `flutter/painting.dart` quando só precisa de `Color`/`EdgeInsets` sem widgets (vide `clamps.dart`).

## Material 3 — referências

- Tokens: `m3.material.io/foundations/design-tokens`.
- Breakpoints: `m3.material.io/foundations/layout/applying-layout/window-size-classes`.
- Componentes adaptativos: BottomNavigation (compact) → NavigationRail (medium) → NavigationDrawer (expanded/large). Implementado em `CoreAppShell`.

## Anti-padrões comuns que vejo aparecer

- `setState(() {})` no fim de método sem mudar nada — não use pra forçar rebuild, isso é sinal de bug arquitetural.
- `Future.delayed(Duration.zero)` para "esperar próximo frame" — use `WidgetsBinding.instance.addPostFrameCallback` quando faz sentido.
- `BuildContext` guardado em variável de instância — fica stale, `mounted` precisa checar.
- `GlobalKey` para "acessar widget de longe" — geralmente sintoma de modelo de estado errado.
- `print()` em produção — `avoid_print` lint pega; use `debugPrint` ou `FlutterError.reportError`.
