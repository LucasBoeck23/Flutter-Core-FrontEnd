library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../configurator/core_configurator_state.dart';
import '../configurator/visual_config.dart';
import '../design_tokens/color_tokens.dart';
import '../design_tokens/core_design_tokens.dart';
import '../layout/core_layout_mode.dart';
import '../storage/configurator_state_codec.dart';
import '../storage/core_storage_adapter.dart';
import '../theme/contrast.dart';
import '../theme/core_theme_mode.dart';
import '../theme/core_theme_preset.dart';
import '../theme/theme_resolver.dart';
import '../util/clamps.dart';

/// Debounce window before persisting state changes through the storage
/// adapter. Exposed for testing only.
@visibleForTesting
const Duration coreConfiguratorPersistenceDebounce =
    Duration(milliseconds: 500);

/// Live state of the configurator. Owns a [CoreConfiguratorState] snapshot
/// that the UI renders from, and exposes setters that clamp inputs and
/// schedule debounced writes to the [CoreStorageAdapter].
class CoreConfiguratorStateController extends ChangeNotifier {
  CoreConfiguratorStateController({
    required CoreConfiguratorState initialState,
    CoreStorageAdapter? storage,
  })  : _state = initialState,
        _storage = storage;

  CoreConfiguratorState _state;
  final CoreStorageAdapter? _storage;
  Timer? _writeTimer;
  bool _disposed = false;

  CoreConfiguratorState get state => _state;

  // ---------------------------------------------------------------------
  // Theme
  // ---------------------------------------------------------------------

  void setThemeMode(CoreThemeMode mode) {
    _setState(syncBackgroundWithActivePreset(_state.copyWith(themeMode: mode)));
  }

  void setThemePreset(String name) {
    final String clamped = clampThemePreset(name);
    _setState(
      syncBackgroundWithActivePreset(
        _state.copyWith(themePresetName: clamped),
      ),
    );
  }

  void setHighContrast({required bool enabled}) {
    final String nextPreset = enabled ? 'high_contrast' : _baselinePreset();
    if (nextPreset == _state.themePresetName) {
      return;
    }
    _setState(
      syncBackgroundWithActivePreset(
        _state.copyWith(themePresetName: nextPreset),
      ),
    );
  }

  void setCustomThemeColor(CoreCustomThemeColorField field, Color color) {
    final CoreDesignTokens base = _state.customTheme ??
        CoreThemePreset.byName(_state.themePresetName).tokens;
    final ColorTokens currentColors = base.colors;

    // Para cada cor de "container" (primary, secondary, surface, background)
    // o `on*` correspondente é recalculado automaticamente pela luminância:
    // texto preto sobre fundo claro, branco sobre fundo escuro. Isso evita
    // contraste 1:1 quando o usuário escolhe, por exemplo, primary branca.
    final Color readableOn = _readableOn(color);

    final ColorTokens overriddenColors;
    switch (field) {
      case CoreCustomThemeColorField.primary:
        overriddenColors = currentColors.copyWith(
          primary: color,
          onPrimary: readableOn,
        );
      case CoreCustomThemeColorField.secondary:
        overriddenColors = currentColors.copyWith(
          secondary: color,
          onSecondary: readableOn,
        );
      case CoreCustomThemeColorField.surface:
        overriddenColors = currentColors.copyWith(
          surface: color,
          onSurface: readableOn,
        );
      case CoreCustomThemeColorField.background:
        overriddenColors = currentColors.copyWith(
          background: color,
          onBackground: readableOn,
        );
    }
    final CoreDesignTokens nextCustomTheme = base.copyWith(
      colors: overriddenColors,
    );
    // Mexer numa cor liga automaticamente o toggle de paleta personalizada.
    // O field é registrado em customizedFields pra UI saber distinguir
    // "escolhido pelo usuário" vs "herdado do preset".
    final Set<CoreCustomThemeColorField> nextCustomized =
        <CoreCustomThemeColorField>{..._state.customizedFields, field};
    _setState(
      _state.copyWith(
        customTheme: nextCustomTheme,
        useCustomTheme: true,
        customizedFields: nextCustomized,
      ),
    );
  }

  /// Cor de texto legível sobre [bg]. Preto puro para fundos claros,
  /// branco puro para fundos escuros. Centralizado para garantir que
  /// nunca aconteça texto invisível em cima de cor escolhida pelo usuário.
  static Color _readableOn(Color bg) {
    return relativeLuminance(bg) > 0.5
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }

  /// Ativa/desativa a aplicação da paleta personalizada. Não destrói o
  /// [CoreConfiguratorState.customTheme] guardado — ao reativar, as cores
  /// voltam.
  void setUseCustomTheme({required bool enabled}) {
    if (_state.useCustomTheme == enabled) {
      return;
    }
    _setState(_state.copyWith(useCustomTheme: enabled));
  }

  void resetTheme() {
    final CoreConfiguratorState cleared = _state.clearCustomTheme();
    final CoreThemeMode resolvedMode = _state.themeMode == CoreThemeMode.custom
        ? CoreThemeMode.system
        : _state.themeMode;
    _setState(
      syncBackgroundWithActivePreset(
        cleared.copyWith(
          themeMode: resolvedMode,
          useCustomTheme: false,
          customizedFields: const <CoreCustomThemeColorField>{},
        ),
      ),
    );
  }

