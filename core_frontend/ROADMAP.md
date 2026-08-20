# Roadmap — `core_frontend`

Documento vivo. Lista o estado atual do core, melhorias pequenas que cabem hoje e frentes maiores para evoluir o produto. **Nada aqui é decisão tomada para implementação imediata** — é insumo de planejamento.

Princípio orientador (não-negociável): manter código **legível e manutenível**. Cada onda abaixo só vale a pena se mantiver os 7 pilares estáveis e a API pública intocada (ver `.kiro/steering/architecture-rules.md` §11).

---

## 1. Estado atual (junho 2026)

Snapshot honesto, não-promocional.

### O que está sólido

| Área | Estado | Observação |
|---|---|---|
| Design tokens | 7 sub-tipos imutáveis com `copyWith`/`==`/`hashCode` | `ColorTokens`, `TypographyTokens`, `SpacingTokens`, `RadiusTokens`, `BorderTokens`, `ElevationTokens`, `MotionTokens` |
| Theming | `resolveTheme` puro, com `CoreThemeMode.system` lendo `platformBrightness` do SO | Bom |
| Acessibilidade | `Semantics` em todos os componentes públicos; contraste WCAG validado | Sólido |
| Responsivo | `CoreBreakpoint` em 4 faixas Material 3 + `CoreResponsive<T>` | Sólido |
| Layouts | 5 presets clássicos + 5 presets de role (10 no total) | Cobertura ampla |
| Estado | `ChangeNotifier` nativo + `InheritedNotifier`; persistência debounced | Sem deps externas |
| Validação | 129 testes verdes, 0 issues no analyzer | Baseline saudável |

### Achados de auditoria (melhorias pequenas, baixo risco)

| # | Achado | Onde | Impacto |
|---|---|---|---|
| A1 | `MotionTokens` existe mas **nenhum componente o consome**. Token órfão. | `design_tokens/motion_tokens.dart` | Animações usam durações hardcoded ou nenhuma |
| A2 | `CoreApp.showPerformanceOverlay = true` por **default** — overlay aparece em release. | `app/core_app.dart` | Provável bug: deveria ser `false` |
| A3 | `MediaQuery(textScaler: TextScaler.linear(state.fontScale))` **substitui** o textScaler do SO em vez de compor. | `app/core_app.dart` | Usuário que aumentou fonte no SO perde a configuração |
| A4 | `themeAnimationDuration: Duration.zero` — troca de tema é abrupta. | `app/core_app.dart` | Decisão consciente ou herança? Documentar ou usar `MotionTokens.durationMedium` |
| A5 | `MediaQuery.boldText`, `accessibleNavigation`, `disableAnimations` não são lidos. | Toda a lib | Compliance incompleto com preferências do SO |

A1 a A5 são correções pequenas (cada uma cabe em um PR de poucas linhas). Não fazem parte das ondas; fazem parte de "limpar a casa".

### O que falta para diferencial comercial real

Em uma frase: **a lib expõe tokens e widgets bem estruturados, mas não usa o que diferencia Flutter de WebView/PWA**.

- Sem `Shortcuts`/`Actions` (atalhos de teclado em desktop e produtividade).
- Sem `FocusTraversalOrder` declarativo (acessibilidade enterprise).
- Sem `Hero` ou `AnimatedSwitcher` em transições (qualidade nativa percebida).
- Sem `HapticFeedback` em interações importantes (Android/iOS).
- Sem hook para Material 3 dynamic color (Android 12+).

---

## 2. Onda 1 — Microinterações coerentes

**Problema**: animações inconsistentes ou ausentes. Sem `MotionTokens` aplicados, cada componente sai com timing diferente. Percepção de "app barato".

**Proposta**:

