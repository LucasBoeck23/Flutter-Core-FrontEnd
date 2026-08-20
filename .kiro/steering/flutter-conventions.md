---
inclusion: always
---

# Convenções Flutter/Dart deste projeto

Convenções específicas observadas no código. Em conflito com a doc oficial, **estas vencem** (motivo geralmente está em `ARCHITECTURE.md`).

## Tipagem (lints estritas estão ativas)

`analysis_options.yaml` ativa `strict-casts`, `strict-inference`, `strict-raw-types`. Como consequência:

- Sempre declare tipo de retorno em funções públicas e privadas. `always_declare_return_types` é regra.
- Não use `dynamic` quando o tipo concreto é conhecido. `avoid_dynamic_calls` é regra.
- Em listas/maps literais, anote o tipo: `<String>[]`, `<String, Object?>{}`. Vide `lib/src/storage/configurator_state_codec.dart`.
- Use `final` por default. `var` só quando o tipo for óbvio na linha mesma.
- Casts vão sempre via `as Type?` quando o input pode ser nulo: `(json['x'] as String?) ?? defaults.x` (padrão do codec).

## Imutabilidade

- Classes de dados (`ColorTokens`, `SpacingTokens`, `CoreConfiguratorState`, `VisualConfig`, presets de layout/tema): `@immutable` com `const` constructor, `copyWith`, `==`, `hashCode`.
- `prefer_const_constructors`, `prefer_const_constructors_in_immutables`, `prefer_const_declarations`, `prefer_const_literals_to_create_immutables` estão ativas. Use `const` agressivamente.

## Sealed classes e pattern matching

Dart 3 está em uso. Prefira **switch expression com pattern matching exaustivo** sobre cadeias de `if`:

```dart
final List<String> presets = switch (config) {
  ThemeOpen()                    => CoreThemePreset.list(),
  ThemeCurated(presets: final p) => p,
  ThemeLocked()                  => const <String>[],
};
```

Quando a decisão é binária e exaustiva já roda dentro do callee, `is` é aceitável (visto em `CoreConfigurator` para "render vs skip" da seção). Caso contrário, `switch`.

## Nomenclatura

- Classes públicas da lib: prefixo `Core*` (`CoreApp`, `CoreCard`, `CoreLayout`, `CoreConfiguratorStateController`).
- Constantes top-level: `camelCase` com prefixo do domínio quando útil (`fontScaleMin`, `coreConfiguratorPersistenceDebounce`).
- Privado por `_` no nome (regra do Dart). Use mesmo dentro do arquivo.
- Identificadores e símbolos públicos em **inglês**. Specs em pt-BR. Sem comentários no código.

## Trailing commas

`require_trailing_commas` está ativa. Sempre virgula no último parâmetro de listas multi-linha, listas de widgets, etc. O `dart format` reordena com base nelas.

## Erros e exceções

- `only_throw_errors` é regra. Use `FormatException`, `ArgumentError`, `StateError`, `FlutterError`. Nunca `throw 'string'`.
- Para erros não-fatais que merecem log estruturado, use `FlutterError.reportError(FlutterErrorDetails(...))`. Padrão do projeto: `library: 'core_frontend'`. Vide `clamps.dart`.
- Em fronteiras de I/O (storage), capture `Object` e reporte; **não** deixe a exceção subir para o `CoreApp`.

## Logs

- `avoid_print` está ativa. Em código de produção, use `FlutterError.reportError`.
- Em testes, `print` ainda é proibido. Use `expect`s descritivos.

## ChangeNotifier e listeners

- `cancel_subscriptions` e `close_sinks` estão ativas. Sempre cancelar `Timer` e fechar `StreamController` em `dispose()`.
- `dispose` deve setar uma flag `_disposed = true` quando há trabalho assíncrono pendente que precisa cancelar (vide `CoreConfiguratorStateController._flushWrite`).

## Construtores

- `use_super_parameters` está ativa. `MyWidget({super.key, required this.foo})` em vez de `MyWidget({Key? key, required this.foo}) : super(key: key)`.
- Nunca aceite `Color` cru em construtor de componente público. Customização vem via tokens (Custom_Theme).

## Acessibilidade

- Componentes que renderizam slots envolvem cada slot em `Semantics(label: ...)` distinto. Vide `components/slots.dart`.
- Pares `(color, onColor)` validam contra `theme/contrast.dart` (WCAG 2.1 AA).

## Imports

- Sempre relativos dentro de `lib/src/**` (`import '../theme/...'`).
- O barrel raiz `lib/core_frontend.dart` usa caminhos de `package:` apenas via `export 'src/...'`.
- Não importe de `lib/src/**` em código externo (testes podem, é o único privilégio).
