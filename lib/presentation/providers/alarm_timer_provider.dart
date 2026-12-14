import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alarm_timer_provider.g.dart';

@riverpod
Future<TimerEntity?> alarmTimer(Ref ref, int timerId) async {
  final repository = ref.watch(timerRepositoryProvider);
  return await repository.getById(timerId);
}
