---
name: flutter-validation
description: Workflow padrão de validação Flutter (analyze + test) com tratamento de output truncado e diagnóstico de regressão.
keywords: ["flutter", "test", "analyze", "validation", "lint"]
---

# Skill: validação Flutter

Encapsula o ritual de validação após edições em código Dart/Flutter neste workspace. Carregar quando: vou rodar testes, vou validar uma onda de refactor, ou o usuário pediu "valida".

## Comandos canônicos

Cwd: `core_frontend/` (ou o package Flutter relevante).

### Analyzer

```powershell
flutter analyze --no-pub 2>&1 | Select-Object -Last 5
```

Esperado: `No issues found! (ran in Xs)`. Qualquer warning ou info conta como falha.

### Testes

```powershell
flutter test --no-pub 2>&1 | Select-String "All tests|Some tests" | Select-Object -Last 1
```

Esperado: `+N: All tests passed!`. Output completo é truncado pelo Select-String para ficar limpo.

### Combinado

```powershell
flutter analyze --no-pub 2>&1 | Select-Object -Last 5; flutter test --no-pub 2>&1 | Select-String "All tests|Some tests" | Select-Object -Last 1
```

## Procedimento

1. **Antes de modificar**: rodar combinado para baseline. Anotar contagem de testes.
2. **Após cada onda**: rodar combinado. Comparar com baseline.
3. **Se analyze quebrou**: ler output completo (sem `Select-Object`), corrigir, repetir.
4. **Se test quebrou**:
   - Identificar quais testes falharam: `flutter test --no-pub 2>&1 | Select-String "FAIL|FAILED|Expected"`.
   - Ler o teste falho com `read_file`.
   - Decidir: regressão real (corrigir código) ou teste obsoleto (corrigir/remover teste com confirmação).
5. **Se test caiu de N para N-X**: regressão. Não seguir adiante.

## Casos especiais

### Output vazio ou truncado

Se `Select-String "All tests"` não retornar linha, rodar sem filtro:
```powershell
flutter test --no-pub 2>&1 | Select-Object -Last 30
```

### Exit code 1 com "No issues found"

Acontece em PowerShell quando há warnings em logs do Flutter. Se a linha de "All tests passed" aparece, está verde.

### Property tests com `glados`

Property tests podem demorar mais. Aceitar até 30s por suite. Se travar, há bug que `glados` está achando: parar e investigar.

## O que NÃO fazer

- Não rodar `flutter run`, `flutter pub get` em loop, ou `flutter build` para validar — analyze + test bastam.
- Não rodar com `--watch`. Não usar `control_pwsh_process` para isso.
- Não dizer "deve estar verde" sem rodar.
- Não considerar "passa em alguns" como sucesso.

## Após validação

Reportar:
- Issues no analyzer (deve ser 0).
- Testes passando (deve ser igual ou maior que baseline).
- Tempo de execução (útil pra detectar lentidão).
