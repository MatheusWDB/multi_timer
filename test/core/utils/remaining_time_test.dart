import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/utils/remaining_time.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12, 0, 0);

  TimerEntity buildTimer({
    required TimerStatus status,
    Duration? endsIn,
    int remainingSeconds = 60,
  }) {
    return TimerEntity(
      name: 'Timer',
      soundId: 'default',
      color: 0xFF000000,
      durationSeconds: 600,
      remainingSeconds: remainingSeconds,
      notificationId: 1,
      createdAt: now,
      status: status,
      endsAt: endsIn == null ? null : now.add(endsIn),
    );
  }

  group('remainingSeconds - timer em andamento', () {
    test('devolve a diferença entre endsAt e agora, em segundos', () {
      final timer = buildTimer(
        status: TimerStatus.running,
        endsIn: const Duration(seconds: 90),
      );

      expect(remainingSeconds(timer, now), 90);
    });

    test('arredonda para cima', () {
      final timer = buildTimer(
        status: TimerStatus.running,
        endsIn: const Duration(milliseconds: 4200),
      );

      expect(remainingSeconds(timer, now), 5);
    });

    test('com menos de 1 segundo restante mostra 1', () {
      final timer = buildTimer(
        status: TimerStatus.running,
        endsIn: const Duration(milliseconds: 100),
      );

      expect(remainingSeconds(timer, now), 1);
    });

    test('endsAt exatamente igual a agora devolve 0', () {
      final timer = buildTimer(
        status: TimerStatus.running,
        endsIn: Duration.zero,
      );

      expect(remainingSeconds(timer, now), 0);
    });

    test('endsAt já vencido nunca devolve valor negativo', () {
      final timer = buildTimer(
        status: TimerStatus.running,
        endsIn: const Duration(seconds: -30),
      );

      expect(remainingSeconds(timer, now), 0);
    });
  });

  group('remainingSeconds - timer sem contagem', () {
    test('pausado devolve o remainingSeconds guardado', () {
      final timer = buildTimer(
        status: TimerStatus.paused,
        remainingSeconds: 45,
      );

      expect(remainingSeconds(timer, now), 45);
    });

    for (final status in [TimerStatus.finished, TimerStatus.stopped]) {
      test('${status.name} devolve o remainingSeconds guardado', () {
        final timer = buildTimer(status: status, remainingSeconds: 30);

        expect(remainingSeconds(timer, now), 30);
      });
    }
  });
}
