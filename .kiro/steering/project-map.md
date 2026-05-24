---
inclusion: always
---

# Mapa do projeto — `core_frontend`

Lib Flutter de UI configurável (design tokens, temas, layouts adaptativos, componentes responsivos, persistência, configurator). Veja `core_frontend/ARCHITECTURE.md` para o aprofundamento; este arquivo é o atalho.

## Stack

- **Dart SDK**: `^3.10.7` — pode usar pattern matching, sealed classes, records, switch expressions.
- **Flutter**: `>=3.38.0`.
- **Deps runtime**: `flutter`, `flutter_localizations`, `meta`, `shared_preferences`.
- **Deps dev**: `flutter_lints` `^6.0.0`, `flutter_test`, `glados` (PBT), `mocktail`, `fake_async`.
- **Plataformas**: android, ios, web, windows, macos, linux (lib pura, sem plugin nativo).

## Estrutura final de `core_frontend/lib/src/`

```
src/
├── app/                     # Cola: CoreApp + state.dart (controller + 2 InheritedWidgets)
├── components/              # CoreCard, CoreList, CoreGrid, CoreCarousel, CoreAppShell, slots.dart
├── configurator/            # UI de personalização (sections.dart, visual_config.dart)
│   └── visual_config.dart   # 4 campos nullable (Open/Curated/Locked virou null/empty/non-empty)
├── design_tokens/           # 7 sub-tipos (color/typography/spacing/radius/elevation/border/motion) + agregador
├── layout/                  # core_layout.dart, layout_presets.dart (5 presets num arquivo)
├── responsive/              # core_breakpoint.dart (compact/medium/expanded/large), core_responsive.dart
├── storage/                 # core_storage_adapter.dart (interface), shared_prefs adapter, codec JSON
├── theme/                   # contrast.dart (WCAG), core_theme_mode/preset, theme_resolver.dart, presets/
└── util/
    ├── app_strings.dart     # Strings da UI do Configurator em pt-BR (sem Localizations)
    └── clamps.dart          # ÚNICA fronteira de sanitização de input (font scale, presets, cores)
```

## API pública

Tudo exportado por `lib/core_frontend.dart` (barrel raiz, **arquivo a arquivo**, sem barrels internos). `lib/src/**` é privado para consumidores.

## Estrutura de testes (`test/`)

```
test/
├── app/                  state_controller_test.dart
├── components/           core_card_border_test.dart
├── configurator/         colors_section_palette_test.dart, custom_colors_test.dart, reactivity_test.dart
├── layout/               layout_presets_test.dart
└── theme/                active_preset_name_test.dart, theme_resolver_test.dart
```

Total atual: **92 testes**, **0 issues** no analyzer.

## Pontos-chave que se repetem

- **Estado**: `CoreConfiguratorStateController` (ChangeNotifier nativo) + `CoreInheritedState` (InheritedNotifier). Sem Provider/Riverpod/MobX/Bloc.
- **Persistência**: setters do controller agendam `Timer` de 500ms (`coreConfiguratorPersistenceDebounce`) e gravam via `CoreStorageAdapter`.
- **Sanitização**: toda fronteira de input chama `util/clamps.dart`. Clamps reportam via `FlutterError.reportError` quando substituem.
- **`VisualConfig`**: classe simples com 4 campos nullable. `null` = sem restrição, vazio = seção some, preenchido = só esses valores.
- **`CoreDesignTokens`**: estende `ThemeExtension`, lido por `CoreDesignTokens.of(context)`.

## Métricas atuais

- 41 arquivos `.dart` em `lib/`.
- ~4.195 LOC.
- 110/110 testes verdes, 0 issues.
