import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/core/constants/app_limits.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/pages/history/widgets/history_list.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../../../domain/fakes/fake_alarm_scheduler.dart';
import '../../../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakeTimerRepository repository;

  setUp(() => repository = FakeTimerRepository());

  Future<TimerEntity> insertHistory({
    required String name,
    required TimerStatus status,
    required DateTime finishedAt,
    int durationSeconds = 600,
    int? presetId,
  }) {
    return repository.insert(
      TimerEntity(
        name: name,
        soundId: 'soft_bell',
        color: 0xFFE4572E,
        durationSeconds: durationSeconds,
        remainingSeconds: durationSeconds,
        notificationId: 1,
        createdAt: finishedAt,
        finishedAt: finishedAt,
        presetId: presetId,
        status: status,
      ),
    );
  }

  Future<void> pumpList(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HistoryList())),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('HistoryList - exibição', () {
    testWidgets('sem histórico mostra a mensagem de lista vazia', (
      tester,
    ) async {
      await pumpList(tester);

      expect(find.text('Nenhum timer no histórico'), findsOneWidget);
    });

    testWidgets('mostra nome, duração e o subtítulo de cada status', (
      tester,
    ) async {
      await insertHistory(
        name: 'Macarrão',
        status: TimerStatus.finished,
        finishedAt: DateTime(2026, 1, 1, 11, 30),
      );
      await insertHistory(
        name: 'Café',
        status: TimerStatus.stopped,
        finishedAt: DateTime(2025, 12, 31, 8, 12),
        durationSeconds: 240,
      );
      await pumpList(tester);

      expect(find.text('Macarrão'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('Concluído hoje, 11:30'), findsOneWidget);
      expect(find.text('Café'), findsOneWidget);
      expect(find.text('04:00'), findsOneWidget);
      expect(find.text('Parado ontem, 08:12'), findsOneWidget);
    });

    testWidgets('o mais recente aparece primeiro', (tester) async {
      await insertHistory(
        name: 'Antigo',
        status: TimerStatus.finished,
        finishedAt: DateTime(2025, 12, 20, 9, 0),
      );
      await insertHistory(
        name: 'Recente',
        status: TimerStatus.finished,
        finishedAt: DateTime(2026, 1, 1, 11, 0),
      );
      await pumpList(tester);

      expect(
        tester.getTopLeft(find.text('Recente')).dy,
        lessThan(tester.getTopLeft(find.text('Antigo')).dy),
      );
    });
  });

  group('HistoryList - repetir', () {
    testWidgets('repetir inicia um novo timer com os mesmos dados', (
      tester,
    ) async {
      await insertHistory(
        name: 'Macarrão',
        status: TimerStatus.finished,
        finishedAt: DateTime(2026, 1, 1, 11, 30),
        presetId: 5,
      );
      await pumpList(tester);

      await tester.tap(find.byTooltip('Repetir timer'));
      await tester.pumpAndSettle();

      final running = repository.timers.where(
        (timer) => timer.status == TimerStatus.running,
      );
      expect(running, hasLength(1));
      final timer = running.single;
      expect(timer.name, 'Macarrão');
      expect(timer.durationSeconds, 600);
      expect(timer.color, 0xFFE4572E);
      expect(timer.soundId, 'soft_bell');
      expect(timer.presetId, 5);
      expect(find.text('Timer iniciado'), findsOneWidget);
    });

    testWidgets('erro ao repetir aparece em um SnackBar', (tester) async {
      await insertHistory(
        name: 'Macarrão',
        status: TimerStatus.finished,
        finishedAt: DateTime(2026, 1, 1, 11, 30),
      );
      repository.timers.addAll(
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

      await tester.tap(find.byTooltip('Repetir timer'));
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
}
