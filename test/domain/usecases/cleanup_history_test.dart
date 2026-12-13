import 'package:flutter_test/flutter_test.dart';
import 'package:multi_timer/domain/entities/settings_entity.dart';
import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';
import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/usecases/cleanup_history.dart';

import '../fakes/fake_timer_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  final SettingsEntity settings;

  _FakeSettingsRepository(this.settings);

  @override
  Future<SettingsEntity> getSettings() async => settings;

  @override
  Future<void> saveSettings(SettingsEntity settings) async {}
}

void main() {
  final fixedNow = DateTime(2026, 3, 1, 12, 0, 0);

  late FakeTimerRepository repository;

  setUp(() => repository = FakeTimerRepository());

  CleanupHistory buildUseCase({int retentionDays = 30}) {
    return CleanupHistory(
      timerRepository: repository,
      settingsRepository: _FakeSettingsRepository(
        const SettingsEntity.defaults().copyWith(
          historyRetentionDays: retentionDays,
        ),
      ),
      now: () => fixedNow,
    );
  }

  Future<TimerEntity> insertTimer({
    required TimerStatus status,
    Duration? finishedAgo,
  }) {
    final isClosed =
        status == TimerStatus.finished || status == TimerStatus.stopped;

    return repository.insert(
      TimerEntity(
        name: 'Timer',
        soundId: 'default',
        color: 0xFF000000,
        durationSeconds: 60,
        remainingSeconds: 60,
        notificationId: 1,
        createdAt: fixedNow.subtract(const Duration(days: 100)),
        status: status,
        endsAt: status == TimerStatus.running
            ? fixedNow.add(const Duration(minutes: 5))
            : null,
        finishedAt: isClosed ? fixedNow.subtract(finishedAgo!) : null,
      ),
    );
  }

  group('CleanupHistory - retenção', () {
    test(
      'apaga encerrados mais antigos que o limite e mantém os recentes',
      () async {
        final old = await insertTimer(
          status: TimerStatus.finished,
          finishedAgo: const Duration(days: 31),
        );
        final recent = await insertTimer(
          status: TimerStatus.stopped,
          finishedAgo: const Duration(days: 29),
        );

        await buildUseCase(retentionDays: 30)();

        expect(await repository.getById(old.id!), isNull);
        expect(await repository.getById(recent.id!), isNotNull);
      },
    );

    test('timer encerrado exatamente no limite é mantido', () async {
      final atLimit = await insertTimer(
        status: TimerStatus.finished,
        finishedAgo: const Duration(days: 30),
      );

      await buildUseCase(retentionDays: 30)();

      expect(await repository.getById(atLimit.id!), isNotNull);
    });

    test('usa a retenção definida nas configurações', () async {
      final timer = await insertTimer(
        status: TimerStatus.finished,
        finishedAgo: const Duration(days: 10),
      );

      await buildUseCase(retentionDays: 30)();
      expect(await repository.getById(timer.id!), isNotNull);

      await buildUseCase(retentionDays: 7)();
      expect(await repository.getById(timer.id!), isNull);
    });
  });

  group('CleanupHistory - timers ativos', () {
    test('nunca apaga timers em andamento ou pausados', () async {
      final running = await insertTimer(status: TimerStatus.running);
      final paused = await insertTimer(status: TimerStatus.paused);

      await buildUseCase(retentionDays: 1)();

      expect(await repository.getById(running.id!), isNotNull);
      expect(await repository.getById(paused.id!), isNotNull);
    });
  });

  group('CleanupHistory - repositório vazio', () {
    test('não lança exceção', () async {
      await expectLater(buildUseCase()(), completes);
    });
  });
}
