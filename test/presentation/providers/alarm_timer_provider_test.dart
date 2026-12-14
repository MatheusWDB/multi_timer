import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/providers/alarm_timer_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakeTimerRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeTimerRepository();
    container = ProviderContainer(
      overrides: [timerRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('alarmTimerProvider', () {
    test('devolve o timer pelo id, mesmo já finalizado', () async {
      final timer = await repository.insert(
        TimerEntity(
          name: 'Macarrão',
          soundId: 'default',
          color: 0xFF000000,
          durationSeconds: 60,
          remainingSeconds: 60,
          notificationId: 1,
          createdAt: fixedNow,
          finishedAt: fixedNow,
          status: TimerStatus.finished,
        ),
      );

      final result = await container.read(alarmTimerProvider(timer.id!).future);

      expect(result!.name, 'Macarrão');
      expect(result.status, TimerStatus.finished);
    });

    test('id inexistente devolve nulo', () async {
      final result = await container.read(alarmTimerProvider(999).future);

      expect(result, isNull);
    });
  });
}
