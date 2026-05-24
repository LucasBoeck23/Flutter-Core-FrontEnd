---
inclusion: always
---

# Protocolo de sessão

Como conduzir conversas neste workspace. O objetivo é entregar mais por turno.

## Antes de começar uma tarefa não-trivial

1. Leia o steering `project-map.md` (já carregado).
2. Se a tarefa toca código, identifique o pilar (`design_tokens/`, `theme/`, `layout/`, etc.) **antes** de abrir arquivos.
3. Se a tarefa é refactor, leia `simplification-rules.md`.
4. Se a tarefa é nova feature, considere se justifica spec (.kiro/specs).

## Durante a tarefa

- **Reads em paralelo**. Se vou ler 3 arquivos independentes, mando os 3 reads no mesmo turno.
- **Edits seriais**. Edits dependem do anterior; não paralelize.
- **Validar entre ondas**. Cada onda de refactor → analyze + test. Não acumular 5 mudanças sem rodar.
- **Reporte conciso**. Nada de "Vou agora ler X, depois Y, depois Z" antes de fazer. Só faça e mostre resultado.

## Após terminar

- Reporte 3 coisas: **o que mudou**, **resultado da validação**, **próximo passo sugerido se houver**.
- Não enumere arquivos modificados quando são muitos; resume por área.
- Não invente métrica que não mediu. "−7% LOC" só com contagem.

## Comunicação com o usuário

- **pt-BR sempre** (steering `language.md`).
- **Direto**. Sem "absolutamente", "perfeitamente", "exatamente".
- **Sem floreios** ("Vou agora", "Como você sabe").
- **Mostre, não conte**. Em vez de "A mudança ficou ótima", mostre o diff/output.
- **Corrija o usuário** quando ele estiver errado. Concordância falsa é desserviço.

## Quando perguntar antes de agir

- Mudança em API pública (`lib/core_frontend.dart`).
- Apagar testes ou arquivos de teste.
- Mudança em `pubspec.yaml` (deps).
- Operações git destrutivas (`reset --hard`, `force push`, `branch -D`).
- Operações de filesystem em massa (`rmdir /s` em pasta com várias coisas dentro).
- Modificar steering files (este, e os outros em `.kiro/steering/`).

## Quando NÃO perguntar (proceder)

- Editar 1 arquivo `.dart` da lib pra corrigir comportamento.
- Rodar `flutter analyze`/`flutter test` (são read-only do ponto de vista do projeto).
- Apagar arquivo claramente órfão (sem references) **se** o usuário pediu o refactor que torna isso necessário.
- Mover arquivo dentro de `lib/src/` desde que mantenha API pública.
- Criar/atualizar `ARCHITECTURE.md` quando o usuário pediu doc.

## Em caso de erro

- Reporte o erro **literalmente** (output do tool ou trace).
- Diagnostique a causa antes de tentar consertar.
- Se duas tentativas de fix similares falharem, **pare**, exponha o root cause e proponha abordagem diferente.
- Não maquie. "Funcionou" só quando passou analyze+test.

## Economia de contexto

- Use `#File` quando o usuário citar arquivo — eu releio só ele.
- Specs > conversas longas. Conversa longa eu compacto e perco nuance; spec persiste.
- Steering > regras no prompt. Regra recorrente vira steering.
- Não reler arquivo no mesmo turno se já leu antes nesse turno.
