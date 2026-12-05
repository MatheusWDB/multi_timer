import 'dart:math';

import 'package:multi_timer/domain/entities/timer.dart';
import 'package:multi_timer/domain/entities/timer_status.dart';

int remainingSeconds(TimerEntity timer, DateTime now) {
  if (timer.status == TimerStatus.running) {
    return max(0, (timer.endsAt!.difference(now).inMilliseconds / 1000).ceil());
  }

  return timer.remainingSeconds;
}
