---
name: dart-strict-typing
description: Tipagem estrita Dart 3 idiomática para projetos com strict-casts, strict-inference e strict-raw-types ativas.
keywords: ["dart", "typing", "strict", "lint", "null-safety"]
---

# Skill: tipagem estrita Dart 3

Carregar quando: vou escrever código Dart novo neste workspace, vou refatorar tipagem, ou o lint reclamou de tipo.

## Lints relevantes ativas no projeto

`analysis_options.yaml` ativa:

```yaml
analyzer:
  language:
    strict-casts: true       # cast de Object? para T precisa ser explícito
    strict-inference: true   # parâmetros sem tipo inferido viram erro
    strict-raw-types: true   # List sem <T> vira erro

linter:
  rules:
    - always_declare_return_types
    - avoid_dynamic_calls
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - require_trailing_commas
    - only_throw_errors
    - use_super_parameters
```

## Padrões obrigatórios

### Casts seguros em fronteiras de I/O

```dart
// CERTO — JSON entra como Object?, sai como tipo concreto com fallback.
final String name = (json['name'] as String?) ?? defaults.name;
final double scale = (json['fontScale'] as num?)?.toDouble() ?? 1.0;

// ERRADO — `dynamic`, perde checagem.
final name = json['name'];
```

### Listas e maps literais sempre tipados

```dart
// CERTO
final List<String> names = <String>[];
final Map<String, Object?> json = <String, Object?>{};

// ERRADO — strict-raw-types reclama
final names = [];
final json = {};
```

### `final` por default

```dart
// CERTO
final int count = items.length;

// SÓ quando reatribuir genuinamente
int total = 0;
for (final item in items) {
  total += item.value;
}
```

### `const` agressivo em widgets/data classes

```dart
// CERTO
const SizedBox(height: 16)
const EdgeInsets.all(8)
const VisualConfig.open  // se tiver const constructor

// `prefer_const_constructors` lint pega quando esquece.
```

### Trailing comma em multi-linha

```dart
// CERTO — formatter respeita layout
return Column(
  children: <Widget>[
    Text('hi'),
    Text('there'),
  ],
);

// ERRADO — sem trailing comma vira uma linha só, ilegível
```

### Funções sempre com return type

```dart
// CERTO
double clampFontScale(double x) {
  if (x.isNaN) return 1.0;
  return x.clamp(0.85, 1.50);
}

// ERRADO — strict-inference reclama
clampFontScale(x) {
  // ...
}
```

### Switch expression sobre sealed classes

```dart
// CERTO
final List<String> presets = switch (config) {
  ThemeOpen()                    => CoreThemePreset.list(),
  ThemeCurated(presets: final p) => p,
  ThemeLocked()                  => const <String>[],
};

// ERRADO — cadeia de if não é exaustiva pelo compilador
final List<String> presets;
if (config is ThemeOpen) presets = CoreThemePreset.list();
else if (config is ThemeCurated) presets = config.presets;
else presets = const <String>[];
```

### Erros tipados

```dart
// CERTO
throw FormatException('Field "$key" must be a String, got ${raw.runtimeType}.');
throw ArgumentError.value(name, 'name', 'Unknown preset');
throw StateError('CoreApp not in tree');

// ERRADO — only_throw_errors lint pega
throw 'Bad input';
throw Exception('foo');  // Exception é abstrata; preferir subclasse específica
```

### `Object?` em vez de `dynamic`

```dart
// CERTO — fronteira que aceita qualquer JSON value
Object? raw = json[key];
if (raw is! String) return fallback;

// ERRADO — perde análise
dynamic raw = json[key];
raw.foo();  // avoid_dynamic_calls reclama
```

### Super parameters em StatelessWidget/Widget

```dart
// CERTO
class MyWidget extends StatelessWidget {
  const MyWidget({super.key, required this.label});
  final String label;
  // ...
}

// ERRADO — use_super_parameters reclama
class MyWidget extends StatelessWidget {
  const MyWidget({Key? key, required this.label}) : super(key: key);
}
```

## Quando ignorar lint

Praticamente nunca. Se uma lint atrapalha um caso real, é um sinal de smell — refatore o caso, não silencie a lint.

Se realmente precisar ignorar, faça **inline** com motivo:
```dart
// ignore: avoid_dynamic_calls — JSON Schema é dinâmico por design aqui
```

Nunca `// ignore_for_file: ...` sem discutir. Esconde problemas no arquivo todo.

## Checklist antes de pedir review

- [ ] `flutter analyze --no-pub` retorna `No issues found!`.
- [ ] Funções públicas têm return type explícito.
- [ ] Coleções literais têm `<T>`.
- [ ] Sem `dynamic` (usa `Object?` quando genérico).
- [ ] `const` onde possível.
- [ ] Trailing comma em listas multi-linha.
- [ ] Erros via subclasse de `Error` ou `Exception` específica.
