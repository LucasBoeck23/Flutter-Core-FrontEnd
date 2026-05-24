# core_frontend

A Flutter library that ships the **UI Core System** — a coherent set of
presentation-layer building blocks for crafting consistent, responsive,
accessible and end-user-personalizable apps for mobile, tablet, web and
desktop.

The library is organized around seven pillars: **Design Tokens**,
**Theme System**, **Configurator**, **End-User Personalization**,
**Responsive System**, **Component Library** and **Layout System**.

## Quick Start

Add `core_frontend` to your `pubspec.yaml`, then wrap your app with
`CoreApp`:

```dart
import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(
    CoreApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('core_frontend demo')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: CoreCard(
            title: Text('Welcome'),
            subtitle: Text('Responsive, themed, accessible by default.'),
            content: Text(
              'Drop a CoreConfigurator anywhere to let end users '
              'tweak theme, fonts and layout at runtime.',
            ),
          ),
        ),
      ),
    ),
  );
}
```

`CoreApp` registers the active `CoreDesignTokens` on `ThemeData`,
propagates the user's font scale through `MediaQuery.textScaler`, and
exposes a state controller to descendants — read it from any
`BuildContext` with `CoreInheritedState.of(context)`.

## Pillars Overview

The UI Core System is composed of seven cooperating pillars:

1. **Design Tokens** — typed source of truth for colors, typography,
   spacing, radii, elevation, borders and motion, exposed through a
   `ThemeExtension<CoreDesignTokens>`.
2. **Theme System** — fixed `light`, `dark` and `high_contrast` presets
   with `system` theme-mode tracking and custom-theme overrides built on
   top of any preset.
3. **Configurator** — a single widget (`CoreConfigurator`) the consumer
   developer plugs in once so end users can change theme, font, color
   and layout at runtime.
4. **End-User Personalization** — safe-by-design preferences (font
   scale, font family, background color, theme mode, layout mode) with
   central clamps that prevent broken UI states.
5. **Responsive System** — Material 3 window-size breakpoints
   (`compact`, `medium`, `expanded`, `large`) and a generic
   `CoreResponsive<T>` value for declaring per-breakpoint settings.
6. **Component Library** — generic responsive components (`CoreCard`,
   `CoreList`, `CoreCarousel`, `CoreGrid`, `CoreAppShell`) with named
   slots and component variants.
7. **Layout System** — opinionated layout presets and free-form custom
   layouts that compose generic components into full screens.

## Breakpoints

The library classifies the screen via `CoreBreakpoint.of(context)` from
the logical width reported by `MediaQuery.sizeOf(context).width`,
following the Material 3 window-size classes.

| Breakpoint | Logical width range |
| --- | --- |
| `compact` | `< 600 dp` |
| `medium` | `[600, 905) dp` |
| `expanded` | `[905, 1240) dp` |
| `large` | `>= 1240 dp` |

Use `CoreResponsive<T>` to express different values per breakpoint:

```dart
final padding = CoreResponsive<double>(
  defaultValue: 16,
  compact: 8,
  expanded: 24,
  large: 24,
);
```

## Identifiers

The tables below list the string identifiers and enum values the
library accepts on its public API. Pass them as written when reading
from configuration, deserializing state or selecting a preset.

### Theme presets

| Identifier | Description |
| --- | --- |
| `light` | Default light preset; background luminance `>= 0.7`. |
| `dark` | Default dark preset; background luminance `<= 0.2`. |
| `high_contrast` | Accessibility preset; pair contrast ratio `>= 7.0`. |

Resolve a preset with `CoreThemePreset.byName(String)` or list the
registered identifiers with `CoreThemePreset.list()`.

### Layout presets

| Identifier | Intent |
| --- | --- |
| `classic_feed` | Header, primary feed, optional footer. |
| `hero_list` | Hero region above a primary list. |
| `dashboard_grid` | Primary and secondary regions in a `2:1` grid on `expanded`/`large`. |
| `sidebar_content` | Sidebar (`240–360 dp`) plus primary content on `expanded`/`large`. |
| `master_detail` | Master and detail regions in a `1:2` split on `expanded`/`large`. |

Resolve a layout preset with `CoreLayoutPreset.byName(String)` or list
the registered identifiers with `CoreLayoutPreset.list()`. On the
`compact` breakpoint every preset stacks its slots vertically in the
canonical order `[header, hero, sidebar, master, primary, secondary,
detail, footer]`.

### Configurator sections

The `CoreConfigurator` widget renders the following sections by
default; pass a subset to `CoreConfigurator(sections: ...)` to limit
which controls are shown.

| Section | Controls |
| --- | --- |
| `theme` | Theme mode and theme preset. |
| `colors` | Background color from the active palette and per-token color overrides. |
| `font` | Font scale slider and font-family selector. |
| `layout` | Layout mode and layout preset. |
| `accessibility` | Reset shortcuts and visibility toggles. |

### Component variants

Every generic component that accepts a `variant` ships with a default
value and one or more alternates.

| Component | Variant enum | Values | Default |
| --- | --- | --- | --- |
| `CoreCard` | `CoreCardVariant` | `elevated`, `filled`, `outlined` | `elevated` |
| `CoreList` | `CoreListVariant` | `divided`, `cards`, `plain` | `divided` |

`CoreCarousel`, `CoreGrid` and `CoreAppShell` adapt purely through the
active breakpoint and do not expose a variant enum.

## End-user personalization

| Setting | Range / values | Notes |
| --- | --- | --- |
| Font scale | `[0.85, 1.50]`, step `0.05` | Applied via `MediaQuery.textScaler`. |
| Font family | `system`, `serif`, `mono` | Replaces `TextStyle.fontFamily` across all typography tokens. |
| Background color | Per-preset palettes (`light`, `dark`) | Each color guarantees `contrastRatio >= 4.5` against the preset's `onBackground`. |
| Theme mode | `system`, `light`, `dark`, `custom` | `system` tracks `MediaQuery.platformBrightnessOf`. |
| Layout mode | `preset`, `custom` | `custom` renders a `CoreCustomLayout` of up to 12 slots. |

Out-of-range or unknown values are clamped to documented fallbacks
(`light`, `classic_feed`, `system`, etc.) and reported once via
`FlutterError.reportError`.

## Persistence

`CoreApp` reads and writes the configurator state through a
`CoreStorageAdapter`. The default implementation,
`CoreSharedPreferencesStorageAdapter`, persists the JSON-encoded state
under the key `core_frontend.configurator_state` in
`shared_preferences`. Provide your own adapter to redirect reads and
writes to a different backend; failures fall back to defaults and are
reported via `FlutterError.reportError`.

## Localization

The configurator strings ship in two locales: `en` and `pt_BR`. When
the active locale is neither available, the library falls back to
`en`. `CoreApp` auto-includes `CoreLocalizationsDelegate` plus the
standard `flutter_localizations` delegates when `localizationsDelegates`
is not provided.

## Example

A runnable example app lives under [`example/`](example/) and
demonstrates `CoreApp`, `CoreConfigurator`, every generic component,
every theme preset and every layout preset.
