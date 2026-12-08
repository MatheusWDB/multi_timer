import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/services/screen_wakelock.dart';
import 'package:multi_timer/presentation/pages/home/widgets/home_timers_list.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/settings_provider.dart';

import '../../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../../domain/fakes/fake_timer_repository.dart';

// Guarda as chamadas ao wakelock em vez de falar com o sistema.
class _FakeScreenWakelock implements ScreenWakelock {
  final List<String> calls = [];

  @override
  Future<void> enable() async => calls.add('enable');

  @override
  Future<void> disable() async => calls.add('disable');
}

class _FakeSettingsRepository implements SettingsRepository {
  final SettingsEntity settings;

  _FakeSettingsRepository(this.settings);

  @override
  Future<SettingsEntity> getSettings() async => settings;

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final base = DateTime(2026, 1, 1, 12, 0, 0);

  late DateTime currentNow;
  late FakeTimerRepository repository;
  late FakeAlarmScheduler scheduler;
  late _FakeScreenWakelock wakelock;
  late ProviderContainer container;
  var nextNotificationId = 1;

  setUp(() {
    currentNow = base;
    repository = FakeTimerRepository();
    scheduler = FakeAlarmScheduler();
    wakelock = _FakeScreenWakelock();
  });

  Future<TimerEntity> insertTimer({
    TimerStatus status = TimerStatus.running,
    Duration endsIn = const Duration(minutes: 10),
    int durationSeconds = 600,
    int remainingSeconds = 600,
    String name = 'Macarrão',
  }) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: durationSeconds,
        remainingSeconds: remainingSeconds,
        notificationId: nextNotificationId++,
        createdAt: base,
        status: status,
        endsAt: status == TimerStatus.running ? base.add(endsIn) : null,
      ),
    );
  }

  // O relógio é controlado pelo teste (currentNow). O ticker é o real e emite
  // o relógio a cada segundo, então basta avançar currentNow e dar um pump.
  Future<void> pumpList(
    WidgetTester tester, {
    bool keepScreenOn = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => currentNow),
        screenWakelockProvider.overrideWithValue(wakelock),
        settingsRepositoryProvider.overrideWithValue(
          _FakeSettingsRepository(
            const SettingsEntity.defaults().copyWith(
              keepScreenOn: keepScreenOn,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    // A lista só aparece depois que configurações e timers carregaram.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final settings = ref.watch(settingsProvider);
                final timers = ref.watch(activeTimersProvider);
                if (!settings.hasValue || !timers.hasValue) {
                  return const SizedBox();
                }
                return const HomeTimersList();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Avança o relógio e dá tempo para o ticker emitir.
  Future<void> advance(WidgetTester tester, Duration duration) async {
    currentNow = currentNow.add(duration);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  TimerEntity savedTimer() => repository.timers.single;

  group('HomeTimersList - exibição', () {
    testWidgets('sem timers mostra a mensagem de lista vazia', (tester) async {
      await pumpList(tester);

      expect(find.text('Nenhum timer em andamento'), findsOneWidget);
    });

    testWidgets('timer em andamento mostra nome, duração e restante', (
      tester,
    ) async {
      await insertTimer();
      await pumpList(tester);

      expect(find.text('Macarrão'), findsOneWidget);
      expect(find.text('de 10:00'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.byTooltip('Pausar timer'), findsOneWidget);
    });

    testWidgets('timer pausado mostra "Pausado" e o botão de retomar', (
      tester,
    ) async {
      await insertTimer(
        status: TimerStatus.paused,
        durationSeconds: 300,
        remainingSeconds: 120,
      );
      await pumpList(tester);

      expect(find.text('Pausado · de 05:00'), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);
      expect(find.byTooltip('Retomar timer'), findsOneWidget);
    });

    testWidgets('o restante mostra a duração exata mesmo com o ticker '
        'atrasado', (tester) async {
      await pumpList(tester);

      // O relógio anda, mas o ticker ainda não emitiu (está "atrasado").
      currentNow = base.add(const Duration(milliseconds: 800));
      container
          .read(activeTimersProvider.notifier)
          .start(
            durationSeconds: 10,
            color: 0xFF000000,
            soundId: 'default',
            name: 'Teste',
          );
      await tester.pumpAndSettle();

      expect(find.text('de 00:10'), findsOneWidget);
      expect(find.text('00:10'), findsOneWidget);
    });
  });

  group('HomeTimersList - pausar e retomar', () {
    testWidgets('tocar em pausar pausa o timer', (tester) async {
      await insertTimer();
      await pumpList(tester);

      await tester.tap(find.byTooltip('Pausar timer'));
      await tester.pumpAndSettle();

      expect(savedTimer().status, TimerStatus.paused);
      expect(find.byTooltip('Retomar timer'), findsOneWidget);
    });

    testWidgets('tocar em retomar volta a contar e agenda o alarme', (
      tester,
    ) async {
      final timer = await insertTimer(
        status: TimerStatus.paused,
        remainingSeconds: 90,
      );
      await pumpList(tester);

      await tester.tap(find.byTooltip('Retomar timer'));
      await tester.pumpAndSettle();

      expect(savedTimer().status, TimerStatus.running);
      expect(
        scheduler.scheduled[timer.notificationId],
        base.add(const Duration(seconds: 90)),
      );
    });
  });

  group('HomeTimersList - ações do sheet', () {
    Future<void> openActions(WidgetTester tester) async {
      await tester.tap(find.text('Macarrão'));
      await tester.pumpAndSettle();
    }

    testWidgets('+1 minuto soma 60 segundos ao fim do timer', (tester) async {
      await insertTimer();
      await pumpList(tester);

      await openActions(tester);
      await tester.tap(find.text('Adicionar 1 minuto'));
      await tester.pumpAndSettle();

      expect(savedTimer().endsAt, base.add(const Duration(seconds: 660)));
    });

    testWidgets('reiniciar volta ao tempo total a partir de agora', (
      tester,
    ) async {
      await insertTimer();
      await pumpList(tester);
      currentNow = base.add(const Duration(seconds: 30));

      await openActions(tester);
      await tester.tap(find.text('Reiniciar'));
      await tester.pumpAndSettle();

      expect(savedTimer().endsAt, base.add(const Duration(seconds: 30 + 600)));
    });

    testWidgets('parar tira o timer da lista e o marca como parado', (
      tester,
    ) async {
      await insertTimer();
      await pumpList(tester);

      await openActions(tester);
      await tester.tap(find.text('Parar'));
      await tester.pumpAndSettle();

      expect(savedTimer().status, TimerStatus.stopped);
      expect(find.text('Nenhum timer em andamento'), findsOneWidget);
    });

    testWidgets('excluir pede confirmação e remove o timer', (tester) async {
      await insertTimer();
      await pumpList(tester);

      await openActions(tester);
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();

      expect(find.text('Excluir timer'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(repository.timers, isEmpty);
      expect(find.text('Nenhum timer em andamento'), findsOneWidget);
    });

    testWidgets('cancelar a confirmação mantém o timer', (tester) async {
      await insertTimer();
      await pumpList(tester);

      await openActions(tester);
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(repository.timers, hasLength(1));
      expect(find.text('Macarrão'), findsOneWidget);
    });
  });

  group('HomeTimersList - erros', () {
    testWidgets('erro de uma ação aparece em um SnackBar', (tester) async {
      // Já está no limite de duração: +1 minuto não cabe.
      await insertTimer(
        endsIn: Duration(seconds: AppLimits.maxDurationSeconds - 30),
        durationSeconds: AppLimits.maxDurationSeconds,
      );
      await pumpList(tester);

      await tester.tap(find.text('Macarrão'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar 1 minuto'));
      await tester.pumpAndSettle();

      expect(find.textContaining('limite máximo de duração'), findsOneWidget);
    });
  });

  group('HomeTimersList - finalização automática', () {
    testWidgets('timer vencido é finalizado e sai da lista', (tester) async {
      await insertTimer(endsIn: const Duration(seconds: 10));
      await pumpList(tester);

      await advance(tester, const Duration(seconds: 11));

      expect(savedTimer().status, TimerStatus.finished);
      expect(find.text('Nenhum timer em andamento'), findsOneWidget);
    });

    testWidgets('timer que ainda não venceu continua rodando', (tester) async {
      await insertTimer(endsIn: const Duration(seconds: 10));
      await pumpList(tester);

      await advance(tester, const Duration(seconds: 5));

      expect(savedTimer().status, TimerStatus.running);
      expect(find.text('Macarrão'), findsOneWidget);
    });

    testWidgets('finaliza só o vencido quando há mais de um timer', (
      tester,
    ) async {
      await insertTimer(name: 'Curto', endsIn: const Duration(seconds: 10));
      await insertTimer(name: 'Longo', endsIn: const Duration(minutes: 10));
      await pumpList(tester);

      await advance(tester, const Duration(seconds: 11));

      expect(repository.timers[0].status, TimerStatus.finished);
      expect(repository.timers[1].status, TimerStatus.running);
      expect(find.text('Curto'), findsNothing);
      expect(find.text('Longo'), findsOneWidget);
    });
  });

  group('HomeTimersList - tela ligada', () {
    testWidgets('com "manter tela ligada" ativo, liga o wakelock ao abrir', (
      tester,
    ) async {
      await pumpList(tester, keepScreenOn: true);

      expect(wakelock.calls, contains('enable'));
    });

    testWidgets('com a opção desligada, não liga o wakelock', (tester) async {
      await pumpList(tester, keepScreenOn: false);

      expect(wakelock.calls, isNot(contains('enable')));
    });

    testWidgets('mudar a configuração liga o wakelock na hora', (tester) async {
      await pumpList(tester, keepScreenOn: false);

      container
          .read(settingsProvider.notifier)
          .save(const SettingsEntity.defaults().copyWith(keepScreenOn: true));
      await tester.pumpAndSettle();

      expect(wakelock.calls.last, 'enable');
    });

    testWidgets('ao sair da tela, desliga o wakelock', (tester) async {
      await pumpList(tester, keepScreenOn: true);

      await tester.pumpWidget(const SizedBox());

      expect(wakelock.calls.last, 'disable');
    });
  });
}
