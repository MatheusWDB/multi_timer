import 'package:multi_timer/domain/repositories/settings_repository.dart';
import 'package:multi_timer/domain/repositories/timer_repository.dart';

class CleanupHistory {
  final TimerRepository _timerRepository;
  final SettingsRepository _settingsRepository;
  final DateTime Function() _now;

  CleanupHistory({
    required this._timerRepository,
    required this._settingsRepository,
    required this._now,
  });

  Future<void> call() async {
    final settings = await _settingsRepository.getSettings();
    final now = _now();
    final retentionDays = settings.historyRetentionDays;
    final limit = now.subtract(Duration(days: retentionDays));

    await _timerRepository.deleteHistoryOlderThan(limit);
  }
}
