import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/core/constants/notification_constants.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/presentation/notifications/notification_response_handler.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/alarm_request_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';

import '../../domain/fakes/fake_alarm_scheduler.dart';
import '../../domain/fakes/fake_timer_repository.dart';

void main() {
  final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);

  late FakeTimerRepository repository;
  late FakeAlarmScheduler scheduler;
  late ProviderContainer container;

  setUp(() {
    repository = FakeTimerRepository();
    scheduler = FakeAlarmScheduler();
    container = ProviderContainer(
      overrides: [
        timerRepositoryProvider.overrideWithValue(repository),
        alarmSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<TimerEntity> insertRunning(Duration endsIn) {
    return repository.insert(
      TimerEntity(
        name: 'Macarrão',
        soundId: 'default',
        color: 0xFF000000,
        durationSeconds: 600,
        remainingSeconds: 600,
        notificationId: 1,
        createdAt: fixedNow,
        status: TimerStatus.running,
        endsAt: fixedNow.add(endsIn),
      ),
    );
  }

  NotificationResponse response({String? actionId, String? payload}) {
    return NotificationResponse(
      notificationResponseType:
          NotificationResponseType.selectedNotificationAction,
      actionId: actionId,
      payload: payload,
    );
  }

  group('handleNotificationResponse - Parar', () {
    test('finaliza o timer vencido', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      await handleNotificationResponse(
        container,
        response(
          actionId: NotificationConstants.actionStopId,
          payload: timer.id.toString(),
        ),
      );

      final saved = await repository.getById(timer.id!);
      expect(saved!.status, TimerStatus.finished);
      expect(saved.finishedAt, timer.endsAt);
    });

    test('não pede a tela de alarme', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      await handleNotificationResponse(
        container,
        response(
          actionId: NotificationConstants.actionStopId,
          payload: timer.id.toString(),
        ),
      );

      expect(container.read(alarmRequestProvider), isNull);
    });
  });

  group('handleNotificationResponse - +1 min', () {
    test('timer vencido volta a rodar por 60 s e reagenda o alarme', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      await handleNotificationResponse(
        container,
        response(
          actionId: NotificationConstants.actionAddMinuteId,
          payload: timer.id.toString(),
        ),
      );

      final saved = await repository.getById(timer.id!);
      final expected = fixedNow.add(const Duration(seconds: 60));
      expect(saved!.status, TimerStatus.running);
      expect(saved.endsAt, expected);
      expect(scheduler.scheduled[timer.notificationId], expected);
    });

    test('a lista de ativos é recarregada depois da ação', () async {
      final timer = await insertRunning(const Duration(minutes: 5));
      final before = await container.read(activeTimersProvider.future);
      expect(before.single.endsAt, timer.endsAt);

      await handleNotificationResponse(
        container,
        response(
          actionId: NotificationConstants.actionAddMinuteId,
          payload: timer.id.toString(),
        ),
      );

      final after = await container.read(activeTimersProvider.future);
      expect(
        after.single.endsAt,
        timer.endsAt!.add(const Duration(seconds: 60)),
      );
    });

    test('não pede a tela de alarme', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      await handleNotificationResponse(
        container,
        response(
          actionId: NotificationConstants.actionStopId,
          payload: timer.id.toString(),
        ),
      );

      expect(container.read(alarmRequestProvider), isNull);
    });
  });

  group('handleNotificationResponse - sem ação', () {
    test('toque no corpo da notificação não altera nada', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      await handleNotificationResponse(
        container,
        response(payload: timer.id.toString()),
      );

      final saved = await repository.getById(timer.id!);
      expect(saved!.status, TimerStatus.running);
    });

    test('payload nulo, vazio ou inválido é ignorado', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      for (final payload in [null, '', 'abc']) {
        await handleNotificationResponse(
          container,
          response(
            actionId: NotificationConstants.actionStopId,
            payload: payload,
          ),
        );
      }

      final saved = await repository.getById(timer.id!);
      expect(saved!.status, TimerStatus.running);
    });

    test('id inexistente não lança exceção', () async {
      await expectLater(
        handleNotificationResponse(
          container,
          response(
            actionId: NotificationConstants.actionStopId,
            payload: '999',
          ),
        ),
        completes,
      );
    });

    test(
      'toque no corpo da notificação não altera nada e pede a tela',
      () async {
        final timer = await insertRunning(const Duration(seconds: -10));

        await handleNotificationResponse(
          container,
          response(payload: timer.id.toString()),
        );

        final saved = await repository.getById(timer.id!);
        expect(saved!.status, TimerStatus.running);
        expect(container.read(alarmRequestProvider), timer.id);
      },
    );

    test('payload nulo, vazio ou inválido é ignorado', () async {
      final timer = await insertRunning(const Duration(seconds: -10));

      for (final payload in [null, '', 'abc']) {
        await handleNotificationResponse(
          container,
          response(
            actionId: NotificationConstants.actionStopId,
            payload: payload,
          ),
        );
      }

      final saved = await repository.getById(timer.id!);
      expect(saved!.status, TimerStatus.running);
      expect(container.read(alarmRequestProvider), isNull);
    });
  });
}