  List<CoreContrastWarning> get contrastWarnings {
    // Avisos só fazem sentido quando o usuário está aplicando o custom.
    if (!_state.useCustomTheme) {
      return const <CoreContrastWarning>[];
    }
    final CoreDesignTokens? customTheme = _state.customTheme;
    if (customTheme == null) {
      return const <CoreContrastWarning>[];
    }
    // Filtra warnings: considera apenas pares cujos fields o usuário
    // efetivamente customizou. Pares herdados do preset base já têm
    // contraste validado. Warnings sem field correspondente (ex: error)
    // sempre passam.
    final List<CoreContrastWarning> all =
        computeContrastWarnings(customTheme.colors);
    return all.where((w) {
      final CoreCustomThemeColorField? field = _pairToField(w.pair);
      return field == null || _state.customizedFields.contains(field);
    }).toList();
  }

  /// Mapeia um par de contraste pro field correspondente do picker, ou
  /// `null` quando não há picker (caso de `error`). Usado para filtrar
  /// warnings de pares que o usuário ainda não tocou.
  static CoreCustomThemeColorField? _pairToField(CoreContrastPair pair) {
    switch (pair) {
      case CoreContrastPair.primary:
        return CoreCustomThemeColorField.primary;
      case CoreContrastPair.surface:
        return CoreCustomThemeColorField.surface;
      case CoreContrastPair.background:
        return CoreCustomThemeColorField.background;
      case CoreContrastPair.error:
        return null;
    }
  }

  // ---------------------------------------------------------------------
  // Background palette pick
  // ---------------------------------------------------------------------

  void setBackgroundColor(Color color) {
    final Color clamped = clampBackgroundColor(_state, color);
    _setState(_state.copyWith(backgroundColor: clamped));
  }

  // ---------------------------------------------------------------------
  // Font scale
  // ---------------------------------------------------------------------

  void setFontScale(double value) {
    final double clamped = clampFontScaleReporting(value);
    _setState(_state.copyWith(fontScale: clamped));
  }

  // ---------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------

  void setLayoutPresetName(String name) {
    final String clamped = clampLayoutPreset(name);
    _setState(_state.copyWith(layoutPresetName: clamped));
  }

  void setLayoutMode(CoreLayoutMode mode) {
    _setState(_state.copyWith(layoutMode: mode));
  }

  // ---------------------------------------------------------------------
  // Lifecycle / global resets / hydration
  // ---------------------------------------------------------------------

  void resetAll() {
    _setState(CoreConfiguratorState.defaults);
  }

  /// Replaces the state with a snapshot loaded from persistent storage.
  /// Does not schedule a write (we just read the same data).
  void loadPersistedState(CoreConfiguratorState next) {
    _setState(next, persist: false);
  }

  String _baselinePreset() {
    switch (_state.themeMode) {
      case CoreThemeMode.dark:
        return 'dark';
      case CoreThemeMode.light:
      case CoreThemeMode.system:
      case CoreThemeMode.custom:
        return 'light';
    }
  }

  void _setState(CoreConfiguratorState next, {bool persist = true}) {
    if (next == _state) {
      return;
    }
    _state = next;
    notifyListeners();
    if (persist) {
      _scheduleWrite();
    }
  }

  void _scheduleWrite() {
    if (_disposed || _storage == null) {
      return;
    }
    _writeTimer?.cancel();
    _writeTimer = Timer(coreConfiguratorPersistenceDebounce, _flushWrite);
  }

  void _flushWrite() {
    if (_disposed) {
      return;
    }
    final CoreStorageAdapter? storage = _storage;
    if (storage == null) {
      return;
    }
    final Map<String, Object?> json = coreSerializeConfiguratorState(_state);
    Future<void> writeFuture;
    try {
      writeFuture = storage.write(json);
    } on Object catch (error, stack) {
      _reportWriteFailure(error, stack);
      return;
    }
    writeFuture.then<void>(
      (_) {},
      onError: _reportWriteFailure,
    );
  }

  void _reportWriteFailure(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'core_frontend',
        context: ErrorDescription(
          'persisting CoreConfiguratorState through CoreStorageAdapter; '
          'in-memory state preserved',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _writeTimer?.cancel();
    _writeTimer = null;
    super.dispose();
  }
}

/// Propagates the live [CoreConfiguratorStateController] through the widget
/// tree. Subscribers (the Configurator and its sections) rebuild whenever
/// any setter mutates the underlying [CoreConfiguratorState].
class CoreInheritedState
    extends InheritedNotifier<CoreConfiguratorStateController> {
  const CoreInheritedState({
    super.key,
    required CoreConfiguratorStateController controller,
    required super.child,
  }) : super(notifier: controller);

  static CoreConfiguratorStateController of(BuildContext context) {
    final CoreInheritedState? inherited =
        context.dependOnInheritedWidgetOfExactType<CoreInheritedState>();
    if (inherited == null || inherited.notifier == null) {
      throw FlutterError(
        'CoreInheritedState.of() was called from a context that does not '
        'contain a CoreApp ancestor.',
      );
    }
    return inherited.notifier!;
  }
}

/// Propagates the developer-supplied [VisualConfig] through the widget
/// tree. The config is immutable for the lifetime of [CoreApp], so a plain
/// [InheritedWidget] is enough — no listener mechanics required.
class CoreInheritedVisualConfig extends InheritedWidget {
  const CoreInheritedVisualConfig({
    super.key,
    required this.config,
    required super.child,
  });

  final VisualConfig config;

  static VisualConfig of(BuildContext context) {
    final CoreInheritedVisualConfig? inherited = context
        .dependOnInheritedWidgetOfExactType<CoreInheritedVisualConfig>();
    if (inherited == null) {
      throw FlutterError(
        'CoreInheritedVisualConfig.of() was called from a context that does '
        'not contain a CoreApp ancestor.',
      );
    }
    return inherited.config;
  }

  @override
  bool updateShouldNotify(CoreInheritedVisualConfig oldWidget) =>
      !identical(oldWidget.config, config);
}
