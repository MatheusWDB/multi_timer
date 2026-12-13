import 'package:multi_timer/domain/entities/timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'away_finished_timers_provider.g.dart';

@Riverpod(keepAlive: true)
class AwayFinishedTimers extends _$AwayFinishedTimers {
  @override
  List<TimerEntity> build() {
    return [];
  }

  void report(List<TimerEntity> timers) {
    if (timers.isNotEmpty) {
      state = [...state, ...timers];
    }
  }

  void clear() => state = [];
}
