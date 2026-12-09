import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/domain/entities/preset.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/presentation/pages/presets/widgets/presets_list.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/sheets/preset_sheet.dart';

import '../../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../../domain/fakes/fake_preset_repository.dart';
import '../../../../domain/fakes/fake_timer_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<SettingsEntity> getSettings() async => const SettingsEntity.defaults();

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakePresetRepository presetRepository;
  late FakeTimerRepository timerRepository;

  setUp(() {
    presetRepository = FakePresetRepository();
    timerRepository = FakeTimerRepository();
  });

  Future<PresetEntity> insertPreset(String name, int seconds, int position) {
    return presetRepository.insert(
      PresetEntity(
        name: name,
        durationSeconds: seconds,
        color: 0xFFE4572E,
        soundId: 'default',
        createdAt: fixedNow,
        position: position,
      ),
    );
  }

  Future<void> pumpList(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        presetRepositoryProvider.overrideWithValue(presetRepository),
        timerRepositoryProvider.overrideWithValue(timerRepository),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: PresetsList())),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PresetsList - exibição', () {
    testWidgets('sem presets mostra a mensagem de lista vazia', (tester) async {
      await pumpList(tester);

      expect(find.text('Nenhum preset ainda'), findsOneWidget);
    });

    testWidgets('mostra nome, duração e a dica de cada preset, em ordem', (
      tester,
    ) async {
      await insertPreset('Massa', 480, 1);
      await insertPreset('Ovo cozido', 600, 0);
      await pumpList(tester);

      expect(find.text('Toque para editar'), findsNWidgets(2));
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Ovo cozido')).dy,
        lessThan(tester.getTopLeft(find.text('Massa')).dy),
      );
    });
  });

  group('PresetsList - iniciar', () {
    testWidgets('o botão play inicia um timer com os dados do preset', (
      tester,
    ) async {
      final preset = await insertPreset('Ovo cozido', 600, 0);
      await pumpList(tester);

      await tester.tap(find.byTooltip('Iniciar timer'));
      await tester.pumpAndSettle();

      final timer = timerRepository.timers.single;
      expect(timer.name, 'Ovo cozido');
      expect(timer.durationSeconds, 600);
      expect(timer.presetId, preset.id);
      expect(timer.status, TimerStatus.running);
      expect(find.text('Timer iniciado'), findsOneWidget);
    });

    testWidgets('erro ao iniciar aparece em um SnackBar', (tester) async {
      await insertPreset('Ovo cozido', 600, 0);
      timerRepository.timers.addAll(
        List.generate(
          AppLimits.maxActiveTimers,
          (index) => TimerEntity(
            name: 'Timer $index',
            soundId: 'default',
            color: 0xFF000000,
            durationSeconds: 60,
            remainingSeconds: 60,
            notificationId: index,
            createdAt: fixedNow,
            status: TimerStatus.running,
            endsAt: fixedNow.add(const Duration(seconds: 60)),
          ),
        ),
      );
      await pumpList(tester);

      await tester.tap(find.byTooltip('Iniciar timer'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Limite de timers ativos atingido. '
          'Máximo permitido: ${AppLimits.maxActiveTimers}.',
        ),
        findsOneWidget,
      );
      expect(find.text('Timer iniciado'), findsNothing);
    });
  });

  group('PresetsList - editar', () {
    testWidgets('tocar no item abre o sheet em modo edição', (tester) async {
      await insertPreset('Ovo cozido', 600, 0);
      await pumpList(tester);

      await tester.tap(find.text('Ovo cozido'));
      await tester.pumpAndSettle();

      expect(find.byType(PresetSheet), findsOneWidget);
      expect(find.text('Editar preset'), findsOneWidget);
    });
  });

  group('PresetsList - reordenar', () {
    testWidgets('arrastar o primeiro item para baixo grava a nova ordem', (
      tester,
    ) async {
      await insertPreset('A', 60, 0);
      await insertPreset('B', 120, 1);
      await insertPreset('C', 180, 2);
      await pumpList(tester);

      // Toque longo no "A" e arrasto até passar do "B".
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      for (var i = 0; i < 3; i++) {
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      final saved = await presetRepository.getAll();
      expect(saved.map((preset) => preset.name), ['B', 'A', 'C']);
    });
  });
}
