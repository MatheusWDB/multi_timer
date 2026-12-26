import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_colors.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';
import 'package:multi_timer/presentation/sheets/new_timer_sheet.dart';

import '../../domain/fakes/fake_alarm_scheduler.dart';
import '../../domain/fakes/fake_system_sound_service.dart';
import '../../domain/fakes/fake_timer_repository.dart';

// Repositório de configurações em memória, só para este teste.
class _FakeSettingsRepository implements SettingsRepository {
  final SettingsEntity settings;

  _FakeSettingsRepository(this.settings);

  @override
  Future<SettingsEntity> getSettings() async => settings;

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);
  // Com a escala de fonte padrão (1.0), cada item da roda mede 48.
  const itemExtent = 48.0;

  final ringtone = SoundOption(
    id: AppSounds.systemIdOf('content://media/internal/audio/media/42'),
    label: 'Toque clássico',
  );

  late FakeTimerRepository repository;
  late FakeAlarmScheduler scheduler;
  late FakeSystemSoundService systemSounds;

  setUp(() {
    repository = FakeTimerRepository();
    scheduler = FakeAlarmScheduler();
    systemSounds = FakeSystemSoundService()..sounds = [ringtone];
  });

  TimerEntity buildActiveTimer(int index) {
    return TimerEntity(
      name: 'Timer $index',
      soundId: 'default',
      color: 0xFF000000,
      durationSeconds: 60,
      remainingSeconds: 60,
      notificationId: index,
      createdAt: fixedNow,
      status: TimerStatus.running,
      endsAt: fixedNow.add(const Duration(seconds: 60)),
    );
  }

  // Abre o sheet por um botão. A tela observa os providers para que eles
  // já estejam carregados quando o sheet ler as configurações.
  Future<void> openSheet(WidgetTester tester, {String? defaultSoundId}) async {
    // Tela alta, para o botão "Iniciar" caber sem precisar rolar.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => fixedNow),
        systemSoundServiceProvider.overrideWithValue(systemSounds),
        settingsRepositoryProvider.overrideWithValue(
          _FakeSettingsRepository(
            const SettingsEntity.defaults().copyWith(
              defaultSoundId: defaultSoundId ?? AppSounds.defaultId,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                ref.watch(settingsProvider);
                ref.watch(activeTimersProvider);
                return TextButton(
                  onPressed: () => showNewTimerSheet(context),
                  child: const Text('Abrir'),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  // Gira a roda de minutos (índice 1) o número de itens informado.
  Future<void> spinMinutes(WidgetTester tester, int items) async {
    await tester.drag(
      find.byType(ListWheelScrollView).at(1),
      Offset(0, -itemExtent * items),
    );
    await tester.pumpAndSettle();
  }

  Finder startButton() => find.widgetWithText(FilledButton, 'Iniciar');

  VoidCallback? startOnPressed(WidgetTester tester) {
    return tester.widget<FilledButton>(startButton()).onPressed;
  }

  group('NewTimerSheet - abertura', () {
    testWidgets('mostra o título e o alarme padrão como som inicial', (
      tester,
    ) async {
      await openSheet(tester);

      expect(find.text('Novo timer'), findsOneWidget);
      expect(find.text(AppSounds.defaultOption.label), findsOneWidget);
    });

    testWidgets('usa o som padrão definido nas configurações', (tester) async {
      await openSheet(tester, defaultSoundId: ringtone.id);

      expect(find.text('Toque clássico'), findsOneWidget);
    });

    testWidgets('começa com duração zero e o botão Iniciar desabilitado', (
      tester,
    ) async {
      await openSheet(tester);

      expect(startOnPressed(tester), isNull);
    });

    testWidgets('definir uma duração habilita o botão Iniciar', (tester) async {
      await openSheet(tester);

      await spinMinutes(tester, 3);

      expect(startOnPressed(tester), isNotNull);
    });
  });

  group('NewTimerSheet - iniciar', () {
    testWidgets('cria o timer com os dados informados, agenda e fecha', (
      tester,
    ) async {
      await openSheet(tester, defaultSoundId: ringtone.id);

      await tester.enterText(find.byType(TextField), 'Macarrão');
      await tester.tap(find.byType(Ink).at(1));
      await tester.pump();
      await spinMinutes(tester, 3);

      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(repository.timers, hasLength(1));
      final timer = repository.timers.single;
      expect(timer.name, 'Macarrão');
      expect(timer.durationSeconds, 180);
      expect(timer.color, AppColors.timerColors[1]);
      expect(timer.soundId, ringtone.id);
      expect(timer.status, TimerStatus.running);
      expect(scheduler.scheduled[timer.notificationId], timer.endsAt);
      expect(find.byType(NewTimerSheet), findsNothing);
    });

    testWidgets('nome vazio vira "Timer 1"', (tester) async {
      await openSheet(tester);

      await spinMinutes(tester, 1);
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(repository.timers.single.name, 'Timer 1');
    });
  });

  group('NewTimerSheet - erros', () {
    testWidgets('erro do caso de uso aparece dentro do sheet e ele continua '
        'aberto', (tester) async {
      repository.timers.addAll(
        List.generate(AppLimits.maxActiveTimers, buildActiveTimer),
      );
      await openSheet(tester);

      await spinMinutes(tester, 1);
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Limite de timers ativos atingido. '
          'Máximo permitido: ${AppLimits.maxActiveTimers}.',
        ),
        findsOneWidget,
      );
      expect(find.byType(NewTimerSheet), findsOneWidget);
      expect(repository.timers, hasLength(AppLimits.maxActiveTimers));
      expect(startOnPressed(tester), isNotNull);
    });
  });
}
