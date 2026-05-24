---
inclusion: always
---

# Regras de simplificação

A lib passou por várias rodadas de redução. Este steering codifica o critério usado, pra não inventar abstrações ruins de novo.

## Princípio raiz

> Se a proposta troca código verboso por uma abstração genérica que precisa de comentário pra entender, ela está **aumentando** complexidade. Descartar.

Reduzir LOC não é objetivo per se. Eliminar duplicação real e cerimônia inútil é. Trocar 50 linhas claras por 25 linhas abstratas com comentário "veja seção X do README" é regressão.

## Quando vale consolidar arquivos

- **Mesmo papel, mesmos helpers, evolução acoplada**. Ex.: 4 sections do configurator (todas renderizam UMA seção, todas usam `_Label`) → 1 arquivo `sections.dart`.
- **Tipo + helpers privados que só ele usa**. Ex.: 5 presets de layout + `preset_helpers.dart` → 1 arquivo `layout_presets.dart`.
- **Variantes do mesmo conceito que mudam juntas**. Ex.: 3 builders de tokens (light/dark/highContrast) compartilhando typography → 1 arquivo `presets.dart`.

## Quando NÃO consolidar

- **Eixos conceituais independentes**. Ex.: `ThemeConfig`, `ColorConfig`, `FontConfig`, `LayoutConfig` ficam separados — cada um é um eixo de permissão diferente, evoluem de modo distinto.
- **Sub-tipos que terceiros podem implementar**. Ex.: `ColorTokens`, `TypographyTokens` etc. — Custom_Theme troca um sem afetar o outro.
- **Pasta tem 1 arquivo só? Ok deixar**. `util/clamps.dart` está sozinho na pasta porque a função do `util/` é "fronteira de sanitização", não "diretório lotado".

## Anti-abstrações (rejeitadas explicitamente)

| Proposta                              | Motivo da rejeição                                                  |
|---------------------------------------|----------------------------------------------------------------------|
| Mesclar ColorTokens + BorderTokens    | Custom_Theme precisa trocar só uma dimensão.                         |
| `PresetRegistry<T>` genérica          | Duas registries pequenas e legíveis ficam mais claras nominais.      |
| `clampOption<T>(value, allowed, fb)`  | Os 3 clamps explícitos (`clampThemePreset`, etc.) leem melhor.       |
| `_fallbackByKey(key, base)` switch    | Closure inline com fallback explícito é mais direto.                 |

## Quando duplicação É a resposta certa

- **Duplicação que torna cada caso autoexplicativo**. 16 linhas chamando `read('primary', b.primary), read('onPrimary', b.onPrimary), ...` lê melhor que um loop sobre `Map<String, Color> Function(String)>`.
- **Duplicação que evita acoplamento de evolução**. Se mudar uma mata a outra, são duas. Se mudam juntas, é uma.

## Quando coleção nullable vale mais que sealed class

Sealed class brilha quando cada variante carrega **payload conceitualmente diferente** (`AsyncData<T>` vs `AsyncError(Object e)` vs `AsyncLoading()`). Quando todas as variantes apenas codificam **presença/ausência/restrição de uma mesma coleção**, prefira nullable:

- `null` = sem restrição.
- coleção vazia = "nada permitido" (esconde).
- coleção preenchida = "só isso".

Foi a lição do refactor de `VisualConfig`: 4 sealed hierarchies + sub-classes Open/Curated/Locked viraram 4 campos nullable num único `VisualConfig`. Saldo: −5 arquivos, −85 LOC, API mais natural, mesma expressividade.

## Pasta separada se justifica por…

1. Divergência conceitual futura provável.
2. Acoplamento conceitual diferente do resto.
3. Múltiplos arquivos com helpers privados compartilhados.

**Não** se justifica por "uma classe por arquivo" sem nada disso. Foi o critério que apagou 25 arquivos.

## Checklist antes de propor "vamos simplificar X"

- [ ] A redução é **eliminação de duplicação literal**, ou troca por abstração?
- [ ] O leitor vai precisar de comentário pra entender o resultado?
- [ ] A API pública muda? (Se sim, pare e converse).
- [ ] Existem testes cobrindo X? Vão continuar verdes sem alteração?
- [ ] Há mais de uma chamada usando o helper que vou criar? (Genéricos com 1 chamada não justificam.)

Se qualquer resposta for ruim, não simplificar.
