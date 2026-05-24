---
inclusion: manual
---

# Property-Based Testing — postura no projeto

Este steering é **manual**. Carrega só quando o usuário invocar com `#pbt-stance`.

## Estado atual

A lib tem **oráculos prontos** para PBT, mas as suítes em si foram **adiadas** no MVP. As 44 sub-tasks marcadas com `*` em `.kiro/specs/ui-core-system/tasks.md` correspondem a essas suítes — não tentar implementá-las sem o usuário pedir.

## Funções puras que servem como oráculo

- `relativeLuminance(color)` e `contrastRatio(a, b)` em `theme/contrast.dart` — propriedades WCAG verificáveis.
- `breakpointFromWidth(width)` em `responsive/core_breakpoint.dart` — mapeamento monotônico, faixas disjuntas.
- `clampFontScale(value)` em `util/clamps.dart` — idempotência, `clampFontScale(clampFontScale(x)) == clampFontScale(x)`.
- `clampThemePreset` / `clampLayoutPreset` — sempre retornam string que está em `Registry.list()`.
- `clampBackgroundColor(state, color)` — sempre retorna cor que `BackgroundPalette.isAllowed(state.themePresetName, _) == true`.
- `coreSerialize` ∘ `coreDeserialize` — round-trip sobre estados válidos.
- `resolveTheme(state, brightness)` — determinístico, mesmos inputs ⇒ mesma `ThemeData` (estrutura).

## Pacote

`glados` `^1.1.7` já está em `dev_dependencies`. Sintaxe:

```dart
import 'package:glados/glados.dart';

void main() {
  Glados<double>().test('clampFontScale is idempotent', (double x) {
    final double once = clampFontScale(x);
    final double twice = clampFontScale(once);
    expect(twice, equals(once));
  });
}
```

## Quando o usuário pedir PBT

1. Localize as sub-tasks `*` relevantes em `tasks.md`.
2. Confirme que a função sob teste é genuinamente pura (sem `BuildContext`, sem I/O).
3. Comece pelas propriedades **óbvias** (idempotência, monotonia, faixa de saída). Aprofunde depois.
4. Se uma propriedade falha, **não esconda com bound mais frouxo** — investigue se a função tem bug.

## Anti-padrões em PBT

- Usar `Glados` em função impura. Vai falhar de modo aleatório.
- Reduzir `Glados().runs(N)` pra "ficar verde". O ponto é encontrar contraexemplo, não maquiar.
- Testar a implementação em vez da propriedade. Ex.: comparar duas implementações idênticas — passa sempre, não prova nada.
