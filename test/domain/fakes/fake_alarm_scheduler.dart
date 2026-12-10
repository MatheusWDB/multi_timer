import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/services/alarm_scheduler.dart';

class FakeAlarmScheduler implements AlarmScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<int> cancelled = [];

  @override
  Future<void> scheduleAlarm({required TimerEntity timer}) async {
    scheduled[timer.notificationId] = timer.endsAt!;
  }

  @override
  Future<void> cancelAlarm(int notificationId) async {
    scheduled.remove(notificationId);
    cancelled.add(notificationId);
  }
}
