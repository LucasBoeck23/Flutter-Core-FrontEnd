import 'package:core_frontend/core_frontend.dart';
import 'package:core_frontend/src/app/state.dart' show coreConfiguratorPersistenceDebounce;
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _ThrowingStorage implements CoreStorageAdapter {
  const _ThrowingStorage();
  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};
  @override
  Future<void> write(Map<String, Object?> state) async {
    throw StateError('boom');
  }
}

class _SyncThrowStorage implements CoreStorageAdapter {
  const _SyncThrowStorage();
  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};
  @override
  Future<void> write(Map<String, Object?> state) {
    throw StateError('sync-boom');
  }
}

class _NoopStorage implements CoreStorageAdapter {
  const _NoopStorage();
  @override
  Future<Map<String, Object?>> read() async => const <String, Object?>{};
  @override
  Future<void> write(Map<String, Object?> state) async {}
}

void main() {
  group('CoreConfiguratorStateController — high contrast toggle', () {
    test('setHighContrast(false) volta pro baseline correto pelo themeMode', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          themeMode: CoreThemeMode.dark,
          themePresetName: 'high_contrast',
        ),
      );
      c.setHighContrast(enabled: false);
      expect(c.state.themePresetName, 'dark');
      c.dispose();
    });

    test('setHighContrast no-op quando já está no estado desejado', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          themePresetName: 'high_contrast',
        ),
      );
      bool notified = false;
      c.addListener(() => notified = true);
      c.setHighContrast(enabled: true);
      expect(notified, false);
      c.dispose();
    });

    test('_baselinePreset retorna light pra modo system/light/custom', () {
      for (final CoreThemeMode mode in <CoreThemeMode>[
        CoreThemeMode.system,
        CoreThemeMode.light,
        CoreThemeMode.custom,
      ]) {
        final CoreConfiguratorStateController c =
            CoreConfiguratorStateController(
          initialState: CoreConfiguratorState.defaults.copyWith(
            themeMode: mode,
            themePresetName: 'high_contrast',
          ),
        );
        c.setHighContrast(enabled: false);
        expect(c.state.themePresetName, 'light');
        c.dispose();
      }
    });
  });

  group('CoreConfiguratorStateController — custom theme', () {
    test('setUseCustomTheme no-op quando já tem valor desejado', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          useCustomTheme: true,
        ),
      );
      bool notified = false;
      c.addListener(() => notified = true);
      c.setUseCustomTheme(enabled: true);
      expect(notified, false);
      c.dispose();
    });

    test('setCustomThemeColor cobre todos os fields', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      for (final CoreCustomThemeColorField f
          in CoreCustomThemeColorField.values) {
        c.setCustomThemeColor(f, const Color(0xFF112233));
        expect(c.state.customizedFields, contains(f));
      }
      c.dispose();
    });

    test('resetTheme troca custom→system e limpa flags', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          themeMode: CoreThemeMode.custom,
          useCustomTheme: true,
          customizedFields: <CoreCustomThemeColorField>{
            CoreCustomThemeColorField.primary,
          },
        ),
      );
      c.resetTheme();
      expect(c.state.themeMode, CoreThemeMode.system);
      expect(c.state.useCustomTheme, false);
      expect(c.state.customizedFields, isEmpty);
      c.dispose();
    });

    test('resetTheme mantém themeMode quando não é custom', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          themeMode: CoreThemeMode.dark,
          useCustomTheme: true,
        ),
      );
      c.resetTheme();
      expect(c.state.themeMode, CoreThemeMode.dark);
      c.dispose();
    });
  });

  group('CoreConfiguratorStateController — contrastWarnings', () {
    test('vazio quando useCustomTheme=false', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      expect(c.contrastWarnings, isEmpty);
      c.dispose();
    });

    test('vazio quando customTheme é null mesmo com useCustomTheme=true', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          useCustomTheme: true,
        ),
      );
      expect(c.contrastWarnings, isEmpty);
      c.dispose();
    });

    test('warnings só para fields customizados', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      c.setCustomThemeColor(
        CoreCustomThemeColorField.primary,
        const Color(0xFFFFFFFE),
      );
      final List<CoreContrastWarning> warnings = c.contrastWarnings;
      expect(
        warnings.every((CoreContrastWarning w) =>
            w.pair == CoreContrastPair.primary),
        true,
      );
      c.dispose();
    });
  });

  group('CoreConfiguratorStateController — setters/persistence', () {
    test('setBackgroundColor / setLayoutMode / setLayoutPresetName notificam', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
      );
      int notifyCount = 0;
      c.addListener(() => notifyCount++);
      c.setBackgroundColor(const Color(0xFFFFFFFF));
      c.setLayoutMode(CoreLayoutMode.builder);
      c.setLayoutPresetName('hero_list');
      expect(notifyCount, greaterThanOrEqualTo(1));
      expect(c.state.layoutPresetName, 'hero_list');
      c.dispose();
    });

    test('resetAll volta tudo aos defaults', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          fontScale: 1.4,
          themePresetName: 'dark',
        ),
      );
      c.resetAll();
      expect(c.state, CoreConfiguratorState.defaults);
      c.dispose();
    });

    test('setThemePreset com nome inválido cai no default', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults.copyWith(
          themePresetName: 'dark',
        ),
      );
      c.setThemePreset('inexistente');
      expect(c.state.themePresetName, 'light');
      c.dispose();
    });

    test('loadPersistedState aplica sem agendar persistência', () {
      final CoreConfiguratorStateController c =
          CoreConfiguratorStateController(
        initialState: CoreConfiguratorState.defaults,
        storage: const _NoopStorage(),
      );
      const CoreConfiguratorState target = CoreConfiguratorState.defaults;
      c.loadPersistedState(target);
      expect(c.state, target);
      c.dispose();
    });

    test('write síncrono falhando reporta via FlutterError.reportError', () {
      final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
      final FlutterExceptionHandler? prev = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        fakeAsync((FakeAsync async) {
          final CoreConfiguratorStateController c =
              CoreConfiguratorStateController(
            initialState: CoreConfiguratorState.defaults,
            storage: const _SyncThrowStorage(),
          );
          c.setFontScale(1.2);
          async.elapse(
            coreConfiguratorPersistenceDebounce +
                const Duration(milliseconds: 50),
          );
          expect(
            errors.any((FlutterErrorDetails d) => d.exception is StateError),
            true,
          );
          c.dispose();
        });
      } finally {
        FlutterError.onError = prev;
      }
    });

    test('write async falhando reporta via FlutterError.reportError', () {
      final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
      final FlutterExceptionHandler? prev = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        fakeAsync((FakeAsync async) {
          final CoreConfiguratorStateController c =
              CoreConfiguratorStateController(
            initialState: CoreConfiguratorState.defaults,
            storage: const _ThrowingStorage(),
          );
          c.setFontScale(1.3);
          async.elapse(
            coreConfiguratorPersistenceDebounce +
                const Duration(milliseconds: 50),
          );
          async.flushMicrotasks();
          expect(
            errors.any((FlutterErrorDetails d) => d.exception is StateError),
            true,
          );
          c.dispose();
        });
      } finally {
        FlutterError.onError = prev;
      }
    });

    test('dispose após setFontScale cancela timer pendente', () {
      fakeAsync((FakeAsync async) {
        final CoreConfiguratorStateController c =
            CoreConfiguratorStateController(
          initialState: CoreConfiguratorState.defaults,
          storage: const _NoopStorage(),
        );
        c.setFontScale(1.2);
        c.dispose();
        async.elapse(coreConfiguratorPersistenceDebounce * 2);
      });
    });
  });

  group('CoreInheritedState/CoreInheritedVisualConfig errors', () {
    testWidgets('CoreInheritedState.of sem ancestral lança FlutterError', (
      WidgetTester tester,
    ) async {
      late Object? captured;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (BuildContext context) {
              try {
                CoreInheritedState.of(context);
                captured = null;
              } on Object catch (e) {
                captured = e;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured, isA<FlutterError>());
    });

    testWidgets('CoreInheritedVisualConfig.of sem ancestral lança FlutterError', (
      WidgetTester tester,
    ) async {
      late Object? captured;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (BuildContext context) {
              try {
                CoreInheritedVisualConfig.of(context);
                captured = null;
              } on Object catch (e) {
                captured = e;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured, isA<FlutterError>());
    });
  });
}
