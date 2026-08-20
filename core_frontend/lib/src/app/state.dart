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

@visibleForTesting
const Duration coreConfiguratorPersistenceDebounce =
    Duration(milliseconds: 500);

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
    final ColorTokens current = base.colors;
    final Color on = readableTextOn(color);

    final ColorTokens overridden = switch (field) {
      CoreCustomThemeColorField.primary =>
        current.copyWith(primary: color, onPrimary: on),
      CoreCustomThemeColorField.secondary =>
        current.copyWith(secondary: color, onSecondary: on),
      CoreCustomThemeColorField.surface =>
        current.copyWith(surface: color, onSurface: on),
      CoreCustomThemeColorField.background =>
        current.copyWith(background: color, onBackground: on),
    };

    _setState(
      _state.copyWith(
        customTheme: base.copyWith(colors: overridden),
        useCustomTheme: true,
        customizedFields: <CoreCustomThemeColorField>{
          ..._state.customizedFields,
          field,
        },
      ),
    );
  }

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

    if (!_state.useCustomTheme) {
      return const <CoreContrastWarning>[];
    }
    final CoreDesignTokens? customTheme = _state.customTheme;
    if (customTheme == null) {
      return const <CoreContrastWarning>[];
    }

    final List<CoreContrastWarning> all =
        computeContrastWarnings(customTheme.colors);
    return all.where((w) {
      final CoreCustomThemeColorField? field = _pairToField(w.pair);
      return field == null || _state.customizedFields.contains(field);
    }).toList();
  }

  static CoreCustomThemeColorField? _pairToField(CoreContrastPair pair) {
    if (pair == CoreContrastPair.error) return null;
    return CoreCustomThemeColorField.values.byName(pair.name);
  }

  void setBackgroundColor(Color color) {
    final Color clamped = clampBackgroundColor(_state, color);
    _setState(_state.copyWith(backgroundColor: clamped));
  }

  void setFontScale(double value) {
    final double clamped = clampFontScale(value);
    _setState(_state.copyWith(fontScale: clamped));
  }

  void setLayoutPresetName(String name) {
    final String clamped = clampLayoutPreset(name);
    _setState(_state.copyWith(layoutPresetName: clamped));
  }

  void setLayoutMode(CoreLayoutMode mode) {
    _setState(_state.copyWith(layoutMode: mode));
  }

  void resetAll() {
    _setState(CoreConfiguratorState.defaults);
  }

  void loadPersistedState(CoreConfiguratorState next) {
    _setState(next, persist: false);
  }

  String _baselinePreset() {
    return switch (_state.themeMode) {
      CoreThemeMode.dark => 'dark',
      CoreThemeMode.light ||
      CoreThemeMode.system ||
      CoreThemeMode.custom =>
        'light',
    };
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
