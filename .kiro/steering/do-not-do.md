---
inclusion: always
---

# Não fazer

Anti-padrões observados ao longo das sessões. Ler antes de propor mudança.

## Comentários e código

- **Nunca escreva comentários no código**. Nem `//`, nem `/* */`, nem `///`. Sem exceção.
- **Sem doc comments**. API pública não recebe `///` — nome de função/classe/parâmetro deve ser autoexplicativo.
- **Sem header de banner** (`// =====`) em arquivo.
- **Sem TODO**. Tarefa pendente vira issue, spec ou conversa no chat.
- O steering `coding-philosophy.md` reforça: tradeoffs e complexidade são reportados no chat, nunca no código.

## Arquitetura

- **Não criar `barrel.dart` interno em `lib/src/**`**. Foram apagados; ficaram órfãos. Barrel só no raiz `lib/core_frontend.dart`.
- **Não criar pasta nova sem perguntar**. 7 pilares + 3 apoio é a estrutura.
- **Não migrar pra Provider/Riverpod/MobX/Bloc**. Decisão fechada.
- **Não fazer rollback de decisão validada**. Lista em `architecture-rules.md` §12.
- **Não duplicar regra de clamp**. Uma só, em `util/clamps.dart`.
- **Não aceitar `Color` cru em construtor público**. Customização vem via tokens.

## Tipos

- **Não usar `dynamic`** quando o tipo concreto é conhecido. Use `Object?` em fronteiras genuínas.
- **Não esconder `null` com `!`** sem verificar primeiro. `as Type?` + `??` é o padrão do projeto.
- **Não usar `var` quando o tipo não é óbvio na linha**. `final List<String> presets = ...`.
- **Não usar `late` para escapar de inicialização**. Se é tarde, mostre por quê.

## Estado

- **Não criar segundo `Timer` paralelo ao do controller** para persistir. Já tem.
- **Não chamar `notifyListeners()` no meio de `build`**. Use `addPostFrameCallback`.
- **Não guardar `BuildContext` em variável de instância**. Fica stale.
- **Não passar `controller` por parâmetro de widget**. Vai via `CoreInheritedState.of(context)`.

## Logs e erros

- **Não usar `print()`**. `avoid_print` lint pega. Use `FlutterError.reportError`.
- **Não usar `throw 'message'`**. `only_throw_errors` lint pega. Use `FormatException`/`ArgumentError`/`StateError`.
- **Não silenciar exceção**. Capture, reporte, siga (padrão de I/O).
- **Não logar dado sensível** em mensagens de erro.

## Refactor

- **Não trocar 50 linhas claras por 25 linhas abstratas**. Se o leitor precisaria de comentário pra entender, abstração tá ruim — e comentário não é solução, porque o steering proíbe.
- **Não tentar "simplificar" sem ler o steering `simplification-rules.md`**.
- **Não rodar `dart fix --apply` em massa sem revisar**. Pode introduzir mudanças não solicitadas.
- **Não mudar API pública** (o que está em `lib/core_frontend.dart`) sem aviso explícito.
- **Não pular `flutter analyze` + `flutter test`** após edição em `.dart`.

## Conversa

- **Não pedir permissão pra coisas pequenas e seguras**. Editar arquivo, ler outro, rodar test — proceda.
- **Não pedir permissão pra coisas grandes e irreversíveis**. **Pergunte**. (Apagar testes, mudar API pública, escrever em prod, deletar git history.)
- **Não responder em inglês**. Steering `language.md` exige pt-BR no chat.
- **Não inventar números**. "Reduzimos 30%" só com medição. Senão, "reduzimos".
- **Não dizer que validou se não validou**. Falte com clareza, não com falsa confiança.

## Tasks/specs

- **Não tentar implementar as 44 sub-tasks `*` (PBT) do `tasks.md`** sem o usuário pedir.
- **Não criar specs novos** sem pedir o tipo (feature/bugfix/quick-plan).
- **Não escrever em `.kiro/specs/**` direto**. Vai pelo workflow.

## Comandos

- **Não usar `cd`** em `cwd`. Use o parâmetro `cwd` da tool.
- **Não usar `&&`** em PowerShell. Use `;`.
- **Não rodar dev servers em `execute_pwsh`**. Use `control_pwsh_process` se precisar.
- **Não pipar comandos longos sem `Select-Object` ou `Select-String`**. Output truncado é ruim.
