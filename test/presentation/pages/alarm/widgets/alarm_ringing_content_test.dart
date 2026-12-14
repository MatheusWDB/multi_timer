import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/pages/alarm/alarm_ringing_page.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);
  const notificationId = 7;

  late FakeTimerRepository repository;
  late FakeAlarmScheduler scheduler;

  setUp(() {
    repository = FakeTimerRepository();
    scheduler = FakeAlarmScheduler();
  });

  // Por padrão, um timer que já venceu: é o caso da tela de alarme.
  Future<TimerEntity> insertTimer({
    TimerStatus status = TimerStatus.running,
    String name = 'Macarrão',
    int id = notificationId,
    Duration endsIn = const Duration(seconds: -10),
  }) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'default',
        color: 0xFFE4572E,
        durationSeconds: 600,
        remainingSeconds: 600,
        notificationId: id,
        createdAt: fixedNow,
        status: status,
        endsAt: status == TimerStatus.running ? fixedNow.add(endsIn) : null,
        finishedAt: status == TimerStatus.finished ? fixedNow : null,
      ),
    );
  }

  // Abre a tela por um botão, para poder conferir se ela fechou.
  Future<void> openPage(WidgetTester tester, int timerId) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // Como no app: a lista de ativos já está carregada (e reconciliada)
    // quando o usuário toca nos botões.

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);
    await container.read(activeTimersProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AlarmRingingPage(timerId: timerId),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  Finder page() => find.byType(AlarmRingingPage);

  group('AlarmRingingContent - exibição', () {
    testWidgets('mostra o nome do timer e os dois botões', (tester) async {
      final timer = await insertTimer();

      await openPage(tester, timer.id!);

      expect(find.text('Macarrão'), findsOneWidget);
      expect(find.text('O tempo acabou'), findsOneWidget);
      expect(find.text('Parar'), findsOneWidget);
      expect(find.text('+1 min'), findsOneWidget);
    });

    testWidgets('timer inexistente mostra a mensagem', (tester) async {
      await openPage(tester, 999);

      expect(find.text('Timer não encontrado'), findsOneWidget);
      expect(find.text('Parar'), findsNothing);
    });

    testWidgets('não tem botão de fechar na barra', (tester) async {
      final timer = await insertTimer();

      await openPage(tester, timer.id!);

      expect(find.byTooltip('Fechar'), findsNothing);
    });
  });

  group('AlarmRingingContent - Parar', () {
    testWidgets('cancela o alarme, finaliza o timer e fecha a tela', (
      tester,
    ) async {
      final timer = await insertTimer();

      await openPage(tester, timer.id!);
      await tester.tap(find.text('Parar'));
      await tester.pumpAndSettle();

      expect(scheduler.cancelled, [notificationId]);
      expect(repository.timers.single.status, TimerStatus.finished);
      expect(page(), findsNothing);
    });

    testWidgets('timer já finalizado pela reconciliação continua finalizado', (
      tester,
    ) async {
      final timer = await insertTimer(status: TimerStatus.finished);

      await openPage(tester, timer.id!);
      await tester.tap(find.text('Parar'));
      await tester.pumpAndSettle();

      expect(scheduler.cancelled, [notificationId]);
      expect(repository.timers.single.status, TimerStatus.finished);
      expect(page(), findsNothing);
    });
  });

  group('AlarmRingingContent - voltar', () {
    testWidgets('voltar do sistema equivale a Parar', (tester) async {
      final timer = await insertTimer();
      await openPage(tester, timer.id!);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(scheduler.cancelled, [notificationId]);
      expect(repository.timers.single.status, TimerStatus.finished);
      expect(page(), findsNothing);
    });

    testWidgets('com o timer não encontrado, voltar só fecha a tela', (
      tester,
    ) async {
      await openPage(tester, 999);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(page(), findsNothing);
      expect(scheduler.cancelled, isEmpty);
    });
  });

  group('AlarmRingingContent - +1 min', () {
    testWidgets('cancela o alarme, volta a rodar por 60 s e fecha a tela', (
      tester,
    ) async {
      final timer = await insertTimer();

      await openPage(tester, timer.id!);
      await tester.tap(find.text('+1 min'));
      await tester.pumpAndSettle();

      final expected = fixedNow.add(const Duration(seconds: 60));
      expect(scheduler.cancelled, [notificationId]);
      expect(repository.timers.single.status, TimerStatus.running);
      expect(repository.timers.single.endsAt, expected);
      expect(scheduler.scheduled[notificationId], expected);
      expect(page(), findsNothing);
    });

    testWidgets('erro aparece em um SnackBar e a tela continua aberta', (
      tester,
    ) async {
      final timer = await insertTimer(status: TimerStatus.finished);
      for (var i = 0; i < AppLimits.maxActiveTimers; i++) {
        await insertTimer(
          id: 100 + i,
          name: 'Ativo $i',
          endsIn: const Duration(minutes: 10),
        );
      }

      await openPage(tester, timer.id!);
      await tester.tap(find.text('+1 min'));
      await tester.pumpAndSettle();

      expect(find.textContaining('número máximo de timers ativos'), findsOne);
      expect(page(), findsOneWidget);
    });
  });
}
