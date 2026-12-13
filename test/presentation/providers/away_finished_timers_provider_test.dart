import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/providers/away_finished_timers_provider.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  TimerEntity buildTimer(int id) {
    return TimerEntity(
      id: id,
      name: 'Timer $id',
      soundId: 'default',
      color: 0xFF000000,
      durationSeconds: 60,
      remainingSeconds: 60,
      notificationId: id,
      createdAt: fixedNow,
      finishedAt: fixedNow,
      status: TimerStatus.finished,
    );
  }

  AwayFinishedTimers notifier() {
    return container.read(awayFinishedTimersProvider.notifier);
  }

  List<TimerEntity> state() => container.read(awayFinishedTimersProvider);

  group('AwayFinishedTimers', () {
    test('começa vazio', () {
      expect(state(), isEmpty);
    });

    test('report guarda os timers informados', () {
      notifier().report([buildTimer(1), buildTimer(2)]);

      expect(state().map((timer) => timer.id), [1, 2]);
    });

    test('report junta com os que já estavam na lista', () {
      notifier().report([buildTimer(1)]);
      notifier().report([buildTimer(2), buildTimer(3)]);

      expect(state().map((timer) => timer.id), [1, 2, 3]);
    });

    test('report com lista vazia não altera o estado', () {
      notifier().report([buildTimer(1)]);
      final before = state();

      notifier().report([]);

      expect(state(), same(before));
    });

    test('clear esvazia a lista', () {
      notifier().report([buildTimer(1), buildTimer(2)]);

      notifier().clear();

      expect(state(), isEmpty);
    });
  });
}