- Componentes (`CoreCard`, `CoreList`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`) consomem `MotionTokens.of(context)` para suas animações internas (hover, tap, expand, swap).
- `CoreApp` aplica `themeAnimationDuration: tokens.motion.durationMedium` para suavizar troca de tema.
- Adicionar `CoreFadeSwitcher` (wrapper fino sobre `AnimatedSwitcher`) com curva e duração dos tokens — uso opcional.

**Diferencial vs PWA**: 60/120fps consistentes via Skia, sem jitter de compositor.

**Esforço**: ~1 dia. Não muda API pública (componentes ganham comportamento, não parâmetro novo).

**Risco**: baixo. Cobertura de testes existente pega regressão de layout.

**Critério de aceite**:
- Todos os componentes usam `MotionTokens` em pelo menos uma animação.
- Toggle de tema anima em `durationMedium`.
- Testes verdes, 0 issues.

---

## 3. Onda 2 — Theming reativo a SO

**Problema**: o tema só reage ao configurador interno. Usuário que muda o tema do SO precisa abrir o configurador.

**Proposta**:

- `CoreApp` ouve mudanças em `MediaQuery.platformBrightnessOf` e re-resolve quando o usuário está em `CoreThemeMode.system`. Boa parte já existe; só garantir que o cache do tema invalida em mudança.
- Adicionar parâmetro opcional `dynamicColorScheme` em `CoreApp`. Quando passado (consumidor opta-in via `package:dynamic_color`), o `theme_resolver` mistura com tokens existentes.
- Ler e respeitar `MediaQuery.boldText` (multiplica peso da typography), `disableAnimations` (zera durações de motion), `accessibleNavigation` (aumenta touch targets se ativo).

**Diferencial vs PWA**: PWA não tem acesso ao wallpaper do Android. Apps que usam dynamic color ganham um "feel" oficial.

**Esforço**: ~1 dia. Adiciona um parâmetro opcional na API pública (`CoreApp.dynamicColorScheme`); demais mudanças são internas.

**Risco**: baixo a médio. `dynamic_color` é dep do consumidor, não da lib (mantém pureza).

**Critério de aceite**:
- Trocar tema do SO atualiza UI sem `setState` manual.
- `MediaQuery.boldText`, `disableAnimations` afetam render.
- Teste de regressão para troca de `platformBrightness`.

---

## 4. Onda 3 — Input adaptativo

**Problema**: a lib é pensada como touch-first. Em desktop/web sem teclado nativo, produtividade fica comprometida. Apps enterprise dependem disso.

**Proposta**:

- `CoreShortcuts` (novo arquivo em `lib/src/input/`): mapa de `LogicalKeySet` → `Intent` canônicos (`SaveIntent`, `EscapeIntent`, `NextItemIntent`, `PreviousItemIntent`, `CommitIntent`).
- Componentes que fazem sentido (`CoreList`, `CoreCarousel`, `CoreAppShell`) registram `Actions` correspondentes via `ActionsScope` interno. Comportamento default não obriga consumidor a configurar nada.
- `FocusTraversalOrder` declarativo nos layouts presets (header → primary → secondary → footer).

**Diferencial vs PWA**: shortcuts e foco em PWA dependem do navegador. Em Flutter o comportamento é determinístico e cross-plataforma.

**Esforço**: ~2 dias. Cria pasta nova `input/` (justifica pelos critérios em `simplification-rules.md`: múltiplos arquivos de mesmo papel — `intents.dart`, `shortcuts.dart`, `actions.dart`).

**Risco**: médio. Precisa cobrir bem com widget tests para garantir que shortcuts não conflitam com app consumidor.

**Critério de aceite**:
- Tab navega entre slots na ordem declarada.
- Esc fecha drawers/modais.
- Setas navegam itens em `CoreList`/`CoreCarousel`.

---

## 5. Onda 4 — Plataformas nativas (haptic + window chrome)

**Problema**: a lib não toca em APIs nativas que vendem percepção de app real.

**Proposta**:

- `CoreHaptics` (novo arquivo em `lib/src/util/`): wrapper sobre `HapticFeedback` com toggle global (`CoreApp.hapticsEnabled`). Componentes chamam quando ações importantes ocorrem (toggle, swipe-to-dismiss, primary action).
- `CoreSystemChrome` (opcional, talvez até fora da lib): tokens para predictive back (Android 14+), traffic lights (macOS), immersive mode. Documentar como **não** vai entrar na lib — é responsabilidade do consumer — mas oferecer recipes no `README.md`.

**Diferencial vs PWA**: haptic em PWA não é confiável; iOS bloqueia. Predictive back é Android 14+ exclusivo.

**Esforço**: ~1 dia para haptic. SystemChrome fica como doc, não código.

**Risco**: baixo. Toggle global garante zero impacto se desativado.

**Critério de aceite**:
- Toggle de tema, primary action, swipe-to-dismiss têm haptic light.
- `CoreApp.hapticsEnabled = false` desliga em todos os componentes.

---

## 6. Onda 5 — Persistência tipada e segura

**Problema**: `CoreStorageAdapter` lê/escreve `Map<String, Object?>` único. Para dados maiores ou sensíveis isso não escala.

**Proposta**:

- Manter `CoreStorageAdapter` como está (compat).
- Adicionar `CoreSecureStorageAdapter` (interface) para credenciais. Implementação fica fora da lib (consumer escolhe `flutter_secure_storage` ou outro).
- Adicionar `CoreKeyValueStore<T>` (genérico) que serializa/deserializa via `Codec<T, Map<String, Object?>>` declarado pelo consumidor. Resolve "preciso guardar mais que o estado do configurador".

**Diferencial vs PWA**: file system nativo + SQLite nativo em mobile/desktop. PWA depende de IndexedDB com cota imprevisível.

**Esforço**: ~2 dias.

**Risco**: médio. Mexer em storage exige cuidado com migração.

**Critério de aceite**:
- Dois adapters concretos no test (`InMemorySecureStorageAdapter`, `InMemoryKeyValueStore`) demonstram a interface.
- API pública estendida sem quebrar consumidores existentes.

---

## 7. Anti-roadmap (decisões já tomadas que não voltam)

Para evitar relitigar:

- **Não migrar para Provider/Riverpod/Bloc/MobX**. ChangeNotifier nativo é decisão fechada.
- **Não criar `barrel.dart` interno em `lib/src/**`**. Barrel só no raiz.
- **Não voltar a `VisualConfig` com sealed classes Open/Curated/Locked**. Coleções nullable resolvem.
- **Não fundir sub-tipos de tokens** (`ColorTokens` + `TypographyTokens` + ...). Cada um é dimensão independente.
- **Não criar Custom Render Objects** próprios. Skia/Material já cobrem.
- **Não adicionar dependências de animação pesadas** (Rive, Lottie complexo). Material + `MotionTokens` bastam.
- **Não criar Example_App dentro da lib**. Quando voltar, será projeto separado consumindo o pacote.

---

## 8. Critério geral por onda

Toda onda só é aceita se:

- [ ] `flutter analyze --no-pub` retorna `No issues found!`.
- [ ] `flutter test --no-pub` passa todos os testes.
- [ ] API pública em `lib/core_frontend.dart` não tem **breaking change** (acréscimos OK; remoções/mudanças de assinatura, não).
- [ ] `simplification-rules.md` respeitado: nenhuma "abstração que precisa de comentário pra entender".
- [ ] Doc atualizada (`ARCHITECTURE.md` se mudou estrutura, `README.md` se mudou uso).

---

## 9. Ordem sugerida de execução

Quando decidir começar:

1. **Limpeza** (achados A1-A5). Não é onda; é dia de manutenção.
2. **Onda 1** (motion). Maior impacto visual percebido por menor esforço.
3. **Onda 2** (theming reativo). Compliance com SO.
4. **Onda 4** (haptic). Quick win mobile.
5. **Onda 3** (input adaptativo). Desktop/produtividade.
6. **Onda 5** (persistência). Quando produto pedir offline-first sério.

Total estimado: ~7 dias de trabalho focado para Ondas 1-4. Onda 5 sob demanda.
