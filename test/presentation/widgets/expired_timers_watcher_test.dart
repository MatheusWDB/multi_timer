import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
import 'package:multi_timer/presentation/widgets/expired_timers_watcher.dart';

import '../../domain/fakes/fake_alarm_scheduler.dart';
import '../../domain/fakes/fake_timer_repository.dart';

void main() {
  final base = DateTime(2026, 1, 1, 12, 0, 0);

  late DateTime currentNow;
  late FakeTimerRepository repository;
  late ProviderContainer container;
  var nextNotificationId = 1;

  setUp(() {
    currentNow = base;
    repository = FakeTimerRepository();
  });

  Future<TimerEntity> insertTimer({
    TimerStatus status = TimerStatus.running,
    Duration endsIn = const Duration(seconds: 10),
    int remainingSeconds = 600,
    String name = 'Macarrão',
  }) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: 600,
        remainingSeconds: remainingSeconds,
        notificationId: nextNotificationId++,
        createdAt: base,
        status: status,
        endsAt: status == TimerStatus.running ? base.add(endsIn) : null,
      ),
    );
  }

  // O watcher não carrega a lista: ela precisa estar pronta antes, como no
  // app, onde a Home a carrega. O child é um texto simples, sem a Home.
  Future<void> pumpWatcher(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => currentNow),
      ],
    );
    addTearDown(container.dispose);

    await container.read(activeTimersProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExpiredTimersWatcher(child: Text('conteúdo')),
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

  group('ExpiredTimersWatcher - exibição', () {
    testWidgets('mostra o child sem alterá-lo', (tester) async {
      await pumpWatcher(tester);

      expect(find.text('conteúdo'), findsOneWidget);
    });
  });

  group('ExpiredTimersWatcher - finalização automática', () {
    testWidgets('timer vencido é finalizado mesmo sem a Home na tela', (
      tester,
    ) async {
      await insertTimer(endsIn: const Duration(seconds: 10));
      await pumpWatcher(tester);

      await advance(tester, const Duration(seconds: 11));

      expect(repository.timers.single.status, TimerStatus.finished);
      expect(container.read(activeTimersProvider).requireValue, isEmpty);
    });

    testWidgets('timer que ainda não venceu continua rodando', (tester) async {
      await insertTimer(endsIn: const Duration(seconds: 10));
      await pumpWatcher(tester);

      await advance(tester, const Duration(seconds: 5));

      expect(repository.timers.single.status, TimerStatus.running);
    });

    testWidgets('finaliza só o vencido quando há mais de um timer', (
      tester,
    ) async {
      await insertTimer(name: 'Curto', endsIn: const Duration(seconds: 10));
      await insertTimer(name: 'Longo', endsIn: const Duration(minutes: 10));
      await pumpWatcher(tester);

      await advance(tester, const Duration(seconds: 11));

      expect(repository.timers[0].status, TimerStatus.finished);
      expect(repository.timers[1].status, TimerStatus.running);
    });

    testWidgets('timer pausado nunca é finalizado', (tester) async {
      await insertTimer(status: TimerStatus.paused, remainingSeconds: 30);
      await pumpWatcher(tester);

      await advance(tester, const Duration(hours: 1));

      expect(repository.timers.single.status, TimerStatus.paused);
    });
  });

  group('ExpiredTimersWatcher - histórico', () {
    testWidgets('o histórico aberto passa a mostrar o timer finalizado', (
      tester,
    ) async {
      final timer = await insertTimer(endsIn: const Duration(seconds: 10));
      await pumpWatcher(tester);
      container.listen(historyProvider, (previous, next) {});
      final before = await container.read(historyProvider.future);
      expect(before, isEmpty);

      await advance(tester, const Duration(seconds: 11));

      final after = await container.read(historyProvider.future);
      expect(after.map((item) => item.id), [timer.id]);
      expect(after.single.status, TimerStatus.finished);
    });
  });
}
