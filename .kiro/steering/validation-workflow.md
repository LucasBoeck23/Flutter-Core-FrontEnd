---
inclusion: fileMatch
fileMatchPattern: '**/*.dart'
---

# Workflow de validação

Carregado quando edito qualquer arquivo `.dart`. Os comandos abaixo **devem** ser executados após mudanças relevantes. Cwd: `core_frontend/`.

## Após edição de qualquer arquivo em `lib/` ou `test/`

```powershell
flutter analyze --no-pub 2>&1 | Select-Object -Last 5
```

Esperado: `No issues found!`. **Zero warnings**, zero infos. Se aparecer `info` por causa de novo lint, ou corrijo ou converso.

## Após mudança comportamental

```powershell
flutter test --no-pub 2>&1 | Select-String "All tests|Some tests" | Select-Object -Last 1
```

Esperado: `+92: All tests passed!` (ou o número atual). Se diminuir, é regressão.

## Comando combinado (preferir este)

```powershell
flutter analyze --no-pub 2>&1 | Select-Object -Last 5; flutter test --no-pub 2>&1 | Select-String "All tests|Some tests" | Select-Object -Last 1
```

Use após cada onda de refactor, não só no final.

## O que **não** rodar

- `flutter run` — bloqueia, é dev server.
- `flutter pub get` sem necessidade — só quando muda `pubspec.yaml`.
- `flutter build` — não usar para validação; analyze + test são suficientes.
- `dart fix --apply` em massa sem revisar.
- Watchers (`flutter test --watch`, etc.) — bloqueiam.

## Fluxo padrão de uma onda de refactor

1. Estado atual: rodar analyze + test, confirmar baseline.
2. Aplicar mudança.
3. Rodar analyze.
4. Se 0 issues, rodar test.
5. Se ambos verdes, próxima onda. Senão, voltar e corrigir antes de avançar.

## Nunca pular validação

Não dizer "as mudanças são pequenas, deve estar ok". Se editou `.dart`, valida.

## Quando achar testes passando inesperadamente

- Em casos comuns: ótimo, segue.
- Em casos suspeitos (ex.: removi código que parecia importante mas teste não pegou): avisar o usuário antes de seguir; provavelmente falta cobertura.
