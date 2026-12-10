import 'package:multi_timer/domain/entities/timer.dart';

abstract interface class AlarmScheduler {
  Future<void> scheduleAlarm({required TimerEntity timer});

  Future<void> cancelAlarm(int notificationId);
}
