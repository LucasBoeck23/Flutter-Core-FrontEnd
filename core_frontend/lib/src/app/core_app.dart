library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../configurator/core_configurator_state.dart';
import '../configurator/visual_config.dart';
import '../storage/configurator_state_codec.dart';
import '../storage/core_shared_preferences_storage_adapter.dart';
import '../storage/core_storage_adapter.dart';
import '../theme/theme_resolver.dart';
import 'state.dart';

class CoreApp extends StatefulWidget {
  const CoreApp({
    super.key,
    required this.home,
    this.visual = VisualConfig.open,
    this.storage,
    this.initialState,
    this.localizationsDelegates,
    this.supportedLocales,
    this.builder,
    this.showPerformanceOverlay = false,
  });

  final Widget home;
  final VisualConfig visual;
  final CoreStorageAdapter? storage;
  final CoreConfiguratorState? initialState;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale>? supportedLocales;
  final TransitionBuilder? builder;

  final bool showPerformanceOverlay;

  @override
  State<CoreApp> createState() => _CoreAppState();
}

const List<LocalizationsDelegate<dynamic>> _defaultLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const List<Locale> _defaultSupportedLocales = <Locale>[
  Locale('pt', 'BR'),
];

class _CoreAppState extends State<CoreApp> {
  late final CoreConfiguratorStateController _controller;
  late final CoreStorageAdapter _storage;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? const CoreSharedPreferencesStorageAdapter();
    _controller = CoreConfiguratorStateController(
      initialState: widget.initialState ?? CoreConfiguratorState.defaults,
      storage: _storage,
    );
    unawaited(_loadPersistedState());
  }

  Future<void> _loadPersistedState() async {
    try {
      final Map<String, Object?> json = await _storage.read();
      if (!mounted || json.isEmpty) return;
      _controller.loadPersistedState(coreDeserializeConfiguratorState(json));
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'core_frontend',
          context: ErrorDescription(
            'reading persisted CoreConfiguratorState; '
            'falling back to defaults',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Brightness platformBrightness =
        MediaQuery.platformBrightnessOf(context);

    final Iterable<LocalizationsDelegate<dynamic>> delegates =
        widget.localizationsDelegates ?? _defaultLocalizationsDelegates;
    final Iterable<Locale> locales =
        widget.supportedLocales ?? _defaultSupportedLocales;

    return CoreInheritedVisualConfig(
      config: widget.visual,
      child: CoreInheritedState(
        controller: _controller,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, Widget? _) {
            final CoreConfiguratorState state = _controller.state;
            final ResolvedTheme resolved =
                resolveTheme(state, platformBrightness);
            return MaterialApp(
              theme: resolved.themeData,
              showPerformanceOverlay: widget.showPerformanceOverlay,
              themeAnimationDuration: Duration.zero,
              home: widget.home,
              localizationsDelegates: delegates,
              supportedLocales: locales,
              builder: (BuildContext innerContext, Widget? child) {
                final Widget scaled = MediaQuery.withClampedTextScaling(
                  minScaleFactor: state.fontScale,
                  maxScaleFactor: state.fontScale,
                  child: child ?? const SizedBox.shrink(),
                );
                return widget.builder?.call(innerContext, scaled) ?? scaled;
              },
            );
          },
        ),
      ),
    );
  }
}
